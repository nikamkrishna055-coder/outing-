import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../shared/domain/models.dart';
import '../../../shared/providers/app_providers.dart';
import '../../../shared/widgets/ui.dart';

class ActivityScreen extends ConsumerStatefulWidget {
  const ActivityScreen({super.key});
  @override
  ConsumerState<ActivityScreen> createState() => _ActivityState();
}

class _ActivityState extends ConsumerState<ActivityScreen> {
  bool needsAction = true;

  String age(BuildContext context, DateTime time) {
    final duration = DateTime.now().difference(time);
    if (duration.inMinutes < 1) return context.l10n.t('activity.justNow');
    if (duration.inHours < 1) {
      return context.l10n.t('activity.minutesAgo', {
        'count': '${duration.inMinutes}',
      });
    }
    if (duration.inDays < 1) {
      return context.l10n.t('activity.hoursAgo', {
        'count': '${duration.inHours}',
      });
    }
    return context.l10n.t('activity.daysAgo', {'count': '${duration.inDays}'});
  }

  @override
  Widget build(BuildContext context) => AGPage(
    title: context.l10n.t('activity.title'),
    back: false,
    children: [
      Row(
        children: [
          Expanded(
            child: SegmentedButton<bool>(
              segments: [
                ButtonSegment(
                  value: true,
                  label: Text(context.l10n.t('activity.needsAction')),
                ),
                ButtonSegment(
                  value: false,
                  label: Text(context.l10n.t('activity.all')),
                ),
              ],
              selected: {needsAction},
              onSelectionChanged: (value) =>
                  setState(() => needsAction = value.first),
            ),
          ),
        ],
      ),
      AGAsync<Workspace>(
        value: ref.watch(workspaceProvider),
        onRetry: () => ref.read(workspaceProvider.notifier).refresh(),
        builder: (workspace) {
          final notices =
              workspace.notifications
                  .where((notice) => !needsAction || !notice.read)
                  .toList()
                ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
          if (notices.isEmpty) {
            return AGEmpty(
              title: context.l10n.t('activity.empty'),
              message: context.l10n.t('activity.emptyBody'),
              icon: Icons.notifications_none_rounded,
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () async {
                    try {
                      await ref
                          .read(workspaceProvider.notifier)
                          .mutate((repo) => repo.markNotificationsRead());
                      if (context.mounted) {
                        agToast(context, context.l10n.t('activity.markedRead'));
                      }
                    } catch (error) {
                      if (context.mounted) agToast(context, error.toString());
                    }
                  },
                  child: Text(context.l10n.t('activity.markAll')),
                ),
              ),
              for (final notice in notices)
                Padding(
                  padding: const EdgeInsets.only(bottom: AGSpacing.md),
                  child: AGCard(
                    onTap: () => context.push(notice.route),
                    child: Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: context.colors.accentSoft,
                          child: Icon(
                            Icons.notifications_outlined,
                            color: context.colors.accent,
                          ),
                        ),
                        const SizedBox(width: AGSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                notice.title,
                                style: Theme.of(context).textTheme.titleSmall,
                              ),
                              Text(
                                notice.body,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                              Text(
                                age(context, notice.createdAt),
                                style: Theme.of(context).textTheme.labelSmall,
                              ),
                            ],
                          ),
                        ),
                        if (!notice.read)
                          CircleAvatar(
                            radius: 4,
                            backgroundColor: context.colors.primary,
                          ),
                      ],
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
