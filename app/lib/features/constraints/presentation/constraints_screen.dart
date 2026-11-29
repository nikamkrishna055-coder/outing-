import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:app/shared/domain/models.dart';
import 'package:app/shared/providers/app_providers.dart';
import 'package:app/shared/widgets/ui.dart';

class ConstraintsScreen extends ConsumerStatefulWidget {
  const ConstraintsScreen({super.key, required this.eventId});
  final String eventId;
  @override ConsumerState<ConstraintsScreen> createState() => _ConstraintsState();
}
class _ConstraintsState extends ConsumerState<ConstraintsScreen> {
  final _text = TextEditingController();
  List<ConstraintItem> _items = [];
  bool _loading = true, _parsing = false, _saving = false;
  Object? _error;
  @override void initState() { super.initState(); _load(); }
  @override void dispose() { _text.dispose(); super.dispose(); }
  Future<void> _load() async { setState(() { _loading = true; _error = null; }); try { final items = await ref.read(repositoryProvider).getMyConstraints(widget.eventId); if (mounted) setState(() => _items = items.toList()); } catch (e) { if (mounted) setState(() => _error = e); } finally { if (mounted) setState(() => _loading = false); } }
  Future<void> _parse() async {
    if (_text.text.trim().isEmpty) return;
    setState(() => _parsing = true);
    try { final parsed = await ref.read(repositoryProvider).parseConstraints(widget.eventId, _text.text.trim()); if (mounted) { setState(() => _items.addAll(parsed)); if (parsed.isEmpty) agToast(context, context.l10n.t('constraints.empty')); } }
    catch (_) { if (mounted) agToast(context, context.l10n.t('constraints.failed')); }
    finally { if (mounted) setState(() => _parsing = false); }
  }
  Future<void> _edit([ConstraintItem? item]) async {
    final controller = TextEditingController(text: item?.value);
    var type = item?.type ?? 'time';
    var hard = item?.hard ?? false;
    final result = await showDialog<ConstraintItem>(context: context, builder: (dialogContext) => StatefulBuilder(builder: (context, update) => AlertDialog(title: Text(context.l10n.t('constraints.add')), content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
      DropdownButtonFormField<String>(initialValue: type, decoration: InputDecoration(labelText: context.l10n.t('constraints.type')), items: ['time', 'budget', 'category', 'dietary', 'travel', 'vibe', 'attendance'].map((t) => DropdownMenuItem(value: t, child: Text(context.l10n.t('constraints.$t')))).toList(), onChanged: (v) => update(() => type = v!)),
      const SizedBox(height: AGSpacing.lg), AGField(label: context.l10n.t('constraints.value'), controller: controller, maxLines: 2),
      SwitchListTile(title: Text(context.l10n.t(hard ? 'constraints.hard' : 'constraints.soft')), value: hard, onChanged: (v) => update(() => hard = v)),
    ])), actions: [TextButton(onPressed: () => Navigator.pop(context), child: Text(context.l10n.t('event.cancel'))), TextButton(onPressed: () { if (controller.text.trim().isNotEmpty) Navigator.pop(context, ConstraintItem(id: item?.id ?? 'constraint-${DateTime.now().microsecondsSinceEpoch}', type: type, value: controller.text.trim(), hard: hard)); }, child: Text(context.l10n.t('event.save')))])));
    controller.dispose();
    if (result != null && mounted) setState(() { if (item == null) { _items.add(result); } else { _items[_items.indexWhere((i) => i.id == item.id)] = result; } });
  }
  Future<void> _save() async { setState(() => _saving = true); try { await ref.read(workspaceProvider.notifier).mutate((r) => r.saveConstraints(widget.eventId, _items)); if (mounted) { agToast(context, context.l10n.t('event.saved')); Navigator.pop(context); } } catch (e) { if (mounted) agToast(context, e.toString()); } finally { if (mounted) setState(() => _saving = false); } }
  @override Widget build(BuildContext context) => AGPage(title: context.l10n.t('constraints.title'), bottom: _loading || _error != null ? null : AGButton(label: context.l10n.t('constraints.save'), loading: _saving, onPressed: _save), children: [
    if (_loading) const AGSkeleton() else if (_error != null) AGError(error: _error, onRetry: _load) else ...[
      AGField(label: context.l10n.t('constraints.title'), hint: context.l10n.t('constraints.hint'), controller: _text, maxLines: 4),
      AGButton(label: context.l10n.t('constraints.understand'), loading: _parsing, icon: Icons.auto_awesome_rounded, onPressed: _parse),
      if (_parsing) const AGSkeleton(),
      if (_items.isEmpty && !_parsing) AGEmpty(title: context.l10n.t('constraints.empty')),
      for (final type in _items.map((i) => i.type).toSet()) ...[
        AGSection(title: context.l10n.t('constraints.$type')),
        for (final item in _items.where((i) => i.type == type)) AGCard(color: item.hard ? context.colors.accentSoft : context.colors.surface, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [Expanded(child: Text(item.value, style: Theme.of(context).textTheme.titleMedium)), IconButton(tooltip: context.l10n.t('event.edit'), onPressed: () => _edit(item), icon: const Icon(Icons.edit_outlined)), IconButton(tooltip: context.l10n.t('event.delete'), onPressed: () => setState(() => _items.removeWhere((i) => i.id == item.id)), icon: const Icon(Icons.close_rounded))]),
          Row(children: [FilterChip(label: Text(context.l10n.t(item.hard ? 'constraints.hard' : 'constraints.soft')), selected: item.hard, onSelected: (v) => setState(() => _items[_items.indexOf(item)] = item.copyWith(hard: v))), if (type == 'budget') ...[const SizedBox(width: AGSpacing.sm), Expanded(child: Text(context.l10n.t('budget.private'), style: Theme.of(context).textTheme.bodySmall))]]),
        ])),
      ],
      AGButton(label: context.l10n.t('constraints.add'), secondary: true, icon: Icons.add_rounded, onPressed: _edit),
    ],
  ]);
}
