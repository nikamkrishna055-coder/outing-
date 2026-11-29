import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:app/shared/domain/models.dart';
import 'package:app/shared/providers/app_providers.dart';
import 'package:app/shared/widgets/ui.dart';

class CreateEventScreen extends ConsumerStatefulWidget {
  const CreateEventScreen({super.key, this.groupId});
  final String? groupId;
  @override ConsumerState<CreateEventScreen> createState() => _CreateEventState();
}

class _CreateEventState extends ConsumerState<CreateEventScreen> {
  final _form = GlobalKey<FormState>();
  final _title = TextEditingController();
  String? _group;
  int _headcount = 5;
  bool _suggest = true, _saving = false;
  DateTime? _start, _end;
  late DateTime _vote, _rsvp;
  @override void initState() { super.initState(); _group = widget.groupId; _vote = DateTime.now().add(const Duration(days: 2)); _rsvp = DateTime.now().add(const Duration(days: 3)); }
  @override void dispose() { _title.dispose(); super.dispose(); }
  Future<DateTime?> _pick(DateTime? initial, {bool time = false}) async {
    final now = DateTime.now();
    final date = await showDatePicker(context: context, initialDate: initial ?? now.add(const Duration(days: 4)), firstDate: DateTime(now.year, now.month, now.day), lastDate: now.add(const Duration(days: 730)));
    if (date == null || !mounted) return null;
    if (!time) return date;
    final picked = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(initial ?? now));
    return picked == null ? null : DateTime(date.year, date.month, date.day, picked.hour, picked.minute);
  }
  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    if (!_vote.isAfter(DateTime.now()) || !_rsvp.isAfter(DateTime.now())) { agToast(context, context.l10n.t('event.futureDeadline')); return; }
    if (!_rsvp.isAfter(_vote)) { agToast(context, context.l10n.t('event.deadlineOrder')); return; }
    if (_start != null && _end != null && _end!.isBefore(_start!)) { agToast(context, context.l10n.t('event.dateOrder')); return; }
    setState(() => _saving = true);
    try {
      late PlanEvent event;
      await ref.read(workspaceProvider.notifier).mutate((repo) async { event = await repo.createEvent(title: _title.text.trim(), groupId: _group!, headcount: _headcount, date: _start ?? DateTime.now().add(const Duration(days: 4)), endDate: _end, votingDeadline: _vote, rsvpDeadline: _rsvp, suggestIdeas: _suggest); });
      if (mounted) { agToast(context, context.l10n.t('event.created')); context.go('/events/${event.id}'); }
    } catch (e) { if (mounted) agToast(context, e.toString()); }
    finally { if (mounted) setState(() => _saving = false); }
  }
  @override Widget build(BuildContext context) => AGPage(title: context.l10n.t('event.createTitle'), children: [
    AGAsync<Workspace>(value: ref.watch(workspaceProvider), onRetry: () => ref.read(workspaceProvider.notifier).refresh(), builder: (workspace) {
      if (workspace.groups.isEmpty) return AGEmpty(title: context.l10n.t('event.groupMissing'), action: context.l10n.t('event.createGroup'), onAction: () => context.push('/groups/create'));
      return Form(key: _form, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        AGField(label: context.l10n.t('event.title'), controller: _title, validator: (v) => v == null || v.trim().isEmpty ? context.l10n.t('event.titleRequired') : null),
        const SizedBox(height: AGSpacing.lg),
        DropdownButtonFormField<String>(initialValue: _group, decoration: InputDecoration(labelText: context.l10n.t('event.group')), items: workspace.groups.map((g) => DropdownMenuItem(value: g.id, child: Text('${g.emoji} ${g.name}'))).toList(), onChanged: (v) => setState(() => _group = v), validator: (v) => v == null ? context.l10n.t('event.groupRequired') : null),
        const SizedBox(height: AGSpacing.xl), AGSection(title: context.l10n.t('event.dates')),
        _dateTile('event.startDate', _start, () async { final date = await _pick(_start); if (date != null) setState(() => _start = date); }),
        _dateTile('event.endDate', _end, () async { final date = await _pick(_end); if (date != null) setState(() => _end = date); }),
        AGCard(child: Row(children: [Expanded(child: Text(context.l10n.t('event.headcount'))), IconButton(tooltip: MaterialLocalizations.of(context).previousPageTooltip, onPressed: _headcount > 1 ? () => setState(() => _headcount--) : null, icon: const Icon(Icons.remove_rounded)), Text('$_headcount', style: Theme.of(context).textTheme.titleLarge), IconButton(tooltip: MaterialLocalizations.of(context).nextPageTooltip, onPressed: _headcount < 100 ? () => setState(() => _headcount++) : null, icon: const Icon(Icons.add_rounded))])),
        _dateTile('event.votingDeadline', _vote, () async { final date = await _pick(_vote, time: true); if (date != null) setState(() => _vote = date); }),
        _dateTile('event.rsvpDeadline', _rsvp, () async { final date = await _pick(_rsvp, time: true); if (date != null) setState(() => _rsvp = date); }),
        SwitchListTile.adaptive(title: Text(context.l10n.t('event.aiSuggest')), value: _suggest, activeThumbColor: context.colors.accent, onChanged: (v) => setState(() => _suggest = v)),
        const SizedBox(height: AGSpacing.lg), AGButton(label: context.l10n.t('event.create'), loading: _saving, onPressed: _save),
      ]));
    }),
  ]);
  Widget _dateTile(String key, DateTime? date, VoidCallback tap) => ListTile(contentPadding: const EdgeInsets.symmetric(vertical: AGSpacing.sm), leading: Icon(Icons.calendar_month_rounded, color: context.colors.accent), title: Text(context.l10n.t(key)), subtitle: Text(date == null ? context.l10n.t('event.choose') : '${MaterialLocalizations.of(context).formatMediumDate(date)} · ${TimeOfDay.fromDateTime(date).format(context)}'), trailing: const Icon(Icons.chevron_right_rounded), onTap: tap);
}

