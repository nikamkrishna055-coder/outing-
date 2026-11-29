import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:app/shared/domain/models.dart';
import 'package:app/shared/providers/app_providers.dart';
import 'package:app/shared/widgets/ui.dart';

class VotingScreen extends ConsumerStatefulWidget {
  const VotingScreen({super.key, required this.eventId});
  final String eventId;
  @override ConsumerState<VotingScreen> createState() => _VotingState();
}
class _VotingState extends ConsumerState<VotingScreen> {
  List<String> _ranking = [];
  bool _loading = true, _saving = false, _saved = false, _initialized = false;
  Object? _error;
  @override void initState() { super.initState(); _load(); }
  Future<void> _load() async { setState(() { _loading = true; _error = null; }); try { final ids = await ref.read(repositoryProvider).getMyRanking(widget.eventId); if (mounted) setState(() { _ranking = ids.toList(); _saved = ids.isNotEmpty; }); } catch (e) { if (mounted) setState(() => _error = e); } finally { if (mounted) setState(() => _loading = false); } }
  Future<void> _submit() async {
    setState(() => _saving = true);
    try { await ref.read(workspaceProvider.notifier).mutate((r) => r.submitRanking(widget.eventId, _ranking)); if (mounted) setState(() => _saved = true); }
    catch (e) { if (mounted) agToast(context, e.toString()); }
    finally { if (mounted) setState(() => _saving = false); }
  }
  @override Widget build(BuildContext context) => AGPage(title: context.l10n.t('voting.title'), children: [
    if (_loading) const AGSkeleton() else if (_error != null) AGError(error: _error, onRetry: _load) else AGAsync<PlanEvent>(value: ref.watch(eventProvider(widget.eventId)), onRetry: () => ref.read(workspaceProvider.notifier).refresh(), builder: (event) {
      final closed = DateTime.now().isAfter(event.votingDeadline) || event.status == EventStatus.locked || event.status == EventStatus.completed;
      if (!_initialized) { if (_ranking.isEmpty && !_saved) _ranking = event.ideas.map((i) => i.id).toList(); _initialized = true; }
      final ideas = {for (final idea in event.ideas) idea.id: idea};
      final ranked = _ranking.where(ideas.containsKey).toList();
      final remaining = event.ideas.where((i) => !ranked.contains(i.id)).toList();
      final left = event.votingDeadline.difference(DateTime.now());
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(context.l10n.t('voting.help')), const SizedBox(height: AGSpacing.lg),
        AGBadge(label: context.l10n.t(closed ? 'voting.closed' : 'voting.closes', {'days': '${left.inDays}', 'hours': '${left.inHours % 24}'}), color: context.colors.warning, icon: Icons.schedule_rounded),
        if (_saved) ...[const SizedBox(height: AGSpacing.lg), AGCard(color: context.colors.accentSoft, child: Row(children: [Icon(Icons.check_circle_rounded, color: context.colors.success), const SizedBox(width: AGSpacing.md), Expanded(child: Text(context.l10n.t('voting.saved'))), if (!closed) TextButton(onPressed: () => setState(() => _saved = false), child: Text(context.l10n.t('event.edit')))]))],
        const SizedBox(height: AGSpacing.lg),
        if (event.ideas.isEmpty) AGEmpty(title: context.l10n.t('ideas.empty'), action: context.l10n.t('ideas.add'), onAction: () => context.push('/events/${event.id}/ideas/add')),
        ReorderableListView.builder(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), buildDefaultDragHandles: false, itemCount: ranked.length, onReorder: (oldIndex, newIndex) { if (closed || _saved) return; setState(() { if (newIndex > oldIndex) newIndex--; final value = ranked.removeAt(oldIndex); ranked.insert(newIndex, value); _ranking = ranked; }); }, itemBuilder: (context, index) {
          final idea = ideas[ranked[index]]!;
          return Padding(key: ValueKey(idea.id), padding: const EdgeInsets.only(bottom: AGSpacing.md), child: AGCard(child: Row(children: [CircleAvatar(backgroundColor: context.colors.primarySoft, foregroundColor: context.colors.primaryDark, child: Text('${index + 1}')), const SizedBox(width: AGSpacing.md), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(idea.title, style: Theme.of(context).textTheme.titleMedium), Text(context.l10n.t('event.personCost', {'amount': idea.cost.toStringAsFixed(0)}))])), if (!closed && !_saved) ...[IconButton(tooltip: context.l10n.t('voting.remove'), onPressed: () => setState(() => _ranking.remove(idea.id)), icon: const Icon(Icons.remove_circle_outline_rounded)), ReorderableDragStartListener(index: index, child: const Padding(padding: EdgeInsets.all(AGSpacing.md), child: Icon(Icons.drag_handle_rounded)))]])));
        }),
        if (remaining.isNotEmpty) ...[AGSection(title: context.l10n.t('voting.uninterested')), for (final idea in remaining) Padding(padding: const EdgeInsets.only(bottom: AGSpacing.md), child: AGIdeaCard(idea: idea, trailing: !closed && !_saved ? IconButton(tooltip: context.l10n.t('voting.addBack'), onPressed: () => setState(() => _ranking.add(idea.id)), icon: const Icon(Icons.add_circle_outline_rounded)) : null))],
        if (!closed && !_saved && event.ideas.isNotEmpty) AGButton(label: context.l10n.t('voting.submit'), loading: _saving, onPressed: _submit),
      ]);
    }),
  ]);
}
