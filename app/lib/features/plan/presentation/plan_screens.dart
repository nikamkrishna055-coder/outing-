import 'dart:ui' as ui;
import 'dart:typed_data';
import 'package:add_2_calendar/add_2_calendar.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import '../../../shared/domain/models.dart';
import '../../../shared/providers/app_providers.dart';
import '../../../shared/widgets/ui.dart';

class LockPlanScreen extends ConsumerStatefulWidget {
  const LockPlanScreen({super.key, required this.eventId});
  final String eventId;
  @override
  ConsumerState<LockPlanScreen> createState() => _LockState();
}

class _LockState extends ConsumerState<LockPlanScreen> {
  final venue = TextEditingController();
  final shares = <String, TextEditingController>{};
  DateTime? date;
  bool custom = false, busy = false, seeded = false;
  @override
  void dispose() {
    venue.dispose();
    for (final field in shares.values) {
      field.dispose();
    }
    super.dispose();
  }

  Future<void> chooseDate(PlanEvent event) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: date ?? event.date,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 730)),
    );
    if (picked == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(date ?? event.date),
    );
    if (time != null && mounted) {
      setState(
        () => date = DateTime(
          picked.year,
          picked.month,
          picked.day,
          time.hour,
          time.minute,
        ),
      );
    }
  }

  Future<void> lock(PlanEvent event, Group? group) async {
    final recommendation = event.recommendation;
    if (recommendation == null || recommendation.stale) {
      agToast(context, context.l10n.t('results.recompute'));
      return;
    }
    final amounts = <String, double>{};
    if (custom) {
      for (final member in group?.members ?? <Member>[]) {
        final value = double.tryParse(shares[member.id]?.text ?? '');
        if (value == null || value < 0) {
          agToast(context, context.l10n.t('lock.customInvalid'));
          return;
        }
        amounts[member.id] = value;
      }
      final expected =
          recommendation.costPerPerson * (group?.members.length ?? 0);
      if (amounts.isEmpty ||
          (amounts.values.fold<double>(0, (sum, value) => sum + value) -
                      expected)
                  .abs() >
              0.01) {
        agToast(context, context.l10n.t('lock.customInvalid'));
        return;
      }
    }
    setState(() => busy = true);
    try {
      await ref
          .read(workspaceProvider.notifier)
          .mutate(
            (repo) => repo.lockPlan(
              widget.eventId,
              date: date ?? event.date,
              location: venue.text.trim(),
              splitMode: custom ? 'custom' : 'equal',
              customShares: custom ? amounts : null,
            ),
          );
      if (mounted) context.go('/events/${event.id}/plan');
    } catch (error) {
      if (mounted) agToast(context, error.toString());
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => AGPage(
    title: context.l10n.t('event.lock'),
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
          if (event.recommendation == null ||
              !organizer ||
              event.status == EventStatus.locked) {
            return AGEmpty(title: context.l10n.t('event.organizerOnly'));
          }
          if (!seeded) {
            venue.text = event.recommendation!.location;
            seeded = true;
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AGCard(
                color: context.colors.accentSoft,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      event.recommendation!.title,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    Text(
                      context.l10n.t('event.personCost', {
                        'amount': event.recommendation!.costPerPerson
                            .toStringAsFixed(0),
                      }),
                    ),
                  ],
                ),
              ),
              ListTile(
                title: Text(context.l10n.t('lock.date')),
                subtitle: Text(
                  MaterialLocalizations.of(
                    context,
                  ).formatMediumDate(date ?? event.date),
                ),
                trailing: const Icon(Icons.calendar_month_outlined),
                onTap: () => chooseDate(event),
              ),
              AGField(label: context.l10n.t('lock.venue'), controller: venue),
              SegmentedButton<bool>(
                segments: [
                  ButtonSegment(
                    value: false,
                    label: Text(context.l10n.t('lock.equal')),
                  ),
                  ButtonSegment(
                    value: true,
                    label: Text(context.l10n.t('lock.custom')),
                  ),
                ],
                selected: {custom},
                onSelectionChanged: (value) =>
                    setState(() => custom = value.first),
              ),
              if (custom && group != null) ...[
                Text(
                  context.l10n.t('lock.customHelp'),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                for (final member in group.members)
                  Padding(
                    padding: const EdgeInsets.only(top: AGSpacing.md),
                    child: AGField(
                      label: member.name,
                      controller: shares.putIfAbsent(
                        member.id,
                        () => TextEditingController(
                          text: event.recommendation!.costPerPerson
                              .toStringAsFixed(0),
                        ),
                      ),
                      keyboardType: TextInputType.number,
                    ),
                  ),
              ],
              AGInfo(
                label: context.l10n.t('lock.notified'),
                icon: Icons.notifications_active_outlined,
              ),
              Semantics(
                button: true,
                label: context.l10n.t('lock.holdHelp'),
                onTap: busy ? null : () => lock(event, group),
                child: InkWell(
                  onLongPress: busy ? null : () => lock(event, group),
                  borderRadius: BorderRadius.circular(AGRadii.pill),
                  child: Container(
                    height: 56,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: context.colors.primary,
                      borderRadius: BorderRadius.circular(AGRadii.pill),
                    ),
                    child: Text(
                      context.l10n.t('lock.hold'),
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: context.colors.textOnPrimary,
                      ),
                    ),
                  ),
                ),
              ),
              Text(
                context.l10n.t('lock.holdHelp'),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          );
        },
      ),
    ],
  );
}

