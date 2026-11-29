import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:app/shared/domain/models.dart';
import 'package:app/shared/providers/app_providers.dart';
import 'package:app/shared/widgets/ui.dart';

class IdeasScreen extends ConsumerStatefulWidget {
  const IdeasScreen({super.key, required this.eventId});
  final String eventId;
  @override ConsumerState<IdeasScreen> createState() => _IdeasState();
}
class _IdeasState extends ConsumerState<IdeasScreen> {
  String _filter = 'all';
  bool _suggesting = false;
  Future<void> _suggest() async { setState(() => _suggesting = true); try { await ref.read(workspaceProvider.notifier).mutate((r) => r.suggestIdeas(widget.eventId)); } catch (e) { if (mounted) agToast(context, e.toString()); } finally { if (mounted) setState(() => _suggesting = false); } }
  Future<void> _details(Idea idea, String userId) async {
    await agSheet<void>(context, title: idea.title, child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      AGBadge(label: context.l10n.t(idea.source == 'ai' ? 'ideas.ai' : 'ideas.member')),
      const SizedBox(height: AGSpacing.lg), Text(context.l10n.t('event.personCost', {'amount': idea.cost.toStringAsFixed(0)}), style: Theme.of(context).textTheme.titleLarge),
      const SizedBox(height: AGSpacing.md), AGInfo(label: idea.location, icon: Icons.place_outlined),
      const SizedBox(height: AGSpacing.md), AGInfo(label: idea.duration, icon: Icons.schedule_rounded),
      if (idea.preferredTime.isNotEmpty) Padding(padding: const EdgeInsets.only(top: AGSpacing.md), child: Text(idea.preferredTime)),
      if (idea.notes.isNotEmpty) Padding(padding: const EdgeInsets.symmetric(vertical: AGSpacing.lg), child: Text(idea.notes)),
      if (idea.proposedBy == userId || idea.proposedBy == 'You') ...[
        const SizedBox(height: AGSpacing.lg), AGButton(label: context.l10n.t('event.edit'), onPressed: () { Navigator.pop(context); context.push('/events/${widget.eventId}/ideas/add?ideaId=${Uri.encodeComponent(idea.id)}'); }),
        TextButton(onPressed: () async { Navigator.pop(context); final confirmed = await agConfirm(context, title: context.l10n.t('ideas.deleteConfirm')); if (!confirmed || !mounted) return; try { await ref.read(workspaceProvider.notifier).mutate((r) => r.deleteIdea(widget.eventId, idea.id)); } catch (e) { if (mounted) agToast(context, e.toString()); } }, child: Text(context.l10n.t('event.delete'), style: TextStyle(color: context.colors.danger))),
      ],
    ]));
  }
  @override Widget build(BuildContext context) {
    final workspace = ref.watch(workspaceProvider).asData?.value;
    return AGPage(title: context.l10n.t('event.ideas'), bottom: AGButton(label: context.l10n.t('ideas.add'), icon: Icons.add_rounded, onPressed: () => context.push('/events/${widget.eventId}/ideas/add')), children: [
      Wrap(spacing: AGSpacing.sm, children: [for (final filter in ['all', 'mine', 'aiSuggested']) ChoiceChip(label: Text(context.l10n.t('ideas.$filter')), selected: _filter == filter, onSelected: (_) => setState(() => _filter = filter))]),
      AGAsync<PlanEvent>(value: ref.watch(eventProvider(widget.eventId)), onRetry: () => ref.read(workspaceProvider.notifier).refresh(), builder: (event) {
        final ideas = event.ideas.where((i) => _filter == 'all' || (_filter == 'mine' && (i.proposedBy == workspace?.user.id || i.proposedBy == 'You')) || (_filter == 'aiSuggested' && i.source == 'ai')).toList();
        final organizer = workspace?.groups.where((g) => g.id == event.groupId).firstOrNull?.members.any((m) => m.id == workspace.user.id && m.role == 'organizer') ?? false;
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          if (ideas.isEmpty) AGEmpty(title: context.l10n.t('ideas.empty'), action: context.l10n.t('ideas.add'), onAction: () => context.push('/events/${widget.eventId}/ideas/add')),
          for (final idea in ideas) Padding(padding: const EdgeInsets.only(bottom: AGSpacing.lg), child: AGIdeaCard(idea: idea, trailing: AGBadge(label: context.l10n.t(idea.source == 'ai' ? 'ideas.ai' : 'ideas.member')), onTap: () => _details(idea, workspace?.user.id ?? ''))),
          if (organizer) AGButton(label: context.l10n.t('ideas.suggest'), secondary: true, loading: _suggesting, icon: Icons.auto_awesome_rounded, onPressed: _suggest),
        ]);
      }),
    ]);
  }
}

