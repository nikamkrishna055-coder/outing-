import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:app/shared/domain/models.dart';
import 'package:app/shared/providers/app_providers.dart';
import 'package:app/shared/widgets/ui.dart';

bool _isOrganizer(Group group, String userId) => group.members.any(
  (member) => member.id == userId && member.role == 'organizer',
);

Future<void> _groupMutation(
  BuildContext context,
  WidgetRef ref,
  Future<void> Function() action, {
  String? success,
}) async {
  try {
    await action();
    await ref.read(workspaceProvider.notifier).refresh();
    if (context.mounted && success != null) {
      agToast(context, context.l10n.t(success));
    }
  } catch (_) {
    if (context.mounted) agToast(context, context.l10n.t('account.error'));
  }
}

class GroupsScreen extends ConsumerStatefulWidget {
  const GroupsScreen({super.key});
  @override
  ConsumerState<GroupsScreen> createState() => _GroupsScreenState();
}

class _GroupsScreenState extends ConsumerState<GroupsScreen> {
  String _query = '';
  @override
  Widget build(BuildContext context) => RefreshIndicator(
    onRefresh: () => ref.read(workspaceProvider.notifier).refresh(),
    child: AGPage(
      title: context.l10n.t('groups.title'),
      back: false,
      actions: [
        IconButton(
          tooltip: context.l10n.t('groups.joinQr'),
          onPressed: () => context.push('/groups/scan'),
          icon: const Icon(Icons.qr_code_scanner_rounded),
        ),
      ],
      children: [
        TextField(
          decoration: InputDecoration(
            hintText: context.l10n.t('groups.search'),
            prefixIcon: const Icon(Icons.search_rounded),
          ),
          onChanged: (value) =>
              setState(() => _query = value.toLowerCase().trim()),
        ),
        const SizedBox(height: AGSpacing.xl),
        AGAsync<Workspace>(
          value: ref.watch(workspaceProvider),
          onRetry: () => ref.invalidate(workspaceProvider),
          builder: (workspace) {
            final groups = workspace.groups
                .where((group) => group.name.toLowerCase().contains(_query))
                .toList();
            if (workspace.groups.isEmpty) {
              return Column(
                children: [
                  AGEmpty(
                    title: context.l10n.t('groups.empty'),
                    message: context.l10n.t('groups.emptyBody'),
                    icon: Icons.groups_rounded,
                    action: context.l10n.t('groups.create'),
                    onAction: () => context.push('/groups/create'),
                  ),
                  TextButton(
                    onPressed: () => context.push('/groups/scan'),
                    child: Text(context.l10n.t('groups.joinCode')),
                  ),
                ],
              );
            }
            if (groups.isEmpty) {
              return AGEmpty(
                title: context.l10n.t('account.emptySearch'),
                message: context.l10n.t('account.emptySearchBody'),
                icon: Icons.search_rounded,
              );
            }
            return Column(
              children: groups.map((group) {
                final count = workspace.events
                    .where(
                      (event) =>
                          event.groupId == group.id &&
                          event.status != EventStatus.completed,
                    )
                    .length;
                return Padding(
                  padding: const EdgeInsets.only(bottom: AGSpacing.lg),
                  child: AGCard(
                    onTap: () => context.push('/groups/${group.id}'),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CircleAvatar(
                          radius: 30,
                          backgroundColor: context.colors.accentSoft,
                          child: Text(
                            group.emoji,
                            style: Theme.of(context).textTheme.headlineMedium,
                          ),
                        ),
                        const SizedBox(width: AGSpacing.lg),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                group.name,
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                              const SizedBox(height: AGSpacing.xs),
                              Text(
                                context.l10n.t('groups.membersCount', {
                                  'count': '${group.members.length}',
                                }),
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                              const SizedBox(height: AGSpacing.md),
                              if (count > 0)
                                AGBadge(
                                  label: count == 1
                                      ? context.l10n.t('groups.oneActive')
                                      : context.l10n.t('groups.activeCount', {
                                          'count': '$count',
                                        }),
                                )
                              else
                                Text(
                                  context.l10n.t('groups.noActive'),
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          color: context.colors.textSecondary,
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            );
          },
        ),
        const SizedBox(height: AGSpacing.sm),
        AGButton(
          label: context.l10n.t('groups.new'),
          icon: Icons.add_rounded,
          onPressed: () => context.push('/groups/create'),
        ),
      ],
    ),
  );
}

class CreateGroupScreen extends ConsumerStatefulWidget {
  const CreateGroupScreen({super.key});
  @override
  ConsumerState<CreateGroupScreen> createState() => _CreateGroupScreenState();
}

class _CreateGroupScreenState extends ConsumerState<CreateGroupScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _description = TextEditingController();
  String _emoji = '👋';
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _chooseEmoji() async {
    final emoji = await agSheet<String>(
      context,
      title: context.l10n.t('groups.chooseEmoji'),
      child: Wrap(
        spacing: AGSpacing.md,
        runSpacing: AGSpacing.md,
        children:
            [
                  '👋',
                  '🎳',
                  '🍕',
                  '🏕️',
                  '🎬',
                  '🎮',
                  '⚽',
                  '☕',
                  '🎉',
                  '🏖️',
                  '🎵',
                  '🚀',
                ]
                .map(
                  (emoji) => InkWell(
                    borderRadius: BorderRadius.circular(AGRadii.medium),
                    onTap: () => Navigator.of(context).pop(emoji),
                    child: Padding(
                      padding: const EdgeInsets.all(AGSpacing.lg),
                      child: Text(
                        emoji,
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                    ),
                  ),
                )
                .toList(),
      ),
    );
    if (emoji != null && mounted) setState(() => _emoji = emoji);
  }

  Future<void> _create() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      final group = await ref
          .read(repositoryProvider)
          .createGroup(_name.text.trim(), _emoji, _description.text.trim());
      await ref.read(workspaceProvider.notifier).refresh();
      if (!mounted) return;
      agToast(context, context.l10n.t('groups.created'));
      context.go('/groups/${group.id}/invite');
    } catch (_) {
      if (mounted) agToast(context, context.l10n.t('account.error'));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => AGPage(
    title: context.l10n.t('groups.createTitle'),
    children: [
      const SizedBox(height: AGSpacing.xl),
      Center(
        child: Semantics(
          button: true,
          label: context.l10n.t('groups.chooseEmoji'),
          child: InkWell(
            onTap: _chooseEmoji,
            borderRadius: BorderRadius.circular(64),
            child: Stack(
              children: [
                CircleAvatar(
                  radius: 56,
                  backgroundColor: context.colors.accentSoft,
                  child: Text(
                    _emoji,
                    style: Theme.of(context).textTheme.displayMedium,
                  ),
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: CircleAvatar(
                    radius: 18,
                    backgroundColor: context.colors.primary,
                    child: Icon(
                      Icons.edit_rounded,
                      size: 18,
                      color: context.colors.surface,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      const SizedBox(height: AGSpacing.xxl),
      Form(
        key: _form,
        child: Column(
          children: [
            AGField(
              label: context.l10n.t('groups.name'),
              hint: context.l10n.t('groups.nameHint'),
              controller: _name,
              validator: (value) {
                final length = (value ?? '').trim().length;
                return length < 2 || length > 40
                    ? context.l10n.t('groups.invalidName')
                    : null;
              },
            ),
            const SizedBox(height: AGSpacing.xl),
            AGField(
              label: context.l10n.t('groups.description'),
              hint: context.l10n.t('groups.descriptionHint'),
              controller: _description,
              maxLines: 4,
            ),
          ],
        ),
      ),
      const SizedBox(height: AGSpacing.xxl),
      AGButton(
        label: context.l10n.t('groups.create'),
        loading: _busy,
        onPressed: _create,
      ),
    ],
  );
}

class InviteScreen extends ConsumerWidget {
  const InviteScreen({super.key, required this.groupId});
  final String groupId;

  Future<void> _share(
    BuildContext context,
    Group group, {
    bool whatsapp = false,
  }) async {
    final link = 'https://agreego.app/join/${group.inviteCode}';
    final message = context.l10n.t('groups.inviteMessage', {
      'name': group.name,
      'link': link,
    });
    try {
      if (whatsapp &&
          await launchUrl(
            Uri.https('wa.me', '/', {'text': message}),
            mode: LaunchMode.externalApplication,
          )) {
        return;
      }
      await SharePlus.instance.share(
        ShareParams(text: message, title: group.name),
      );
    } catch (_) {
      await Clipboard.setData(ClipboardData(text: link));
      if (context.mounted) agToast(context, context.l10n.t('account.copied'));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => AGPage(
    title: context.l10n.t('groups.invite'),
    children: [
      AGAsync<Group>(
        value: ref.watch(groupProvider(groupId)),
        onRetry: () => ref.invalidate(workspaceProvider),
        builder: (group) {
          final link = 'https://agreego.app/join/${group.inviteCode}';
          final userId =
              ref.watch(workspaceProvider).valueOrNull?.user.id ?? '';
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                context.l10n.t('groups.inviteTitle', {'name': group.name}),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: AGSpacing.md),
              Text(
                context.l10n.t('groups.scanShare'),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: AGSpacing.xl),
              AGCard(
                child: Column(
                  children: [
                    Text(
                      group.emoji,
                      style: Theme.of(context).textTheme.displaySmall,
                    ),
                    const SizedBox(height: AGSpacing.md),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 260),
                      child: QrImageView(
                        data: link,
                        eyeStyle: QrEyeStyle(
                          eyeShape: QrEyeShape.square,
                          color: context.colors.accent,
                        ),
                        dataModuleStyle: QrDataModuleStyle(
                          dataModuleShape: QrDataModuleShape.square,
                          color: context.colors.accent,
                        ),
                        semanticsLabel: context.l10n.t('groups.joinQr'),
                      ),
                    ),
                    const SizedBox(height: AGSpacing.md),
                    SelectableText(
                      group.inviteCode,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AGSpacing.lg),
              AGCard(
                child: Row(
                  children: [
                    Expanded(
                      child: SelectableText(
                        link.replaceFirst('https://', ''),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                    TextButton(
                      onPressed: () async {
                        await Clipboard.setData(ClipboardData(text: link));
                        if (context.mounted) {
                          agToast(context, context.l10n.t('account.copied'));
                        }
                      },
                      child: Text(context.l10n.t('account.copy')),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AGSpacing.xl),
              AGButton(
                label: context.l10n.t('groups.whatsapp'),
                icon: Icons.share_rounded,
                onPressed: () => _share(context, group, whatsapp: true),
              ),
              const SizedBox(height: AGSpacing.md),
              AGButton(
                label: context.l10n.t('groups.moreOptions'),
                secondary: true,
                onPressed: () => _share(context, group),
              ),
              const SizedBox(height: AGSpacing.xl),
              Center(
                child: AGAvatarStack(
                  names: group.members.map((member) => member.name).toList(),
                ),
              ),
              const SizedBox(height: AGSpacing.md),
              Text(
                context.l10n.t('groups.joinedCount', {
                  'count': '${(group.members.length - 1).clamp(0, 9999)}',
                }),
                textAlign: TextAlign.center,
              ),
              if (_isOrganizer(group, userId))
                TextButton(
                  onPressed: () async {
                    if (!await agConfirm(
                      context,
                      title: context.l10n.t('groups.regenerate'),
                      message: context.l10n.t('groups.regenerateConfirm'),
                    )) {
                      return;
                    }
                    if (!context.mounted) return;
                    await _groupMutation(
                      context,
                      ref,
                      () => ref
                          .read(repositoryProvider)
                          .regenerateInvite(groupId),
                      success: 'groups.linkRegenerated',
                    );
                  },
                  child: Text(context.l10n.t('groups.regenerate')),
                ),
            ],
          );
        },
      ),
    ],
  );
}

class JoinGroupScreen extends ConsumerStatefulWidget {
  const JoinGroupScreen({super.key, required this.code});
  final String code;
  @override
  ConsumerState<JoinGroupScreen> createState() => _JoinGroupScreenState();
}

class _JoinGroupScreenState extends ConsumerState<JoinGroupScreen> {
  late Future<Group> _preview;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _preview = ref.read(repositoryProvider).previewGroup(widget.code);
  }

  Future<void> _join() async {
    setState(() => _busy = true);
    try {
      final group = await ref.read(repositoryProvider).joinGroup(widget.code);
      await ref.read(workspaceProvider.notifier).refresh();
      if (!mounted) return;
      agToast(context, context.l10n.t('groups.joined'));
      context.go('/groups/${group.id}');
    } catch (_) {
      if (mounted) agToast(context, context.l10n.t('groups.invalidInvite'));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => AGPage(
    title: context.l10n.t('groups.invited'),
    children: [
      FutureBuilder<Group>(
        future: _preview,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const AGSkeleton();
          }
          if (!snapshot.hasData) {
            return AGEmpty(
              title: context.l10n.t('groups.invalidInvite'),
              icon: Icons.link_off_rounded,
              action: context.l10n.t('groups.manualCode'),
              onAction: () => context.go('/groups/scan'),
            );
          }
          final group = snapshot.data!;
          final workspace = ref.watch(workspaceProvider).valueOrNull;
          final joined = group.members.any(
            (member) => member.id == workspace?.user.id,
          );
          final events =
              workspace?.events
                  .where(
                    (event) =>
                        event.groupId == group.id &&
                        event.status != EventStatus.completed,
                  )
                  .toList() ??
              <PlanEvent>[];
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AGCard(
                color: context.colors.accentSoft,
                child: Column(
                  children: [
                    const SizedBox(height: AGSpacing.xl),
                    Text(
                      group.emoji,
                      style: Theme.of(context).textTheme.displayLarge,
                    ),
                    const SizedBox(height: AGSpacing.lg),
                    Text(
                      group.name,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: AGSpacing.md),
                    Text(
                      context.l10n.t('groups.membersCount', {
                        'count': '${group.members.length}',
                      }),
                    ),
                    const SizedBox(height: AGSpacing.lg),
                    AGAvatarStack(
                      names: group.members
                          .map((member) => member.name)
                          .toList(),
                    ),
                    const SizedBox(height: AGSpacing.xl),
                  ],
                ),
              ),
              if (group.description.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: AGSpacing.xl),
                  child: Text(group.description, textAlign: TextAlign.center),
                ),
              if (events.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: AGSpacing.lg),
                  child: AGBadge(
                    label: context.l10n.t('groups.activeEvent', {
                      'title': events.first.title,
                    }),
                  ),
                ),
              const SizedBox(height: AGSpacing.xxl),
              if (joined)
                Text(
                  context.l10n.t('groups.alreadyMember'),
                  textAlign: TextAlign.center,
                ),
              const SizedBox(height: AGSpacing.md),
              AGButton(
                label: context.l10n.t(
                  joined ? 'account.continue' : 'groups.join',
                ),
                loading: _busy,
                onPressed: joined
                    ? () => context.go('/groups/${group.id}')
                    : _join,
              ),
              TextButton(
                onPressed: () => context.go('/groups'),
                child: Text(context.l10n.t('account.notNow')),
              ),
            ],
          );
        },
      ),
    ],
  );
}

class ScannerScreen extends StatefulWidget {
  const ScannerScreen({super.key});
  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen> {
  final _code = TextEditingController();
  final _camera = MobileScannerController();
  bool _navigating = false;
  String? _error;

  bool get _cameraSupported =>
      kIsWeb ||
      defaultTargetPlatform == TargetPlatform.android ||
      defaultTargetPlatform == TargetPlatform.iOS ||
      defaultTargetPlatform == TargetPlatform.macOS;

  @override
  void dispose() {
    _code.dispose();
    _camera.dispose();
    super.dispose();
  }

  Future<void> _openCode(String input) async {
    if (_navigating) return;
    final trimmed = input.trim();
    final uri = Uri.tryParse(trimmed);
    final code = uri != null && uri.hasScheme
        ? (uri.pathSegments.isEmpty ? '' : uri.pathSegments.last)
        : trimmed;
    if (!RegExp(r'^[A-Za-z0-9_-]{4,64}$').hasMatch(code)) {
      setState(() => _error = 'groups.invalidCode');
      return;
    }
    setState(() {
      _navigating = true;
      _error = null;
    });
    if (_cameraSupported) await _camera.stop();
    if (!mounted) return;
    await context.push('/groups/join/${Uri.encodeComponent(code)}');
    if (!mounted) return;
    setState(() => _navigating = false);
    if (_cameraSupported) await _camera.start();
  }

  @override
  Widget build(BuildContext context) => AGPage(
    title: context.l10n.t('groups.cameraTitle'),
    children: [
      ClipRRect(
        borderRadius: BorderRadius.circular(AGRadii.large),
        child: SizedBox(
          height: 330,
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (_cameraSupported)
                MobileScanner(
                  controller: _camera,
                  onDetect: (capture) {
                    for (final barcode in capture.barcodes) {
                      if (barcode.rawValue != null) {
                        _openCode(barcode.rawValue!);
                        break;
                      }
                    }
                  },
                  errorBuilder: (context, error) => Container(
                    color: context.colors.accentSoft,
                    padding: const EdgeInsets.all(AGSpacing.xl),
                    alignment: Alignment.center,
                    child: Text(
                      context.l10n.t('groups.cameraUnavailable'),
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              else
                Container(
                  color: context.colors.accentSoft,
                  alignment: Alignment.center,
                  padding: const EdgeInsets.all(AGSpacing.xxl),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.qr_code_scanner_rounded,
                        size: 80,
                        color: context.colors.accent,
                      ),
                      const SizedBox(height: AGSpacing.xl),
                      Text(
                        context.l10n.t('groups.cameraUnavailable'),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              if (_cameraSupported)
                IgnorePointer(
                  child: Container(
                    width: 230,
                    height: 230,
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: context.colors.primary,
                        width: 4,
                      ),
                      borderRadius: BorderRadius.circular(AGRadii.large),
                    ),
                  ),
                ),
              if (_cameraSupported)
                Positioned(
                  right: AGSpacing.md,
                  bottom: AGSpacing.md,
                  child: IconButton.filled(
                    tooltip: context.l10n.t('groups.torch'),
                    onPressed: () => _camera.toggleTorch(),
                    icon: const Icon(Icons.flashlight_on_rounded),
                  ),
                ),
            ],
          ),
        ),
      ),
      const SizedBox(height: AGSpacing.lg),
      Text(context.l10n.t('groups.cameraHelp'), textAlign: TextAlign.center),
      const SizedBox(height: AGSpacing.xl),
      AGSection(title: context.l10n.t('groups.manualCode')),
      const SizedBox(height: AGSpacing.md),
      AGField(
        label: context.l10n.t('groups.codeLabel'),
        hint: context.l10n.t('groups.codeHint'),
        controller: _code,
      ),
      if (_error != null)
        Padding(
          padding: const EdgeInsets.only(top: AGSpacing.md),
          child: Text(
            context.l10n.t(_error!),
            style: TextStyle(color: context.colors.danger),
          ),
        ),
      const SizedBox(height: AGSpacing.lg),
      AGButton(
        label: context.l10n.t('groups.checkInvite'),
        onPressed: _navigating ? null : () => _openCode(_code.text),
      ),
    ],
  );
}

class GroupDetailScreen extends ConsumerWidget {
  const GroupDetailScreen({super.key, required this.groupId});
  final String groupId;

  Future<void> _leave(
    BuildContext context,
    WidgetRef ref,
    Group group,
    String userId,
  ) async {
    if (_isOrganizer(group, userId) &&
        group.members.length > 1 &&
        group.members.where((member) => member.role == 'organizer').length <
            2) {
      agToast(context, context.l10n.t('groups.transferFirst'));
      return;
    }
    if (!await agConfirm(
      context,
      title: context.l10n.t('groups.leaveConfirm', {'name': group.name}),
    )) {
      return;
    }
    try {
      await ref.read(repositoryProvider).leaveGroup(groupId);
      await ref.read(workspaceProvider.notifier).refresh();
      if (context.mounted) context.go('/groups');
    } catch (_) {
      if (context.mounted) agToast(context, context.l10n.t('account.error'));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => AGPage(
    title: context.l10n.t('groups.title'),
    children: [
      AGAsync<Group>(
        value: ref.watch(groupProvider(groupId)),
        onRetry: () => ref.invalidate(workspaceProvider),
        builder: (group) {
          final workspace = ref.watch(workspaceProvider).valueOrNull;
          final events =
              workspace?.events
                  .where((event) => event.groupId == groupId)
                  .toList() ??
              <PlanEvent>[];
          final active = events
              .where((event) => event.status != EventStatus.completed)
              .toList();
          final past = events
              .where((event) => event.status == EventStatus.completed)
              .toList();
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AGCard(
                color: context.colors.accentSoft,
                child: Column(
                  children: [
                    Align(
                      alignment: Alignment.centerRight,
                      child: PopupMenuButton<String>(
                        onSelected: (value) {
                          if (value == 'leave') {
                            _leave(
                              context,
                              ref,
                              group,
                              workspace?.user.id ?? '',
                            );
                          } else {
                            context.push('/groups/$groupId/$value');
                          }
                        },
                        itemBuilder: (context) => [
                          PopupMenuItem(
                            value: 'invite',
                            child: Text(context.l10n.t('groups.invite')),
                          ),
                          PopupMenuItem(
                            value: 'members',
                            child: Text(context.l10n.t('groups.members')),
                          ),
                          PopupMenuItem(
                            value: 'leave',
                            child: Text(
                              context.l10n.t('groups.leave'),
                              style: TextStyle(color: context.colors.danger),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      group.emoji,
                      style: Theme.of(context).textTheme.displayMedium,
                    ),
                    const SizedBox(height: AGSpacing.md),
                    Text(
                      group.name,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    if (group.description.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: AGSpacing.md),
                        child: Text(
                          group.description,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    const SizedBox(height: AGSpacing.lg),
                    AGAvatarStack(
                      names: group.members
                          .map((member) => member.name)
                          .toList(),
                    ),
                    const SizedBox(height: AGSpacing.md),
                    Text(
                      context.l10n.t('groups.membersCount', {
                        'count': '${group.members.length}',
                      }),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AGSpacing.xl),
              if (active.isEmpty)
                AGEmpty(
                  title: context.l10n.t('groups.noEvents'),
                  icon: Icons.event_available_rounded,
                  action: context.l10n.t('groups.newEvent'),
                  onAction: () =>
                      context.push('/events/create?groupId=$groupId'),
                )
              else
                ...active.map(
                  (event) => Padding(
                    padding: const EdgeInsets.only(bottom: AGSpacing.lg),
                    child: _ActiveEvent(event: event),
                  ),
                ),
              const SizedBox(height: AGSpacing.md),
              AGButton(
                label: context.l10n.t('groups.newEvent'),
                icon: Icons.add_rounded,
                onPressed: () =>
                    context.push('/events/create?groupId=$groupId'),
              ),
              const SizedBox(height: AGSpacing.md),
              AGButton(
                label: context.l10n.t('groups.importChat'),
                secondary: true,
                icon: Icons.file_upload_outlined,
                onPressed: () => context.push(
                  active.isNotEmpty
                      ? '/events/${active.first.id}/import'
                      : '/events/create?groupId=$groupId',
                ),
              ),
              const SizedBox(height: AGSpacing.xxl),
              AGSection(title: context.l10n.t('groups.pastEvents')),
              const SizedBox(height: AGSpacing.lg),
              if (past.isEmpty)
                AGCard(
                  child: Text(
                    context.l10n.t('groups.noPastEvents'),
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                )
              else
                ...past.map(
                  (event) => Padding(
                    padding: const EdgeInsets.only(bottom: AGSpacing.lg),
                    child: AGEventCard(
                      event: event,
                      groupName: group.name,
                      onTap: () => context.push('/events/${event.id}'),
                    ),
                  ),
                ),
              const SizedBox(height: AGSpacing.xl),
              AGSection(
                title: context.l10n.t('groups.members'),
                action: context.l10n.t('groups.seeAll'),
                onAction: () => context.push('/groups/$groupId/members'),
              ),
              const SizedBox(height: AGSpacing.lg),
              AGCard(
                child: Column(
                  children: group.members
                      .take(4)
                      .map(
                        (member) => ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: AGAvatar(name: member.name),
                          title: Text(member.name),
                          subtitle: Text(
                            context.l10n.t(
                              member.role == 'organizer'
                                  ? 'groups.organizer'
                                  : 'groups.member',
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),
            ],
          );
        },
      ),
    ],
  );
}

class _ActiveEvent extends StatelessWidget {
  const _ActiveEvent({required this.event});
  final PlanEvent event;

  @override
  Widget build(BuildContext context) {
    final decisions = [
      event.recommendation != null || event.plan != null,
      true,
      event.plan != null || event.recommendation != null,
      event.costPerPerson > 0,
      event.rsvps.values.any((value) => value == 'in'),
    ];
    final labels = [
      'groups.what',
      'groups.when',
      'groups.where',
      'groups.howMuch',
      'groups.who',
    ];
    return AGCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                event.emoji,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(width: AGSpacing.md),
              Expanded(
                child: Text(
                  event.title,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
            ],
          ),
          const SizedBox(height: AGSpacing.lg),
          Wrap(
            spacing: AGSpacing.sm,
            runSpacing: AGSpacing.md,
            children: List.generate(
              5,
              (index) => Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircleAvatar(
                    radius: 16,
                    backgroundColor: decisions[index]
                        ? context.colors.success.withValues(alpha: .15)
                        : context.colors.surfaceWarm,
                    child: Icon(
                      decisions[index]
                          ? Icons.check_rounded
                          : Icons.circle_outlined,
                      color: decisions[index]
                          ? context.colors.success
                          : context.colors.textSecondary,
                      size: 18,
                    ),
                  ),
                  const SizedBox(height: AGSpacing.xs),
                  SizedBox(
                    width: 54,
                    child: Text(
                      context.l10n.t(labels[index]),
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AGSpacing.lg),
          Text(
            context.l10n.t('groups.decided', {
              'count': '${decisions.where((value) => value).length}',
            }),
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: AGSpacing.lg),
          AGButton(
            label: context.l10n.t('groups.openEvent'),
            onPressed: () => context.push('/events/${event.id}'),
          ),
        ],
      ),
    );
  }
}

class MembersScreen extends ConsumerWidget {
  const MembersScreen({super.key, required this.groupId});
  final String groupId;

  Future<void> _manage(
    BuildContext context,
    WidgetRef ref,
    Member member,
    String action,
  ) async {
    if (!await agConfirm(
      context,
      title: context.l10n.t(
        action == 'remove'
            ? 'groups.removeConfirm'
            : 'groups.makeOrganizerConfirm',
        {'name': member.name},
      ),
    )) {
      return;
    }
    if (!context.mounted) return;
    await _groupMutation(
      context,
      ref,
      () => action == 'remove'
          ? ref.read(repositoryProvider).removeMember(groupId, member.id)
          : ref.read(repositoryProvider).makeOrganizer(groupId, member.id),
      success: 'groups.memberUpdated',
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => AGPage(
    title: context.l10n.t('groups.members'),
    actions: [
      TextButton(
        onPressed: () => context.push('/groups/$groupId/invite'),
        child: Text(context.l10n.t('groups.invite')),
      ),
    ],
    children: [
      AGAsync<Group>(
        value: ref.watch(groupProvider(groupId)),
        onRetry: () => ref.invalidate(workspaceProvider),
        builder: (group) {
          final userId =
              ref.watch(workspaceProvider).valueOrNull?.user.id ?? '';
          final organizer = _isOrganizer(group, userId);
          return Column(
            children: group.members
                .map(
                  (member) => Padding(
                    padding: const EdgeInsets.only(bottom: AGSpacing.md),
                    child: AGCard(
                      child: Row(
                        children: [
                          AGAvatar(name: member.name, size: 48),
                          const SizedBox(width: AGSpacing.lg),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  member.name,
                                  style: Theme.of(
                                    context,
                                  ).textTheme.titleMedium,
                                ),
                                const SizedBox(height: AGSpacing.sm),
                                AGBadge(
                                  label: context.l10n.t(
                                    member.role == 'organizer'
                                        ? 'groups.organizer'
                                        : 'groups.member',
                                  ),
                                  color: member.role == 'organizer'
                                      ? context.colors.accentSoft
                                      : context.colors.surfaceWarm,
                                ),
                              ],
                            ),
                          ),
                          if (organizer && member.id != userId)
                            PopupMenuButton<String>(
                              onSelected: (value) =>
                                  _manage(context, ref, member, value),
                              itemBuilder: (context) => [
                                if (member.role != 'organizer')
                                  PopupMenuItem(
                                    value: 'organizer',
                                    child: Text(
                                      context.l10n.t('groups.makeOrganizer'),
                                    ),
                                  ),
                                PopupMenuItem(
                                  value: 'remove',
                                  child: Text(
                                    context.l10n.t('groups.remove'),
                                    style: TextStyle(
                                      color: context.colors.danger,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),
                  ),
                )
                .toList(),
          );
        },
      ),
    ],
  );
}