class FinalPlanScreen extends ConsumerStatefulWidget {
  const FinalPlanScreen({super.key, required this.eventId});
  final String eventId;
  @override
  ConsumerState<FinalPlanScreen> createState() => _FinalState();
}

class _FinalState extends ConsumerState<FinalPlanScreen> {
  bool busy = false;
  Future<void> respond(String status) async {
    setState(() => busy = true);
    try {
      await ref
          .read(workspaceProvider.notifier)
          .mutate((repo) => repo.rsvp(widget.eventId, status));
    } catch (error) {
      if (mounted) agToast(context, error.toString());
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> reopen() async {
    if (!await agConfirm(
      context,
      title: context.l10n.t('plan.reopen'),
      message: context.l10n.t('plan.reopenWarning'),
    )) {
      return;
    }
    try {
      await ref
          .read(workspaceProvider.notifier)
          .mutate((repo) => repo.unlockPlan(widget.eventId));
      if (mounted) context.go('/events/${widget.eventId}');
    } catch (error) {
      if (mounted) agToast(context, error.toString());
    }
  }

  @override
  Widget build(BuildContext context) => AGPage(
    title: context.l10n.t('event.final'),
    children: [
      AGAsync<PlanEvent>(
        value: ref.watch(eventProvider(widget.eventId)),
        onRetry: () => ref.read(workspaceProvider.notifier).refresh(),
        builder: (event) {
          final plan = event.plan;
          if (plan == null) {
            return AGEmpty(title: context.l10n.t('payments.none'));
          }
          final workspace = ref.watch(workspaceProvider).valueOrNull;
          final group = workspace?.groups
              .where((g) => g.id == event.groupId)
              .firstOrNull;
          final organizer =
              group?.members.any(
                (m) => m.id == workspace?.user.id && m.role == 'organizer',
              ) ??
              false;
          final selected = event.rsvps[workspace?.user.id];
          final open =
              DateTime.now().isBefore(event.rsvpDeadline) &&
              event.status == EventStatus.locked;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AGBadge(
                label: context.l10n.t('event.banner.locked'),
                icon: Icons.lock_rounded,
                color: context.colors.success,
              ),
              AGCard(
                color: context.colors.accentSoft,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      plan.title,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: AGSpacing.md),
                    Text(
                      '${MaterialLocalizations.of(context).formatMediumDate(plan.date)} · ${TimeOfDay.fromDateTime(plan.date).format(context)}',
                    ),
                    Text(plan.location),
                    Text(
                      context.l10n.t('event.personCost', {
                        'amount': plan.costPerPerson.toStringAsFixed(0),
                      }),
                    ),
                    AGScoreRing(score: plan.fitScore, size: 112),
                  ],
                ),
              ),
              AGSection(title: context.l10n.t('plan.areYouIn')),
              if (!open) Text(context.l10n.t('plan.rsvpClosed')),
              Wrap(
                spacing: AGSpacing.sm,
                runSpacing: AGSpacing.sm,
                children: [
                  for (final (status, icon, color) in [
                    (
                      'in',
                      Icons.check_circle_outline_rounded,
                      context.colors.success,
                    ),
                    (
                      'maybe',
                      Icons.help_outline_rounded,
                      context.colors.warning,
                    ),
                    ('out', Icons.cancel_outlined, context.colors.danger),
                  ])
                    ChoiceChip(
                      label: Text(context.l10n.t('plan.$status')),
                      avatar: Icon(icon, size: 18, color: color),
                      selected: selected == status,
                      onSelected: !open || busy ? null : (_) => respond(status),
                    ),
                ],
              ),
              AGSection(title: context.l10n.t('plan.attendance')),
              if (group != null)
                for (final member in group.members)
                  ListTile(
                    leading: AGAvatar(name: member.name),
                    title: Text(member.name),
                    trailing: AGBadge(
                      label: context.l10n.t(
                        'plan.${event.rsvps[member.id] ?? 'pending'}',
                      ),
                    ),
                  ),
              AGButton(
                label: context.l10n.t('plan.calendar'),
                secondary: true,
                icon: Icons.calendar_month_outlined,
                onPressed: () => Add2Calendar.addEvent2Cal(
                  Event(
                    title: plan.title,
                    description: event.title,
                    location: plan.location,
                    startDate: plan.date,
                    endDate: plan.date.add(const Duration(hours: 3)),
                  ),
                ),
              ),
              AGButton(
                label: context.l10n.t('plan.share'),
                secondary: true,
                icon: Icons.share_outlined,
                onPressed: () => context.push('/events/${event.id}/share'),
              ),
              AGButton(
                label: context.l10n.t('plan.payments'),
                onPressed: () => context.push('/events/${event.id}/payments'),
              ),
              TextButton(
                onPressed: () =>
                    context.push('/events/${event.id}/recommendation/why'),
                child: Text(context.l10n.t('results.why')),
              ),
              if (organizer && event.status == EventStatus.locked)
                TextButton(
                  onPressed: reopen,
                  child: Text(
                    context.l10n.t('plan.reopen'),
                    style: TextStyle(color: context.colors.danger),
                  ),
                ),
            ],
          );
        },
      ),
    ],
  );
}

