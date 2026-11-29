import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:app/shared/providers/app_providers.dart';
import 'package:app/shared/widgets/ui.dart';

class BudgetScreen extends ConsumerStatefulWidget {
  const BudgetScreen({super.key, required this.eventId});
  final String eventId;
  @override ConsumerState<BudgetScreen> createState() => _BudgetState();
}
class _BudgetState extends ConsumerState<BudgetScreen> {
  final _amount = TextEditingController();
  final _flexible = TextEditingController();
  final _form = GlobalKey<FormState>();
  bool _loading = true, _saving = false;
  Object? _error;
  @override void initState() { super.initState(); _load(); }
  @override void dispose() { _amount.dispose(); _flexible.dispose(); super.dispose(); }
  Future<void> _load() async { setState(() { _loading = true; _error = null; }); try { final value = await ref.read(repositoryProvider).getMyBudget(widget.eventId); if (mounted) { _amount.text = value['amount']?.toString() ?? ''; _flexible.text = value['flexibility']?.toString() ?? ''; } } catch (e) { if (mounted) setState(() => _error = e); } finally { if (mounted) setState(() => _loading = false); } }
  Future<void> _save() async { if (!_form.currentState!.validate()) return; setState(() => _saving = true); try { await ref.read(workspaceProvider.notifier).mutate((r) => r.saveBudget(widget.eventId, double.parse(_amount.text), double.tryParse(_flexible.text))); if (mounted) { agToast(context, context.l10n.t('event.saved')); Navigator.pop(context); } } catch (e) { if (mounted) agToast(context, e.toString()); } finally { if (mounted) setState(() => _saving = false); } }
  @override Widget build(BuildContext context) => AGPage(title: context.l10n.t('budget.title'), bottom: _loading || _error != null ? null : AGButton(label: context.l10n.t('event.save'), loading: _saving, onPressed: _save), children: [
    if (_loading) const AGSkeleton() else if (_error != null) AGError(error: _error, onRetry: _load) else Form(key: _form, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Center(child: CircleAvatar(radius: AGSpacing.xxl, backgroundColor: context.colors.accentSoft, child: Icon(Icons.lock_outline_rounded, size: AGSpacing.xxl, color: context.colors.accent))),
      const SizedBox(height: AGSpacing.lg), Center(child: AGBadge(label: context.l10n.t('budget.private'), icon: Icons.lock_outline_rounded)),
      const SizedBox(height: AGSpacing.xl), AGCard(color: context.colors.accentSoft, child: Text(context.l10n.t('budget.note'))),
      const SizedBox(height: AGSpacing.xl), AGField(label: context.l10n.t('budget.title'), controller: _amount, keyboardType: const TextInputType.numberWithOptions(decimal: true), suffix: const Icon(Icons.currency_rupee_rounded), validator: (v) => double.tryParse(v ?? '') == null || double.parse(v!) < 0 ? context.l10n.t('budget.invalid') : null),
      ValueListenableBuilder<TextEditingValue>(valueListenable: _amount, builder: (context, value, child) => Slider(value: (double.tryParse(value.text) ?? 0).clamp(0, 10000), max: 10000, divisions: 100, label: '₹${(double.tryParse(value.text) ?? 0).toStringAsFixed(0)}', onChanged: (v) => _amount.text = v.toStringAsFixed(0))),
      Wrap(spacing: AGSpacing.sm, runSpacing: AGSpacing.sm, children: [for (final value in [300, 500, 800, 1000, 1500]) ActionChip(label: Text('₹$value'), onPressed: () => _amount.text = '$value')]),
      const SizedBox(height: AGSpacing.xl), AGField(label: context.l10n.t('budget.flexible'), controller: _flexible, keyboardType: const TextInputType.numberWithOptions(decimal: true), validator: (v) { if (v == null || v.isEmpty) return null; final value = double.tryParse(v); return value == null || value < (double.tryParse(_amount.text) ?? 0) ? context.l10n.t('budget.flexibleInvalid') : null; }),
      const SizedBox(height: AGSpacing.xl), Text(context.l10n.t('budget.note'), textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall),
    ])),
  ]);
}
