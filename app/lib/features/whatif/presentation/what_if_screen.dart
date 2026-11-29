import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../shared/domain/models.dart';
import '../../../shared/providers/app_providers.dart';
import '../../../shared/widgets/ui.dart';

class WhatIfScreen extends ConsumerStatefulWidget {
  const WhatIfScreen({super.key, required this.eventId});
  final String eventId;
  @override
  ConsumerState<WhatIfScreen> createState() => _WhatIfState();
}

class _WhatIfState extends ConsumerState<WhatIfScreen> {
  final note = TextEditingController();
  Timer? debounce;
  int request = 0;
  double budget = 800;
  int attendees = 5;
  bool sunday = false, loading = false, applying = false;
  WhatIfResult? result;
  Object? error;

  Map<String, dynamic> get changes => {
    'budgetCap': budget.round(),
    'attendees': attendees,
    'moveToSunday': sunday,
    if (note.text.trim().isNotEmpty) 'description': note.text.trim(),
  };

  @override
  void dispose() {
    request++;
    debounce?.cancel();
    note.dispose();
    super.dispose();
  }

  void schedule() {
    debounce?.cancel();
    debounce = Timer(const Duration(milliseconds: 400), simulate);
  }

  Future<void> simulate() async {
    final current = ++request;
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final value = await ref
          .read(repositoryProvider)
          .whatIf(widget.eventId, changes);
      if (mounted && current == request) setState(() => result = value);
    } catch (failure) {
      if (mounted && current == request) setState(() => error = failure);
    } finally {
      if (mounted && current == request) setState(() => loading = false);
    }
  }

  Future<void> apply() async {
    if (!await agConfirm(context, title: context.l10n.t('whatIf.confirm'))) {
      return;
    }
    setState(() => applying = true);
    try {
      await ref
          .read(workspaceProvider.notifier)
          .mutate((repo) => repo.applyWhatIf(widget.eventId, changes));
      if (mounted) context.go('/events/${widget.eventId}/recommendation');
    } catch (failure) {
      if (mounted) agToast(context, failure.toString());
    } finally {
      if (mounted) setState(() => applying = false);
    }
  }

  void reset() {
    request++;
    debounce?.cancel();
    note.clear();
    setState(() {
      budget = 800;
      attendees = 5;
      sunday = false;
      result = null;
      error = null;
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final event = ref.watch(eventProvider(widget.eventId)).valueOrNull;
    final workspace = ref.watch(workspaceProvider).valueOrNull;
    final organizer =
        event != null &&
        workspace?.groups.any(
              (g) =>
                  g.id == event.groupId &&
                  g.members.any(
                    (m) => m.id == workspace.user.id && m.role == 'organizer',
                  ),
            ) ==
            true;
    return AGPage(
      title: context.l10n.t('whatIf.title'),
      subtitle: context.l10n.t('whatIf.preview'),
      children: [
        if (event?.recommendation != null)
          AGCard(
            color: context.colors.primarySoft,
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    event!.recommendation!.title,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                AGBadge(
                  label: context.l10n.t('fitPercent', {
                    'score': '${event.recommendation!.score.round()}',
                  }),
                ),
              ],
            ),
          ),
        Wrap(
          spacing: AGSpacing.sm,
          runSpacing: AGSpacing.sm,
          children: [
            for (final (key, action) in [
              (
                'whatIf.budget',
                () {
                  budget = 500.0;
                  schedule();
                },
              ),
              (
                'whatIf.unavailable',
                () {
                  attendees = (attendees - 1).clamp(1, 20);
                  schedule();
                },
              ),
              (
                'whatIf.sunday',
                () {
                  sunday = true;
                  schedule();
                },
              ),
              (
                'whatIf.person',
                () {
                  attendees = (attendees + 1).clamp(1, 20);
                  schedule();
                },
              ),
            ])
              ActionChip(
                label: Text(context.l10n.t(key)),
                onPressed: () => setState(action),
              ),
          ],
        ),
        AGField(
          label: context.l10n.t('whatIf.hint'),
          controller: note,
          maxLines: 3,
        ),
        AGCard(
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(child: Text(context.l10n.t('whatIf.limit'))),
                  Text('₹${budget.round()}'),
                ],
              ),
              Slider(
                value: budget,
                min: 100,
                max: 3000,
                divisions: 29,
                label: '₹${budget.round()}',
                onChanged: (value) {
                  setState(() => budget = value);
                  schedule();
                },
              ),
              Row(
                children: [
                  Expanded(child: Text(context.l10n.t('whatIf.attending'))),
                  IconButton(
                    onPressed: attendees > 1
                        ? () {
                            setState(() => attendees--);
                            schedule();
                          }
                        : null,
                    icon: const Icon(Icons.remove_rounded),
                  ),
                  Text('$attendees'),
                  IconButton(
                    onPressed: attendees < 20
                        ? () {
                            setState(() => attendees++);
                            schedule();
                          }
                        : null,
                    icon: const Icon(Icons.add_rounded),
                  ),
                ],
              ),
              SwitchListTile(
                title: Text(context.l10n.t('whatIf.sunday')),
                value: sunday,
                onChanged: (value) {
                  setState(() => sunday = value);
                  schedule();
                },
              ),
            ],
          ),
        ),
        AGButton(
          label: context.l10n.t('whatIf.simulate'),
          loading: loading,
          onPressed: simulate,
        ),
        if (error != null) AGError(error: error, onRetry: simulate),
        if (result != null) ...[
          AGSection(title: context.l10n.t('results.title')),
          for (final option in result!.options)
            AGCard(
              child: Row(
                children: [
                  Expanded(child: Text('${option['title']}')),
                  Text('${option['before']} → ${option['after']}'),
                ],
              ),
            ),
          AGCard(
            color: context.colors.accentSoft,
            child: Text(
              context.l10n.t('whatIf.top', {
                'title': result!.recommendation.title,
              }),
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          if (organizer)
            AGButton(
              label: context.l10n.t('whatIf.apply'),
              loading: applying,
              onPressed: apply,
            ),
        ],
        AGButton(
          label: context.l10n.t('whatIf.reset'),
          secondary: true,
          onPressed: reset,
        ),
      ],
    );
  }
}