class QuickPlanScreen extends ConsumerStatefulWidget {
  const QuickPlanScreen({super.key});
  @override ConsumerState<QuickPlanScreen> createState() => _QuickPlanState();
}
class _QuickPlanState extends ConsumerState<QuickPlanScreen> {
  final _text = TextEditingController();
  String? _group;
  List<QuickPlan>? _plans;
  bool _loading = false, _choosing = false;
  Object? _error;
  int _stage = 0;
  Timer? _timer;
  @override void dispose() { _timer?.cancel(); _text.dispose(); super.dispose(); }
  Future<void> _generate() async {
    if (_text.text.trim().isEmpty) { agToast(context, context.l10n.t('event.required')); return; }
    setState(() { _loading = true; _error = null; _stage = 0; });
    _timer = Timer.periodic(const Duration(seconds: 2), (_) { if (mounted) setState(() => _stage = (_stage + 1) % 3); });
    try { final result = await ref.read(repositoryProvider).quickPlan(_text.text.trim(), _group); if (mounted) setState(() => _plans = result); }
    catch (e) { if (mounted) setState(() => _error = e); }
    finally { _timer?.cancel(); if (mounted) setState(() => _loading = false); }
  }
  Future<void> _choose(QuickPlan plan, bool lock) async {
    if (_group == null) { agToast(context, context.l10n.t('planner.start')); return; }
    setState(() => _choosing = true);
    try {
      late PlanEvent event;
      await ref.read(workspaceProvider.notifier).mutate((repo) async { event = await repo.chooseQuickPlan(plan.id, _group!, lock: lock); });
      if (mounted) context.go('/events/${event.id}/${lock ? 'plan' : 'vote'}');
    } catch (e) { if (mounted) agToast(context, e.toString()); }
    finally { if (mounted) setState(() => _choosing = false); }
  }
  @override Widget build(BuildContext context) {
    final workspace = ref.watch(workspaceProvider).asData?.value;
    final selectedGroup = workspace?.groups.where((g) => g.id == _group).firstOrNull;
    final organizer = selectedGroup?.members.any((m) => m.id == workspace?.user.id && m.role == 'organizer') ?? false;
    return AGPage(title: context.l10n.t('planner.title'), children: [
      AGField(label: context.l10n.t('planner.title'), hint: context.l10n.t('planner.hint'), controller: _text, maxLines: 4, suffix: Icon(Icons.auto_awesome_rounded, color: context.colors.accent)),
      Wrap(spacing: AGSpacing.sm, runSpacing: AGSpacing.sm, children: ['planner.example1', 'planner.example2'].map((key) => ActionChip(label: Text(context.l10n.t(key)), onPressed: () => setState(() => _text.text = context.l10n.t(key)))).toList()),
      if (workspace != null) DropdownButtonFormField<String>(initialValue: _group, decoration: InputDecoration(labelText: context.l10n.t('planner.group')), items: workspace.groups.map((g) => DropdownMenuItem(value: g.id, child: Text('${g.emoji} ${g.name}'))).toList(), onChanged: (v) => setState(() => _group = v)),
      AGButton(label: context.l10n.t('planner.generate'), icon: Icons.auto_awesome_rounded, loading: _loading, onPressed: _generate),
      if (_loading) ...[Text(context.l10n.t(['planner.reading', 'planner.comparing', 'planner.building'][_stage])), const AGSkeleton(), const AGSkeleton()],
      if (_error != null) AGError(error: _error, onRetry: _generate),
      if (_plans != null && _plans!.isEmpty) AGEmpty(title: context.l10n.t('planner.none')),
      if (!_loading && _plans != null) for (final (index, plan) in _plans!.indexed) AGCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        AGBadge(label: context.l10n.t('planner.plan', {'letter': String.fromCharCode(65 + index)})),
        const SizedBox(height: AGSpacing.md), Text(plan.title, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: AGSpacing.md), AGInfo(label: '${MaterialLocalizations.of(context).formatMediumDate(plan.date)} · ${TimeOfDay.fromDateTime(plan.date).format(context)}', icon: Icons.calendar_month_rounded),
        const SizedBox(height: AGSpacing.sm), Text(context.l10n.t('planner.cost', {'min': plan.costMin.toStringAsFixed(0), 'max': plan.costMax.toStringAsFixed(0)})),
        Text(context.l10n.t('planner.travel', {'minutes': '${plan.travelMinutes}'})),
        const SizedBox(height: AGSpacing.lg), for (final score in plan.breakdown.entries) AGScoreBar(label: context.l10n.t('results.${score.key}'), score: score.value),
        const SizedBox(height: AGSpacing.lg), AGButton(label: context.l10n.t('event.vote'), loading: _choosing, onPressed: () => _choose(plan, false)),
        if (organizer) ...[const SizedBox(height: AGSpacing.sm), AGButton(label: context.l10n.t('event.lock'), secondary: true, onPressed: _choosing ? null : () => _choose(plan, true))],
      ])),
    ]);
  }
}
