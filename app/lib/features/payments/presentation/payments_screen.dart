import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../shared/domain/models.dart';
import '../../../shared/providers/app_providers.dart';
import '../../../shared/widgets/ui.dart';

class PaymentsScreen extends ConsumerStatefulWidget {
  const PaymentsScreen({super.key, required this.eventId});
  final String eventId;
  @override
  ConsumerState<PaymentsScreen> createState() => _PaymentsState();
}

class _PaymentsState extends ConsumerState<PaymentsScreen> {
  bool busy = false;

  Future<void> mutate(Future<void> Function() action) async {
    setState(() => busy = true);
    try {
      await action();
    } catch (error) {
      if (mounted) agToast(context, error.toString());
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> pay(PlanEvent event, Payment mine) async {
    final upi = event.payeeUpiId;
    if (upi.isEmpty) {
      agToast(context, context.l10n.t('payments.setUpi'));
      return;
    }
    final uri = Uri(
      scheme: 'upi',
      host: 'pay',
      queryParameters: {
        'pa': upi,
        'pn': event.title,
        'am': mine.amount.toStringAsFixed(2),
        'cu': 'INR',
        'tn': event.title,
      },
    );
    try {
      if (!await launchUrl(uri, mode: LaunchMode.externalApplication) &&
          mounted) {
        agToast(context, context.l10n.t('payments.noUpi'));
      }
    } catch (_) {
      if (mounted) agToast(context, context.l10n.t('payments.noUpi'));
    }
  }

  Future<void> mark() async {
    final field = TextEditingController();
    final reference = await agSheet<String>(
      context,
      title: context.l10n.t('payments.paid'),
      child: Column(
        children: [
          AGField(
            label: context.l10n.t('payments.reference'),
            controller: field,
          ),
          const SizedBox(height: AGSpacing.lg),
          AGButton(
            label: context.l10n.t('payments.paid'),
            onPressed: () => Navigator.pop(context, field.text),
          ),
        ],
      ),
    );
    field.dispose();
    if (reference == null) return;
    await mutate(
      () => ref
          .read(workspaceProvider.notifier)
          .mutate((repo) => repo.markPaid(widget.eventId, reference)),
    );
  }

  Future<void> editPayee(PlanEvent event) async {
    final field = TextEditingController(text: event.payeeUpiId);
    final upi = await agSheet<String>(
      context,
      title: context.l10n.t('account.upi'),
      child: Column(
        children: [
          AGField(label: context.l10n.t('account.upi'), controller: field),
          const SizedBox(height: AGSpacing.lg),
          AGButton(
            label: context.l10n.t('event.save'),
            onPressed: () => Navigator.pop(context, field.text.trim()),
          ),
        ],
      ),
    );
    field.dispose();
    if (upi == null) return;
    await mutate(
      () => ref
          .read(workspaceProvider.notifier)
          .mutate((repo) => repo.updatePayee(widget.eventId, upi)),
    );
  }

  @override
  Widget build(BuildContext context) => AGPage(
    title: context.l10n.t('payments.title'),
    children: [
      AGAsync<PlanEvent>(
        value: ref.watch(eventProvider(widget.eventId)),
        onRetry: () => ref.read(workspaceProvider.notifier).refresh(),
        builder: (event) {
          final workspace = ref.watch(workspaceProvider).valueOrNull;
          final group = workspace?.groups
              .where((g) => g.id == event.groupId)
              .firstOrNull;
          final organizer =
              group?.members.any(
                (m) => m.id == workspace?.user.id && m.role == 'organizer',
              ) ??
              false;
          if (event.plan == null) {
            return AGEmpty(title: context.l10n.t('payments.none'));
          }
          final total = event.payments.fold<double>(
            0,
            (sum, payment) => sum + payment.amount,
          );
          final mine = event.payments
              .where((payment) => payment.userId == workspace?.user.id)
              .firstOrNull;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AGCard(
                color: context.colors.primarySoft,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.l10n.t('payments.total', {
                        'amount': total.toStringAsFixed(0),
                      }),
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    Text(
                      context.l10n.t('event.personCost', {
                        'amount': event.plan!.costPerPerson.toStringAsFixed(0),
                      }),
                    ),
                    AGBadge(
                      label: context.l10n.t('lock.${event.plan!.splitMode}'),
                    ),
                  ],
                ),
              ),
              if (mine != null)
                AGCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        context.l10n.t('payments.yours'),
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      Text(
                        context.l10n.t('payments.owe', {
                          'amount': mine.amount.toStringAsFixed(0),
                        }),
                      ),
                      const SizedBox(height: AGSpacing.lg),
                      AGButton(
                        label: context.l10n.t('payments.upi'),
                        onPressed: mine.status == 'confirmed'
                            ? null
                            : () => pay(event, mine),
                      ),
                      const SizedBox(height: AGSpacing.sm),
                      AGButton(
                        label: context.l10n.t('payments.paid'),
                        secondary: true,
                        loading: busy,
                        onPressed: mine.status == 'confirmed' ? null : mark,
                      ),
                    ],
                  ),
                ),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      context.l10n.t('payments.payee', {
                        'upi': event.payeeUpiId,
                      }),
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                  IconButton(
                    tooltip: context.l10n.t('payments.copy'),
                    onPressed: event.payeeUpiId.isEmpty
                        ? null
                        : () async {
                            await Clipboard.setData(
                              ClipboardData(text: event.payeeUpiId),
                            );
                            if (context.mounted) {
                              agToast(
                                context,
                                context.l10n.t('payments.copied'),
                              );
                            }
                          },
                    icon: const Icon(Icons.copy_rounded),
                  ),
                  if (organizer)
                    IconButton(
                      tooltip: context.l10n.t('event.edit'),
                      onPressed: () => editPayee(event),
                      icon: const Icon(Icons.edit_outlined),
                    ),
                ],
              ),
              AGSection(title: context.l10n.t('payments.tracker')),
              if (event.payments.isNotEmpty &&
                  event.payments.every(
                    (payment) => payment.status == 'confirmed',
                  ))
                AGInfo(
                  label: context.l10n.t('payments.allPaid'),
                  icon: Icons.celebration_rounded,
                ),
              for (final payment in event.payments)
                AGCard(
                  child: Row(
                    children: [
                      AGAvatar(name: payment.name),
                      const SizedBox(width: AGSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(payment.name),
                            Text('₹${payment.amount.toStringAsFixed(0)}'),
                          ],
                        ),
                      ),
                      AGBadge(
                        label: context.l10n.t(
                          'payments.${payment.status == 'marked_paid' ? 'marked' : payment.status}',
                        ),
                      ),
                      if (organizer && payment.status == 'marked_paid')
                        IconButton(
                          tooltip: context.l10n.t('payments.confirm'),
                          onPressed: busy
                              ? null
                              : () => mutate(
                                  () => ref
                                      .read(workspaceProvider.notifier)
                                      .mutate(
                                        (repo) => repo.confirmPayment(
                                          widget.eventId,
                                          payment.id,
                                        ),
                                      ),
                                ),
                          icon: const Icon(Icons.check_rounded),
                        ),
                    ],
                  ),
                ),
              if (organizer)
                TextButton.icon(
                  onPressed: busy
                      ? null
                      : () => mutate(
                          () => ref
                              .read(repositoryProvider)
                              .nudge(widget.eventId),
                        ),
                  icon: const Icon(Icons.notifications_active_outlined),
                  label: Text(context.l10n.t('payments.reminder')),
                ),
              Text(
                context.l10n.t('payments.note'),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          );
        },
      ),
    ],
  );
}
