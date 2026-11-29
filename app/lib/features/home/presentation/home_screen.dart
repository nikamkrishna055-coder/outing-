import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../shared/domain/models.dart';
import '../../../shared/providers/app_providers.dart';
import '../../../shared/widgets/ui.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});
  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  String category = 'All', query = '';
  EventStatus? status;
  final search = TextEditingController();
  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  void clear() {
    setState(() {
      category = 'All';
      query = '';
      status = null;
      search.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final value = ref.watch(workspaceProvider);
    return Scaffold(
      body: SafeArea(
        child: AGAsync<Workspace>(
          value: value,
          onRetry: () => ref.read(workspaceProvider.notifier).refresh(),
          builder: (workspace) {
            final name = workspace.user.name.split(' ').first;
            final events = workspace.events
                .where(
                  (e) =>
                      (category == 'All' ||
                          e.category.toLowerCase() == category.toLowerCase()) &&
                      (status == null || e.status == status) &&
                      (query.isEmpty ||
                          '${e.title} ${e.location} ${groupName(workspace, e.groupId)} ${e.ideas.map((i) => i.title).join(' ')}'
                              .toLowerCase()
                              .contains(query.toLowerCase())),
                )
                .toList();
            final active = events
                .where((e) => e.status != EventStatus.completed)
                .toList();
            final recent = events
                .where((e) => e.status == EventStatus.completed)
                .toList();
            final actions = workspace.events
                .where(
                  (e) =>
                      e.status != EventStatus.completed && nextStep(e) != null,
                )
                .toList();
            return RefreshIndicator(
              onRefresh: () => ref.read(workspaceProvider.notifier).refresh(),
              child: ListView(
                padding: const EdgeInsets.all(AGSpacing.page),
                children: [
                  Row(
                    children: [
                      if (MediaQuery.sizeOf(context).width < 900) ...[
                        AGIconButton(
                          icon: Icons.menu_rounded,
                          label: context.l10n.t('menu'),
                          onPressed: () => _menu(context),
                        ),
                        const SizedBox(width: AGSpacing.md),
                      ],
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              context.l10n.t('hello', {'name': name}),
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(
                                    color: context.colors.textSecondary,
                                  ),
                            ),
                            const SizedBox(height: AGSpacing.xs),
                            Text(
                              context.l10n.t('homeTitle'),
                              style: Theme.of(context).textTheme.headlineSmall,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: AGSpacing.sm),
                      Stack(
                        children: [
                          AGIconButton(
                            icon: Icons.notifications_none_rounded,
                            label: context.l10n.t('notifications'),
                            onPressed: () => context.go('/notifications'),
                          ),
                          if (workspace.notifications.any((n) => !n.read))
                            Positioned(
                              right: 13,
                              top: 11,
                              child: Container(
                                width: 7,
                                height: 7,
                                decoration: BoxDecoration(
                                  color: context.colors.heart,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: AGSpacing.xl),
                  TextField(
                    controller: search,
                    onChanged: (v) => setState(() => query = v),
                    decoration: InputDecoration(
                      hintText: context.l10n.t('searchPlaceholder'),
                      prefixIcon: Icon(
                        Icons.search_rounded,
                        color: context.colors.textSecondary,
                      ),
                      suffixIcon: Padding(
                        padding: const EdgeInsets.all(AGSpacing.xs),
                        child: IconButton.filled(
                          style: IconButton.styleFrom(
                            backgroundColor: context.colors.accent,
                          ),
                          onPressed: () => _filters(context),
                          tooltip: context.l10n.t('filter'),
                          icon: const Icon(Icons.tune_rounded),
                        ),
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AGRadii.pill),
                        borderSide: BorderSide.none,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AGRadii.pill),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: AGSpacing.lg),
                  AGSection(
                    title: context.l10n.t('categories'),
                    action: context.l10n.t('seeAll'),
                    onAction: clear,
                  ),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (final cat in [
                          ('All', '✨', 'categoryAll'),
                          ('Food', '🍜', 'categoryFood'),
                          ('Movie', '🎬', 'categoryMovie'),
                          ('Sports', '🎳', 'categorySports'),
                          ('Trip', '🏕️', 'categoryTrip'),
                          ('Other', '🎨', 'categoryOther'),
                        ])
                          Padding(
                            padding: const EdgeInsets.only(right: AGSpacing.lg),
                            child: AGCategory(
                              label: context.l10n.t(cat.$3),
                              emoji: cat.$2,
                              selected: category == cat.$1,
                              onTap: () => setState(() => category = cat.$1),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AGSpacing.xl),
                  AGCard(
                    color: context.colors.primarySoft,
                    padding: EdgeInsets.zero,
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final wide = constraints.maxWidth > 480;
                        return Padding(
                          padding: const EdgeInsets.only(
                            left: AGSpacing.page,
                            top: AGSpacing.lg,
                            bottom: AGSpacing.lg,
                            right: AGSpacing.sm,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                flex: wide ? 5 : 6,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Icon(
                                          Icons.auto_awesome_rounded,
                                          size: 16,
                                          color: context.colors.accent,
                                        ),
                                        const SizedBox(width: AGSpacing.xs),
                                        Text(
                                          context.l10n.t('aiPowered'),
                                          style: Theme.of(context)
                                              .textTheme
                                              .labelSmall
                                              ?.copyWith(
                                                color: context.colors.accent,
                                              ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: AGSpacing.sm),
                                    Text(
                                      context.l10n.t('quickPlan'),
                                      style: Theme.of(
                                        context,
                                      ).textTheme.headlineSmall,
                                    ),
                                    const SizedBox(height: AGSpacing.sm),
                                    Text(
                                      context.l10n.t('plannerSubtitle'),
                                      style: Theme.of(
                                        context,
                                      ).textTheme.bodySmall,
                                    ),
                                    const SizedBox(height: AGSpacing.lg),
                                    FilledButton(
                                      onPressed: () =>
                                          context.push('/events/quick-plan'),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(context.l10n.t('planIt')),
                                          const SizedBox(width: AGSpacing.sm),
                                          const Icon(
                                            Icons.arrow_forward_rounded,
                                            size: 18,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Expanded(
                                flex: wide ? 4 : 4,
                                child: FriendsIllustration(
                                  height: wide ? 220 : 185,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                  if (actions.isNotEmpty) ...[
                    const SizedBox(height: AGSpacing.xl),
                    AGSection(title: context.l10n.t('needsAction')),
                    const SizedBox(height: AGSpacing.md),
                    SizedBox(
                      height: 176,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: actions.length,
                        separatorBuilder: (_, i) =>
                            const SizedBox(width: AGSpacing.md),
                        itemBuilder: (context, i) {
                          final e = actions[i];
                          final step = nextStep(e)!;
                          return SizedBox(
                            width: 270,
                            child: AGCard(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Text(
                                        e.emoji,
                                        style: Theme.of(
                                          context,
                                        ).textTheme.titleLarge,
                                      ),
                                      const SizedBox(width: AGSpacing.sm),
                                      Expanded(
                                        child: Text(
                                          e.title,
                                          style: Theme.of(
                                            context,
                                          ).textTheme.titleSmall,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: AGSpacing.sm),
                                  Text(
                                    context.l10n.t(step.$1),
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodySmall,
                                  ),
                                  const Spacer(),
                                  Row(
                                    children: [
                                      Container(
                                        width: 6,
                                        height: 6,
                                        decoration: BoxDecoration(
                                          color: context.colors.primary,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      const SizedBox(width: AGSpacing.sm),
                                      Expanded(
                                        child: Text(
                                          context.l10n.t(e.status.name),
                                          style: Theme.of(
                                            context,
                                          ).textTheme.bodySmall,
                                        ),
                                      ),
                                      IconButton.filledTonal(
                                        onPressed: () => context.push(
                                          '/events/${e.id}/${step.$2}',
                                        ),
                                        tooltip: context.l10n.t(step.$1),
                                        style: IconButton.styleFrom(
                                          backgroundColor:
                                              context.colors.primarySoft,
                                          foregroundColor:
                                              context.colors.primaryDark,
                                        ),
                                        icon: const Icon(
                                          Icons.arrow_forward_rounded,
                                          size: 20,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                  const SizedBox(height: AGSpacing.xl),
                  AGSection(
                    title: context.l10n.t('activeEvents'),
                    action: context.l10n.t('seeAll'),
                    onAction: () => context.push('/events'),
                  ),
                  const SizedBox(height: AGSpacing.md),
                  if (workspace.events.isEmpty)
                    AGEmpty(
                      title: context.l10n.t('noPlans'),
                      message: context.l10n.t('noPlansMessage'),
                      action: context.l10n.t('createGroup'),
                      onAction: () => context.push('/groups/create'),
                    )
                  else if (active.isEmpty)
                    AGEmpty(
                      title: context.l10n.t('noResults'),
                      message: context.l10n.t('noResultsMessage'),
                      action: context.l10n.t('clearFilters'),
                      onAction: clear,
                    )
                  else
                    LayoutBuilder(
                      builder: (context, c) {
                        final count = c.maxWidth > 720
                            ? 3
                            : c.maxWidth > 310
                            ? 2
                            : 1;
                        return Wrap(
                          spacing: AGSpacing.lg,
                          runSpacing: AGSpacing.lg,
                          children: active
                              .map(
                                (e) => SizedBox(
                                  width:
                                      (c.maxWidth -
                                          AGSpacing.lg * (count - 1)) /
                                      count,
                                  child: AGEventCard(
                                    event: e,
                                    groupName: groupName(workspace, e.groupId),
                                    onTap: () =>
                                        context.push('/events/${e.id}'),
                                    onFavorite: () => ref
                                        .read(workspaceProvider.notifier)
                                        .mutate(
                                          (repo) => repo.toggleFavorite(e.id),
                                        ),
                                  ),
                                ),
                              )
                              .toList(),
                        );
                      },
                    ),
                  if (recent.isNotEmpty) ...[
                    const SizedBox(height: AGSpacing.xl),
                    AGSection(title: context.l10n.t('recentPlans')),
                    const SizedBox(height: AGSpacing.md),
                    for (final e in recent)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AGSpacing.md),
                        child: AGCard(
                          onTap: () => context.push('/events/${e.id}'),
                          child: Row(
                            children: [
                              Container(
                                width: 48,
                                height: 48,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: context.colors.accentSoft,
                                  borderRadius: BorderRadius.circular(
                                    AGRadii.small,
                                  ),
                                ),
                                child: Text(
                                  e.emoji,
                                  style: Theme.of(
                                    context,
                                  ).textTheme.headlineSmall,
                                ),
                              ),
                              const SizedBox(width: AGSpacing.md),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      e.title,
                                      style: Theme.of(
                                        context,
                                      ).textTheme.titleMedium,
                                    ),
                                    Text(
                                      '${DateFormat('d MMM').format(e.date)} · ${groupName(workspace, e.groupId)}',
                                      style: Theme.of(
                                        context,
                                      ).textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                              Icon(
                                Icons.chevron_right_rounded,
                                color: context.colors.textSecondary,
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                  const SizedBox(height: AGSpacing.xl),
                  if (ref.watch(isDemoProvider))
                    AGCard(
                      color: context.colors.accentSoft,
                      padding: const EdgeInsets.all(AGSpacing.lg),
                      onTap: () => agSheet(
                        context,
                        title: context.l10n.t('demoMode'),
                        child: Text(context.l10n.t('demoInfo')),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.science_outlined,
                            size: 20,
                            color: context.colors.accent,
                          ),
                          const SizedBox(width: AGSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  context.l10n.t('demoMode'),
                                  style: Theme.of(context).textTheme.titleSmall
                                      ?.copyWith(color: context.colors.accent),
                                ),
                                Text(
                                  context.l10n.t('demoDetail'),
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            Icons.info_outline_rounded,
                            size: 18,
                            color: context.colors.accent,
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: AGSpacing.xl),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  String groupName(Workspace w, String id) =>
      w.groups.where((g) => g.id == id).firstOrNull?.name ?? '';
  (String, String)? nextStep(PlanEvent e) {
    if (e.status == EventStatus.locked) {
      return e.checklist.contains('rsvp')
          ? (e.checklist.contains('payment')
                ? null
                : ('paymentAction', 'payments'))
          : ('rsvpAction', 'plan');
    }
    if (e.status == EventStatus.voting) {
      return e.checklist.contains('vote') ? null : ('voteAction', 'vote');
    }
    for (final step in [
      ('constraintsAction', 'constraints'),
      ('availabilityAction', 'availability'),
      ('budgetAction', 'budget'),
    ]) {
      if (!e.checklist.contains(step.$2)) return step;
    }
    return null;
  }

  void _menu(BuildContext context) => agSheet(
    context,
    title: context.l10n.t('appName'),
    child: Column(
      children: [
        for (final item in [
          ('yourGroups', '/groups', Icons.people_outline_rounded),
          ('preferences', '/settings', Icons.settings_outlined),
        ])
          ListTile(
            leading: Icon(item.$3, color: context.colors.accent),
            title: Text(context.l10n.t(item.$1)),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () {
              Navigator.pop(context);
              context.push(item.$2);
            },
          ),
      ],
    ),
  );
  void _filters(BuildContext context) {
    EventStatus? selected = status;
    agSheet(
      context,
      title: context.l10n.t('filterStatus'),
      child: StatefulBuilder(
        builder: (context, setSheet) => Column(
          children: [
            Wrap(
              spacing: AGSpacing.sm,
              runSpacing: AGSpacing.sm,
              children: [
                ChoiceChip(
                  label: Text(context.l10n.t('all')),
                  selected: selected == null,
                  onSelected: (_) => setSheet(() => selected = null),
                ),
                for (final s in EventStatus.values)
                  ChoiceChip(
                    label: Text(context.l10n.t(s.name)),
                    selected: selected == s,
                    onSelected: (_) => setSheet(() => selected = s),
                  ),
              ],
            ),
            const SizedBox(height: AGSpacing.xl),
            AGButton(
              label: context.l10n.t('applyFilters'),
              onPressed: () {
                setState(() => status = selected);
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class EventsListScreen extends ConsumerWidget {
  const EventsListScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) => AGPage(
    title: context.l10n.t('allEvents'),
    children: [
      AGAsync<Workspace>(
        value: ref.watch(workspaceProvider),
        onRetry: () => ref.read(workspaceProvider.notifier).refresh(),
        builder: (w) => w.events.isEmpty
            ? AGEmpty(
                title: context.l10n.t('noPlans'),
                action: context.l10n.t('createEvent'),
                onAction: () => context.push('/events/create'),
              )
            : Column(
                children: [
                  for (final e in w.events)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AGSpacing.lg),
                      child: AGEventCard(
                        event: e,
                        groupName:
                            w.groups
                                .where((g) => g.id == e.groupId)
                                .firstOrNull
                                ?.name ??
                            '',
                        onTap: () => context.push('/events/${e.id}'),
                      ),
                    ),
                ],
              ),
      ),
    ],
  );
}
