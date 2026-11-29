import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../../shared/domain/models.dart';
import '../../../shared/providers/app_providers.dart';
import '../../../shared/widgets/ui.dart';

bool isEventOrganizer(Workspace? workspace, PlanEvent event) =>
    workspace?.groups.any(
      (group) =>
          group.id == event.groupId &&
          group.members.any(
            (member) =>
                member.id == workspace.user.id && member.role == 'organizer',
          ),
    ) ??
    false;

class RecommendationScreen extends ConsumerStatefulWidget {
  const RecommendationScreen({super.key, required this.eventId});
  final String eventId;
  @override
  ConsumerState<RecommendationScreen> createState() => _RecommendationState();
}

class _RecommendationState extends ConsumerState<RecommendationScreen> {
  bool busy = false;
  Future<void> compute() async {
    setState(() => busy = true);
    try {
      await ref.read(workspaceProvider.notifier).mutate((repo) async {
        await repo.computeRecommendation(widget.eventId);
      });
    } catch (error) {
      if (mounted) agToast(context, error.toString());
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => AGPage(
    title: context.l10n.t('results.title'),
    children: [
      AGAsync<PlanEvent>(
        value: ref.watch(eventProvider(widget.eventId)),
        onRetry: () => ref.read(workspaceProvider.notifier).refresh(),
        builder: (event) {
          final result = event.recommendation;
          final organizer = isEventOrganizer(
            ref.watch(workspaceProvider).valueOrNull,
            event,
          );
          if (result == null) {
            return AGEmpty(
              title: context.l10n.t('results.empty'),
              action: organizer ? context.l10n.t('event.compute') : null,
              onAction: organizer && !busy ? compute : null,
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(child: AGScoreRing(score: result.score, size: 176)),
              const SizedBox(height: AGSpacing.xl),
              AGCard(
                color: context.colors.accentSoft,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      result.title,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: AGSpacing.md),
                    Wrap(
                      spacing: AGSpacing.sm,
                      runSpacing: AGSpacing.sm,
                      children: [
                        AGInfo(
                          label: MaterialLocalizations.of(
                            context,
                          ).formatMediumDate(result.date),
                          icon: Icons.calendar_month_outlined,
                        ),
                        AGInfo(
                          label: context.l10n.t('event.personCost', {
                            'amount': result.costPerPerson.toStringAsFixed(0),
                          }),
                          icon: Icons.currency_rupee_rounded,
                        ),
                        AGInfo(
                          label: context.l10n.t('results.attend', {
                            'count': '${result.attendeeCount}',
                          }),
                          icon: Icons.people_outline_rounded,
                        ),
                      ],
                    ),
                    const SizedBox(height: AGSpacing.md),
                    Text(result.location),
                  ],
                ),
              ),
              if (result.stale) ...[
                const SizedBox(height: AGSpacing.lg),
                AGCard(
                  color: context.colors.primarySoft,
                  child: Column(
                    children: [
                      Text(context.l10n.t('results.stale')),
                      if (organizer)
                        TextButton(
                          onPressed: busy ? null : compute,
                          child: Text(context.l10n.t('results.recompute')),
                        ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: AGSpacing.xl),
              AGSection(title: context.l10n.t('results.breakdown')),
              AGCard(
                child: Column(
                  children: [
                    for (final score in result.breakdown.entries)
                      AGScoreBar(label: score.key, score: score.value),
                  ],
                ),
              ),
              if (result.runnerUps.isNotEmpty) ...[
                const SizedBox(height: AGSpacing.xl),
                AGSection(title: context.l10n.t('results.runnerUps')),
                for (final idea in result.runnerUps)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AGSpacing.md),
                    child: AGIdeaCard(idea: idea),
                  ),
              ],
              const SizedBox(height: AGSpacing.xl),
              AGButton(
                label: context.l10n.t('results.why'),
                secondary: true,
                onPressed: () =>
                    context.push('/events/${event.id}/recommendation/why'),
              ),
              const SizedBox(height: AGSpacing.md),
              AGButton(
                label: context.l10n.t('results.whatIf'),
                secondary: true,
                onPressed: () => context.push('/events/${event.id}/what-if'),
              ),
              if (result.deadlock) ...[
                const SizedBox(height: AGSpacing.md),
                AGButton(
                  label: context.l10n.t('results.compromise'),
                  secondary: true,
                  onPressed: () =>
                      context.push('/events/${event.id}/compromise'),
                ),
              ],
              if (organizer &&
                  event.status == EventStatus.recommended &&
                  !result.stale) ...[
                const SizedBox(height: AGSpacing.md),
                AGButton(
                  label: context.l10n.t('event.lock'),
                  onPressed: () => context.push('/events/${event.id}/lock'),
                ),
              ],
            ],
          );
        },
      ),
    ],
  );
}

class WhyPlanScreen extends ConsumerWidget {
  const WhyPlanScreen({super.key, required this.eventId});
  final String eventId;
  @override
  Widget build(BuildContext context, WidgetRef ref) => AGPage(
    title: context.l10n.t('results.why'),
    children: [
      AGAsync<PlanEvent>(
        value: ref.watch(eventProvider(eventId)),
        onRetry: () => ref.read(workspaceProvider.notifier).refresh(),
        builder: (event) {
          final result = event.recommendation;
          if (result == null) {
            return AGEmpty(title: context.l10n.t('results.empty'));
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                context.l10n.t('results.explanation', {'title': result.title}),
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: AGSpacing.xl),
              for (final point in result.explanations)
                Padding(
                  padding: const EdgeInsets.only(bottom: AGSpacing.md),
                  child: AGCard(
                    child: Row(
                      children: [
                        Icon(
                          Icons.check_circle_outline_rounded,
                          color: context.colors.success,
                        ),
                        const SizedBox(width: AGSpacing.md),
                        Expanded(child: Text(point)),
                      ],
                    ),
                  ),
                ),
              ExpansionTile(
                title: Text(context.l10n.t('results.calculation')),
                children: [
                  Padding(
                    padding: const EdgeInsets.all(AGSpacing.lg),
                    child: Text(context.l10n.t('results.calculationHelp')),
                  ),
                ],
              ),
              const SizedBox(height: AGSpacing.xl),
              AGButton(
                label: context.l10n.t('results.share'),
                secondary: true,
                onPressed: () => SharePlus.instance.share(
                  ShareParams(
                    text: '${result.title}\n${result.explanations.join('\n')}',
                  ),
                ),
              ),
            ],
          );
        },
      ),
    ],
  );
}

