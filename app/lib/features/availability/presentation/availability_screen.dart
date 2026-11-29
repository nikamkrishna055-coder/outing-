import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:app/shared/providers/app_providers.dart';
import 'package:app/shared/widgets/ui.dart';

class AvailabilityScreen extends ConsumerStatefulWidget {
  const AvailabilityScreen({super.key, required this.eventId});
  final String eventId;
  @override ConsumerState<AvailabilityScreen> createState() => _AvailabilityState();
}
class _AvailabilityState extends ConsumerState<AvailabilityScreen> {
  final Set<String> _selected = {};
  Map<String,int> _overlap = {};
  bool _loading = true, _saving = false;
  Object? _error;
  int _day = 0;
  static const _slots = ['morning', 'afternoon', 'evening', 'night'];
  @override void initState() { super.initState(); _load(); }
  Future<void> _load() async { setState(() { _loading = true; _error = null; }); try { final repo = ref.read(repositoryProvider); final values = await Future.wait([repo.getMyAvailability(widget.eventId), repo.getAvailabilityOverlap(widget.eventId)]); if (mounted) setState(() { _selected.addAll(values[0] as List<String>); _overlap = values[1] as Map<String,int>; }); } catch (e) { if (mounted) setState(() => _error = e); } finally { if (mounted) setState(() => _loading = false); } }
  String _dateKey(DateTime date) => '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  Future<void> _save() async { if (_selected.isEmpty) { agToast(context, context.l10n.t('availability.select')); return; } setState(() => _saving = true); try { await ref.read(workspaceProvider.notifier).mutate((r) => r.saveAvailability(widget.eventId, _selected.toList())); if (mounted) { agToast(context, context.l10n.t('event.saved')); Navigator.pop(context); } } catch (e) { if (mounted) agToast(context, e.toString()); } finally { if (mounted) setState(() => _saving = false); } }
  @override Widget build(BuildContext context) {
    final event = ref.watch(eventProvider(widget.eventId)).asData?.value;
    final start = event?.date ?? DateTime.now();
    final days = List.generate(event?.endDate == null ? 7 : (event!.endDate!.difference(start).inDays + 1).clamp(1, 14), (i) => DateTime(start.year, start.month, start.day + i));
    final day = days[_day.clamp(0, days.length - 1)];
    final prefix = _dateKey(day);
    return AGPage(title: context.l10n.t('availability.title'), bottom: _loading || _error != null ? null : AGButton(label: context.l10n.t('availability.save'), loading: _saving, onPressed: _save), children: [
      if (_loading) const AGSkeleton() else if (_error != null) AGError(error: _error, onRetry: _load) else ...[
        SingleChildScrollView(scrollDirection: Axis.horizontal, child: Row(children: [for (final (index, date) in days.indexed) Padding(padding: const EdgeInsets.only(right: AGSpacing.sm), child: ChoiceChip(label: Text(MaterialLocalizations.of(context).formatShortDate(date)), selected: _day == index, onSelected: (_) => setState(() => _day = index)))])),
        AGCard(child: Column(children: [for (final slot in _slots) CheckboxListTile(contentPadding: EdgeInsets.zero, title: Text(context.l10n.t('availability.$slot')), subtitle: Text(switch (slot) { 'morning' => '06:00 – 12:00', 'afternoon' => '12:00 – 17:00', 'evening' => '17:00 – 21:00', _ => '21:00 – 00:00' }), value: _selected.contains('$prefix:$slot'), onChanged: (v) => setState(() { v == true ? _selected.add('$prefix:$slot') : _selected.remove('$prefix:$slot'); }))])),
        Wrap(spacing: AGSpacing.sm, runSpacing: AGSpacing.sm, children: [
          ActionChip(label: Text(context.l10n.t('availability.allDay')), onPressed: () => setState(() => _selected.addAll(_slots.map((s) => '$prefix:$s')))),
          ActionChip(label: Text(context.l10n.t('availability.evenings')), onPressed: () => setState(() { _selected.removeWhere((s) => s.startsWith('$prefix:')); _selected.add('$prefix:evening'); })),
          ActionChip(label: Text(context.l10n.t('availability.copy')), onPressed: () => setState(() { final slots = _slots.where((s) => _selected.contains('$prefix:$s')).toList(); for (final date in days) { final key = _dateKey(date); _selected.removeWhere((s) => s.startsWith('$key:')); _selected.addAll(slots.map((s) => '$key:$s')); } })),
        ]),
        AGSection(title: context.l10n.t('availability.overlap')),
        AGCard(child: Column(children: [for (final slot in _slots) ListTile(contentPadding: EdgeInsets.zero, title: Text(context.l10n.t('availability.$slot')), trailing: AGBadge(label: context.l10n.t('availability.count', {'free': '${_overlap['$prefix:$slot'] ?? 0}', 'total': '${event?.headcount ?? 0}'}), icon: Icons.people_outline_rounded))])),
      ],
    ]);
  }
}