class SharePlanScreen extends ConsumerStatefulWidget {
  const SharePlanScreen({super.key, required this.eventId});
  final String eventId;
  @override
  ConsumerState<SharePlanScreen> createState() => _ShareState();
}

class _ShareState extends ConsumerState<SharePlanScreen> {
  final imageKey = GlobalKey();
  String style = 'light';
  Future<Uint8List?> capture() async {
    final boundary =
        imageKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    if (boundary == null) return null;
    final image = await boundary.toImage(pixelRatio: 2);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    return data?.buffer.asUint8List();
  }

  Future<void> share() async {
    try {
      final bytes = await capture();
      if (bytes == null) return;
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile.fromData(bytes, mimeType: 'image/png')],
          fileNameOverrides: ['agreego-plan.png'],
        ),
      );
    } catch (error) {
      if (mounted) agToast(context, error.toString());
    }
  }

  Future<void> save() async {
    try {
      final bytes = await capture();
      if (bytes == null) return;
      final path = await FilePicker.platform.saveFile(
        fileName: 'agreego-plan.png',
        type: FileType.custom,
        allowedExtensions: ['png'],
        bytes: bytes,
      );
      if (path != null && mounted) {
        agToast(context, context.l10n.t('event.saved'));
      }
    } catch (error) {
      if (mounted) agToast(context, error.toString());
    }
  }

  @override
  Widget build(BuildContext context) => AGPage(
    title: context.l10n.t('share.title'),
    children: [
      AGAsync<PlanEvent>(
        value: ref.watch(eventProvider(widget.eventId)),
        onRetry: () => ref.read(workspaceProvider.notifier).refresh(),
        builder: (event) {
          final plan = event.plan;
          if (plan == null) {
            return AGEmpty(title: context.l10n.t('payments.none'));
          }
          final background = style == 'dark'
              ? context.colors.textPrimary
              : style == 'colorful'
              ? context.colors.accentSoft
              : context.colors.surface;
          final foreground = style == 'dark'
              ? context.colors.surface
              : context.colors.textPrimary;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              RepaintBoundary(
                key: imageKey,
                child: Container(
                  padding: const EdgeInsets.all(AGSpacing.xxl),
                  color: background,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.l10n.t('share.brand'),
                        style: Theme.of(
                          context,
                        ).textTheme.titleLarge?.copyWith(color: foreground),
                      ),
                      const SizedBox(height: AGSpacing.xxl),
                      Text(
                        plan.title,
                        style: Theme.of(
                          context,
                        ).textTheme.headlineSmall?.copyWith(color: foreground),
                      ),
                      const SizedBox(height: AGSpacing.lg),
                      Text(
                        '${MaterialLocalizations.of(context).formatMediumDate(plan.date)} · ${TimeOfDay.fromDateTime(plan.date).format(context)}',
                        style: TextStyle(color: foreground),
                      ),
                      Text(plan.location, style: TextStyle(color: foreground)),
                      Text(
                        context.l10n.t('event.personCost', {
                          'amount': plan.costPerPerson.toStringAsFixed(0),
                        }),
                        style: TextStyle(color: foreground),
                      ),
                      Text(
                        context.l10n.t('share.confirmed', {
                          'count':
                              '${event.rsvps.values.where((status) => status == 'in').length}',
                        }),
                        style: TextStyle(color: foreground),
                      ),
                    ],
                  ),
                ),
              ),
              SegmentedButton<String>(
                segments: [
                  for (final option in ['light', 'dark', 'colorful'])
                    ButtonSegment(
                      value: option,
                      label: Text(context.l10n.t('share.$option')),
                    ),
                ],
                selected: {style},
                onSelectionChanged: (value) =>
                    setState(() => style = value.first),
              ),
              AGButton(
                label: context.l10n.t('share.whatsapp'),
                icon: Icons.share_rounded,
                onPressed: share,
              ),
              AGButton(
                label: context.l10n.t('share.save'),
                secondary: true,
                icon: Icons.download_rounded,
                onPressed: save,
              ),
              AGButton(
                label: context.l10n.t('share.more'),
                secondary: true,
                onPressed: share,
              ),
            ],
          );
        },
      ),
    ],
  );
}