class CompromiseScreen extends ConsumerStatefulWidget {
  const CompromiseScreen({super.key, required this.eventId});
  final String eventId;
  @override
  ConsumerState<CompromiseScreen> createState() => _CompromiseState();
}

class _CompromiseState extends ConsumerState<CompromiseScreen> {
  late Future<List<Recommendation>> options;
  bool busy = false;
  @override
  void initState() {
    super.initState();
    options = ref.read(repositoryProvider).getCompromises(widget.eventId);
  }

  Future<void> accept(Recommendation option) async {
    setState(() => busy = true);
    try {
      await ref
          .read(workspaceProvider.notifier)
          .mutate((repo) => repo.acceptCompromise(widget.eventId, option));
      if (mounted) {
        agToast(context, context.l10n.t('compromise.accepted'));
        context.go('/events/${widget.eventId}/recommendation');
      }
    } catch (error) {
      if (mounted) agToast(context, error.toString());
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final event = ref.watch(eventProvider(widget.eventId)).valueOrNull;
    final organizer =
        event != null &&
        isEventOrganizer(ref.watch(workspaceProvider).valueOrNull, event);
    return AGPage(
      title: context.l10n.t('compromise.title'),
      children: [
        FutureBuilder<List<Recommendation>>(
          future: options,
          builder: (context, snapshot) {
            if (!snapshot.hasData && !snapshot.hasError) {
              return const AGSkeleton();
            }
            if (snapshot.hasError) {
              return AGError(
                error: snapshot.error,
                onRetry: () => setState(
                  () => options = ref
                      .read(repositoryProvider)
                      .getCompromises(widget.eventId),
                ),
              );
            }
            if (snapshot.data!.isEmpty) {
              return AGEmpty(title: context.l10n.t('compromise.empty'));
            }
            return Column(
              children: [
                for (final option in snapshot.data!)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AGSpacing.lg),
                    child: AGCard(
                      color: context.colors.accentSoft,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            option.title,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: AGSpacing.md),
                          Text(
                            '${MaterialLocalizations.of(context).formatMediumDate(option.date)} · ${option.location}',
                          ),
                          Text(
                            context.l10n.t('event.personCost', {
                              'amount': option.costPerPerson.toStringAsFixed(0),
                            }),
                          ),
                          const SizedBox(height: AGSpacing.lg),
                          Center(
                            child: AGScoreRing(score: option.score, size: 112),
                          ),
                          if (organizer)
                            AGButton(
                              label: context.l10n.t('compromise.accept'),
                              loading: busy,
                              onPressed: () => accept(option),
                            ),
                        ],
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
        TextButton(
          onPressed: () =>
              context.go('/events/${widget.eventId}/recommendation'),
          child: Text(context.l10n.t('compromise.back')),
        ),
      ],
    );
  }
}