class AddIdeaScreen extends ConsumerStatefulWidget {
  const AddIdeaScreen({super.key, required this.eventId, this.ideaId});
  final String eventId;
  final String? ideaId;
  @override ConsumerState<AddIdeaScreen> createState() => _AddIdeaState();
}
class _AddIdeaState extends ConsumerState<AddIdeaScreen> {
  final _form = GlobalKey<FormState>();
  final _title = TextEditingController(), _cost = TextEditingController(), _location = TextEditingController(), _duration = TextEditingController(), _time = TextEditingController(), _notes = TextEditingController();
  String _category = 'food';
  bool _saving = false, _initialized = false;
  static const _categories = {'food': '🍜', 'movie': '🍿', 'sports': '🎳', 'adventure': '🏕️', 'trip': '✈️', 'music': '🎵', 'games': '🎲', 'other': '✨'};
  @override void dispose() { for (final c in [_title, _cost, _location, _duration, _time, _notes]) { c.dispose(); } super.dispose(); }
  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    final workspace = ref.read(workspaceProvider).asData?.value;
    final idea = Idea(id: widget.ideaId ?? 'idea-${DateTime.now().microsecondsSinceEpoch}', title: _title.text.trim(), category: _category, cost: double.parse(_cost.text), location: _location.text.trim(), duration: _duration.text.trim(), preferredTime: _time.text.trim(), notes: _notes.text.trim(), proposedBy: workspace?.user.id ?? '');
    try { await ref.read(workspaceProvider.notifier).mutate((r) => r.addIdea(widget.eventId, idea)); if (mounted) { agToast(context, context.l10n.t('event.saved')); Navigator.pop(context); } }
    catch (e) { if (mounted) agToast(context, e.toString()); }
    finally { if (mounted) setState(() => _saving = false); }
  }
  @override Widget build(BuildContext context) => AGPage(title: context.l10n.t(widget.ideaId == null ? 'ideas.addTitle' : 'ideas.editTitle'), bottom: AGButton(label: context.l10n.t(widget.ideaId == null ? 'ideas.add' : 'ideas.save'), loading: _saving, onPressed: _save), children: [
    AGAsync<PlanEvent>(value: ref.watch(eventProvider(widget.eventId)), onRetry: () => ref.read(workspaceProvider.notifier).refresh(), builder: (event) {
      if (!_initialized) { final idea = event.ideas.where((i) => i.id == widget.ideaId).firstOrNull; if (idea != null) { _title.text = idea.title; _cost.text = idea.cost.toStringAsFixed(0); _location.text = idea.location; _duration.text = idea.duration; _time.text = idea.preferredTime; _notes.text = idea.notes; _category = _categories.containsKey(idea.category.toLowerCase()) ? idea.category.toLowerCase() : 'other'; } _initialized = true; }
      return Form(key: _form, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        AGField(label: context.l10n.t('ideas.title'), controller: _title, validator: (v) => v == null || v.trim().isEmpty ? context.l10n.t('event.titleRequired') : null),
        const SizedBox(height: AGSpacing.xl), AGSection(title: context.l10n.t('ideas.category')),
        Wrap(spacing: AGSpacing.md, runSpacing: AGSpacing.lg, children: [for (final item in _categories.entries) AGCategory(label: context.l10n.t('category.${item.key}'), emoji: item.value, selected: _category == item.key, onTap: () => setState(() => _category = item.key))]),
        const SizedBox(height: AGSpacing.xl), AGField(label: context.l10n.t('ideas.cost'), controller: _cost, keyboardType: const TextInputType.numberWithOptions(decimal: true), validator: (v) => double.tryParse(v ?? '') == null ? context.l10n.t('event.required') : double.parse(v!) < 0 ? context.l10n.t('ideas.negative') : null),
        const SizedBox(height: AGSpacing.lg), AGField(label: context.l10n.t('ideas.location'), controller: _location),
        const SizedBox(height: AGSpacing.lg), AGField(label: context.l10n.t('ideas.duration'), controller: _duration),
        const SizedBox(height: AGSpacing.lg), AGField(label: context.l10n.t('ideas.time'), controller: _time),
        const SizedBox(height: AGSpacing.lg), AGField(label: context.l10n.t('ideas.notes'), controller: _notes, maxLines: 3),
      ]));
    }),
  ]);
}
