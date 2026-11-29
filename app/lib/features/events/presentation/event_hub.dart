import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:app/shared/domain/models.dart';
import 'package:app/shared/providers/app_providers.dart';
import 'package:app/shared/widgets/ui.dart';

class EventHubScreen extends ConsumerStatefulWidget {
  const EventHubScreen({super.key, required this.eventId});
  final String eventId;
  @override
  ConsumerState<EventHubScreen> createState() => _EventHubState();
}

class _EventHubState extends ConsumerState<EventHubScreen> {
  bool _busy = false;
  Future<void> _action(PlanEvent event, bool organizer) async {
    if (!organizer &&
        ![EventStatus.locked, EventStatus.completed].contains(event.status)) {
      final next = ['constraints', 'availability', 'budget', 'vote'].firstWhere(
        (s) => !event.checklist.contains(s),
        orElse: () => 'recommendation',
      );
      context.push('/events/${event.id}/$next');
      return;
    }
    if (event.status == EventStatus.draft ||
        event.status == EventStatus.collecting) {
      setState(() => _busy = true);
      try {
        await ref
            .read(workspaceProvider.notifier)
            .mutate((r) => r.setEventStatus(event.id, EventStatus.voting));
        if (mounted) context.push('/events/${event.id}/vote');
      } catch (e) {
        if (mounted) agToast(context, e.toString());
      } finally {
        if (mounted) setState(() => _busy = false);
      }
    } else if (event.status == EventStatus.voting && organizer) {
      setState(() => _busy = true);
      try {
        await ref.read(workspaceProvider.notifier).mutate((r) async {
          await r.computeRecommendation(event.id);
        });
        if (mounted) context.push('/events/${event.id}/recommendation');
      } catch (e) {
        if (mounted) agToast(context, e.toString());
      } finally {
        if (mounted) setState(() => _busy = false);
      }
    } else {
      context.push(
        '/events/${event.id}/${switch (event.status) {
          EventStatus.voting => 'vote',
          EventStatus.recommended => 'lock',
          _ => 'plan',
        }}',
      );
    }
  }

  Future<void> _nudge() async {
    try {
      await ref.read(repositoryProvider).nudge(widget.eventId);
      if (mounted) agToast(context, context.l10n.t('event.nudged'));
    } catch (e) {
      if (mounted) agToast(context, e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final value = ref.watch(eventProvider(widget.eventId));
    final workspace = ref.watch(workspaceProvider).asData?.value;
    final event = value.asData?.value;
    final group = workspace?.groups
        .where((g) => g.id == event?.groupId)
        .firstOrNull;
    final organizer =
        group?.members.any(
          (m) => m.id == workspace?.user.id && m.role == 'organizer',
        ) ??
        false;
    return AGPage(
      title: event?.title ?? context.l10n.t('event.createTitle'),
      actions: [
        IconButton(
          tooltip: context.l10n.t('event.share'),
          onPressed: event == null
              ? null
              : () => context.push('/events/${event.id}/share'),
          icon: const Icon(Icons.ios_share_rounded),
        ),
        IconButton(
          tooltip: context.l10n.t('event.favorite'),
          onPressed: event == null
              ? null
              : () async {
                  try {
                    await ref
                        .read(workspaceProvider.notifier)
                        .mutate((r) => r.toggleFavorite(event.id));
                  } catch (e) {
                    if (context.mounted) agToast(context, e.toString());
                  }
                },
          icon: Icon(
            event?.isFavorite == true
                ? Icons.favorite_rounded
                : Icons.favorite_border_rounded,
            color: context.colors.heart,
          ),
        ),
      ],
      bottom: event == null || event.status == EventStatus.completed
          ? null
          : AGButton(
              label: context.l10n.t(
                !organizer &&
                        ![
                          EventStatus.locked,
                          EventStatus.completed,
                        ].contains(event.status)
                    ? 'event.addMine'
                    : switch (event.status) {
                        EventStatus.draft => 'event.openInputs',
                        EventStatus.collecting => 'event.startVoting',
                        EventStatus.voting => 'event.compute',
                        EventStatus.recommended => 'event.lock',
                        _ => 'event.final',
                      },
                {
                  'step': context.l10n.t(
                    'event.${['constraints', 'availability', 'budget', 'vote'].firstWhere((s) => !event.checklist.contains(s), orElse: () => 'recommendation')}',
                  ),
                },
              ),
              loading: _busy,
              onPressed: () => _action(event, organizer),
            ),
      children: [
        AGAsync<PlanEvent>(
          value: value,
          onRetry: () => ref.read(workspaceProvider.notifier).refresh(),
          builder: (event) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AGCard(
                color: context.colors.accentSoft,
                padding: const EdgeInsets.all(AGSpacing.xxl),
                child: Center(
                  child: Semantics(
                    label: event.category,
                    child: Text(
                      event.emoji,
                      style: Theme.of(context).textTheme.displayLarge,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AGSpacing.xl),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      event.title,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ),
                  AGBadge(
                    label: context.l10n.t('event.status.${event.status.name}'),
                  ),
                ],
              ),
              if (group != null)
                Text(
                  group.name,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: context.colors.textSecondary,
                  ),
                ),
              const SizedBox(height: AGSpacing.lg),
              AGCard(
                color: context.colors.primarySoft,
                child: Row(
                  children: [
                    Icon(
                      Icons.auto_awesome_rounded,
                      color: context.colors.primaryDark,
                    ),
                    const SizedBox(width: AGSpacing.md),
                    Expanded(
                      child: Text(
                        context.l10n.t('event.banner.${event.status.name}'),
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AGSpacing.lg),
              Wrap(
                spacing: AGSpacing.sm,
                runSpacing: AGSpacing.sm,
                children: [
                  AGInfo(
                    label: MaterialLocalizations.of(
                      context,
                    ).formatMediumDate(event.date),
                    icon: Icons.calendar_month_rounded,
                  ),
                  if (event.costPerPerson > 0)
                    AGInfo(
                      label: context.l10n.t('event.personCost', {
                        'amount': event.costPerPerson.toStringAsFixed(0),
                      }),
                      icon: Icons.currency_rupee_rounded,
                    ),
                  AGInfo(
                    label: context.l10n.t('event.people', {
                      'count': '${event.headcount}',
                    }),
                    icon: Icons.people_outline_rounded,
                  ),
                ],
              ),
              const SizedBox(height: AGSpacing.xl),
              AGSection(title: context.l10n.t('event.checklist')),
              AGCard(
                child: Column(
                  children: [
                    for (final step in [
                      'constraints',
                      'availability',
                      'budget',
                      'ideas',
                      'vote',
                      'rsvp',
                      'payment',
                    ])
                      _checklist(event, step),
                  ],
                ),
              ),
              const SizedBox(height: AGSpacing.xl),
              AGSection(title: context.l10n.t('event.questions')),
              Wrap(
                spacing: AGSpacing.sm,
                runSpacing: AGSpacing.sm,
                children: [
                  _question(
                    'event.what',
                    event.recommendation?.title ??
                        context.l10n.t('event.notSet'),
                    Icons.celebration_rounded,
                  ),
                  _question(
                    'event.when',
                    MaterialLocalizations.of(
                      context,
                    ).formatMediumDate(event.date),
                    Icons.schedule_rounded,
                  ),
                  _question(
                    'event.where',
                    event.location,
                    Icons.place_outlined,
                  ),
                  _question(
                    'event.howMuch',
                    event.costPerPerson > 0
                        ? context.l10n.t('event.personCost', {
                            'amount': event.costPerPerson.toStringAsFixed(0),
                          })
                        : context.l10n.t('event.notSet'),
                    Icons.payments_outlined,
                  ),
                  _question(
                    'event.who',
                    context.l10n.t('event.people', {
                      'count':
                          '${event.rsvps.values.where((s) => s == 'in').length}',
                    }),
                    Icons.people_outline_rounded,
                  ),
                ],
              ),
              const SizedBox(height: AGSpacing.xl),
              AGSection(title: context.l10n.t('event.participation')),
              if (group != null)
                AGCard(
                  child: Column(
                    children: [
                      for (final member in group.members)
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: AGAvatar(name: member.name),
                          title: Text(member.name),
                          trailing: AGBadge(
                            label: context.l10n.t(
                              member.responseStatus == 'pending'
                                  ? 'event.pending'
                                  : 'event.done',
                            ),
                            icon: member.responseStatus == 'pending'
                                ? Icons.schedule_rounded
                                : Icons.check_circle_outline_rounded,
                          ),
                        ),
                    ],
                  ),
                ),
              if (organizer)
                TextButton.icon(
                  onPressed: _nudge,
                  icon: const Icon(Icons.notifications_active_outlined),
                  label: Text(context.l10n.t('event.nudge')),
                ),
              const SizedBox(height: AGSpacing.xl),
              AGSection(
                title: context.l10n.t('event.ideas'),
                action: context.l10n.t('event.seeAll'),
                onAction: () => context.push('/events/${event.id}/ideas'),
              ),
              if (event.ideas.isEmpty)
                AGEmpty(
                  title: context.l10n.t('ideas.empty'),
                  action: context.l10n.t('ideas.add'),
                  onAction: () => context.push('/events/${event.id}/ideas/add'),
                ),
              for (final idea in event.ideas.take(2))
                Padding(
                  padding: const EdgeInsets.only(bottom: AGSpacing.md),
                  child: AGIdeaCard(
                    idea: idea,
                    onTap: () => context.push('/events/${event.id}/ideas'),
                  ),
                ),
              if (event.recommendation != null) ...[
                const SizedBox(height: AGSpacing.xl),
                AGCard(
                  onTap: () =>
                      context.push('/events/${event.id}/recommendation'),
                  color: context.colors.accentSoft,
                  child: Row(
                    children: [
                      AGScoreRing(score: event.recommendation!.score, size: 96),
                      const SizedBox(width: AGSpacing.lg),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              context.l10n.t('event.recommendation'),
                              style: Theme.of(context).textTheme.labelLarge,
                            ),
                            Text(
                              event.recommendation!.title,
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right_rounded),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _question(String key, String answer, IconData icon) =>
      AGInfo(label: '${context.l10n.t(key)} · $answer', icon: icon);
  Widget _checklist(PlanEvent event, String step) {
    final done = event.checklist.contains(step);
    final locked = (step == 'rsvp' || step == 'payment') && event.plan == null;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        locked
            ? Icons.lock_outline_rounded
            : done
            ? Icons.check_circle_rounded
            : Icons.radio_button_unchecked_rounded,
        color: locked
            ? context.colors.textSecondary
            : done
            ? context.colors.success
            : context.colors.primary,
      ),
      title: Text(
        context.l10n.t('event.${step == 'ideas' ? 'ideasOptional' : step}'),
      ),
      trailing: const Icon(Icons.chevron_right_rounded),
      enabled: !locked,
      onTap: locked
          ? null
          : () => context.push(
              '/events/${event.id}/${switch (step) {
                'rsvp' => 'plan',
                'payment' => 'payments',
                _ => step,
              }}',
            ),
    );
  }
}
