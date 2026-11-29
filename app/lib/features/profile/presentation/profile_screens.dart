import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../shared/domain/models.dart';
import '../../../shared/providers/app_providers.dart';
import '../../../shared/widgets/ui.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  Future<void> signOut(BuildContext context, WidgetRef ref) async {
    if (!await agConfirm(
      context,
      title: context.l10n.t('profile.logoutConfirm'),
    )) {
      return;
    }
    await ref.read(authRepositoryProvider).signOut();
    if (context.mounted) context.go('/auth/email');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => AGPage(
    title: context.l10n.t('profile.title'),
    back: false,
    children: [
      AGAsync<Workspace>(
        value: ref.watch(workspaceProvider),
        onRetry: () => ref.read(workspaceProvider.notifier).refresh(),
        builder: (workspace) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(AGSpacing.xxl),
              color: context.colors.accentSoft,
              child: Column(
                children: [
                  AGAvatar(name: workspace.user.name, size: 88),
                  const SizedBox(height: AGSpacing.lg),
                  Text(
                    workspace.user.name,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  Text(
                    workspace.user.phone.length > 7
                        ? '${workspace.user.phone.substring(0, 5)}•••••${workspace.user.phone.substring(workspace.user.phone.length - 2)}'
                        : workspace.user.phone,
                  ),
                  Text(
                    workspace.user.upiId.isEmpty
                        ? context.l10n.t('profile.noUpi')
                        : workspace.user.upiId,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AGSpacing.xl),
            Row(
              children: [
                Expanded(
                  child: AGCard(
                    child: Column(
                      children: [
                        Text(
                          '${workspace.events.length}',
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        Text(
                          context.l10n.t('profile.eventsPlanned'),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: AGSpacing.md),
                Expanded(
                  child: AGCard(
                    child: Column(
                      children: [
                        Text(
                          '${workspace.events.where((event) => event.status == EventStatus.completed).length}',
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        Text(
                          context.l10n.t('profile.plansAttended'),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AGSpacing.lg),
            ListTile(
              leading: const Icon(Icons.edit_outlined),
              title: Text(context.l10n.t('profile.edit')),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.push('/account/edit'),
            ),
            ListTile(
              leading: const Icon(Icons.settings_outlined),
              title: Text(context.l10n.t('profile.settings')),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.push('/settings'),
            ),
            ListTile(
              leading: const Icon(Icons.help_outline_rounded),
              title: Text(context.l10n.t('profile.help')),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => agSheet(
                context,
                title: context.l10n.t('profile.help'),
                child: Text(context.l10n.t('profile.helpBody')),
              ),
            ),
            ListTile(
              leading: Icon(Icons.logout_rounded, color: context.colors.danger),
              title: Text(
                context.l10n.t('profile.logout'),
                style: TextStyle(color: context.colors.danger),
              ),
              onTap: () => signOut(context, ref),
            ),
          ],
        ),
      ),
    ],
  );
}

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});
  @override
  ConsumerState<EditProfileScreen> createState() => _EditState();
}

class _EditState extends ConsumerState<EditProfileScreen> {
  final form = GlobalKey<FormState>();
  final name = TextEditingController();
  final upi = TextEditingController();
  bool seeded = false, busy = false;
  @override
  void dispose() {
    name.dispose();
    upi.dispose();
    super.dispose();
  }

  Future<void> save() async {
    if (!form.currentState!.validate()) return;
    setState(() => busy = true);
    try {
      await ref
          .read(workspaceProvider.notifier)
          .mutate((repo) => repo.saveProfile(name.text, upi.text));
      if (mounted) {
        agToast(context, context.l10n.t('account.saved'));
        context.pop();
      }
    } catch (error) {
      if (mounted) agToast(context, error.toString());
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => AGPage(
    title: context.l10n.t('profile.edit'),
    children: [
      AGAsync<Workspace>(
        value: ref.watch(workspaceProvider),
        onRetry: () => ref.read(workspaceProvider.notifier).refresh(),
        builder: (workspace) {
          if (!seeded) {
            name.text = workspace.user.name;
            upi.text = workspace.user.upiId;
            seeded = true;
          }
          return Form(
            key: form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(child: AGAvatar(name: workspace.user.name, size: 88)),
                const SizedBox(height: AGSpacing.xl),
                AGField(
                  label: context.l10n.t('account.name'),
                  controller: name,
                  validator: (value) => (value ?? '').trim().isEmpty
                      ? context.l10n.t('account.nameRequired')
                      : null,
                ),
                const SizedBox(height: AGSpacing.lg),
                AGField(
                  label: context.l10n.t('account.upi'),
                  controller: upi,
                  validator: (value) =>
                      value != null &&
                          value.trim().isNotEmpty &&
                          !RegExp(r'^[\w.\-]+@[\w.\-]+$').hasMatch(value.trim())
                      ? context.l10n.t('account.invalidUpi')
                      : null,
                ),
                const SizedBox(height: AGSpacing.xl),
                AGButton(
                  label: context.l10n.t('account.save'),
                  loading: busy,
                  onPressed: save,
                ),
              ],
            ),
          );
        },
      ),
    ],
  );
}

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});
  @override
  ConsumerState<SettingsScreen> createState() => _SettingsState();
}

class _SettingsState extends ConsumerState<SettingsScreen> {
  final notificationKeys = [
    'settings.voting',
    'settings.rsvp',
    'settings.payment',
    'settings.changes',
  ];
  final toggles = <String, bool>{};
  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    final preferences = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() {
        for (final key in notificationKeys) {
          toggles[key] = preferences.getBool(key) ?? true;
        }
      });
    }
  }

  Future<void> toggle(String key, bool value) async {
    setState(() => toggles[key] = value);
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(key, value);
  }

  Future<void> delete() async {
    if (!await agConfirm(
      context,
      title: context.l10n.t('settings.deleteConfirm'),
      message: context.l10n.t('settings.deleteBody'),
    )) {
      return;
    }
    try {
      await ref.read(repositoryProvider).deleteAccount();
      await ref.read(authRepositoryProvider).signOut();
      if (mounted) context.go('/onboarding');
    } catch (error) {
      if (mounted) agToast(context, error.toString());
    }
  }

  @override
  Widget build(BuildContext context) => AGPage(
    title: context.l10n.t('profile.settings'),
    children: [
      AGSection(title: context.l10n.t('settings.appearance')),
      SegmentedButton<ThemeMode>(
        segments: [
          ButtonSegment(
            value: ThemeMode.light,
            label: Text(context.l10n.t('settings.light')),
          ),
          ButtonSegment(
            value: ThemeMode.dark,
            label: Text(context.l10n.t('settings.dark')),
          ),
          ButtonSegment(
            value: ThemeMode.system,
            label: Text(context.l10n.t('settings.system')),
          ),
        ],
        selected: {ref.watch(themeModeProvider)},
        onSelectionChanged: (value) =>
            ref.read(themeModeProvider.notifier).setMode(value.first),
      ),
      AGSection(title: context.l10n.t('settings.language')),
      ListTile(
        title: Text(context.l10n.t('settings.english')),
        subtitle: Text(context.l10n.t('settings.languageNote')),
      ),
      AGSection(title: context.l10n.t('settings.notifications')),
      for (final key in notificationKeys)
        SwitchListTile(
          title: Text(context.l10n.t(key)),
          value: toggles[key] ?? true,
          onChanged: (value) => toggle(key, value),
        ),
      AGSection(title: context.l10n.t('settings.privacy')),
      ListTile(
        title: Text(context.l10n.t('settings.budgets')),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: () => agSheet(
          context,
          title: context.l10n.t('settings.budgets'),
          child: Text(context.l10n.t('settings.budgetsBody')),
        ),
      ),
      ListTile(
        title: Text(context.l10n.t('settings.export')),
        trailing: const Icon(Icons.ios_share_rounded),
        onTap: () async {
          try {
            final data = await ref.read(repositoryProvider).exportMyData();
            await SharePlus.instance.share(ShareParams(text: data));
          } catch (error) {
            if (context.mounted) agToast(context, error.toString());
          }
        },
      ),
      ListTile(
        title: Text(
          context.l10n.t('settings.delete'),
          style: TextStyle(color: context.colors.danger),
        ),
        onTap: delete,
      ),
      AGSection(title: context.l10n.t('settings.about')),
      ListTile(
        title: Text(context.l10n.t('settings.version')),
        trailing: const Text('1.0.0'),
      ),
      ListTile(
        title: Text(context.l10n.t('settings.licenses')),
        onTap: () => showLicensePage(
          context: context,
          applicationName: context.l10n.t('appName'),
        ),
      ),
    ],
  );
}
