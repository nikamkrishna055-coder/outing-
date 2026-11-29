import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:app/shared/providers/app_providers.dart';
import 'package:app/shared/widgets/ui.dart';

class EmailAuthScreen extends ConsumerStatefulWidget {
  const EmailAuthScreen({super.key});

  @override
  ConsumerState<EmailAuthScreen> createState() => _EmailAuthScreenState();
}

class _EmailAuthScreenState extends ConsumerState<EmailAuthScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _creatingAccount = false;
  bool _obscurePassword = true;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final session = ref.read(sessionProvider.notifier);
      if (_creatingAccount) {
        await session.createAccount(_email.text.trim(), _password.text);
      } else {
        await session.signIn(_email.text.trim(), _password.text);
      }
      if (!mounted) return;
      context.go(
        ref.read(sessionProvider).profileComplete
            ? ref.read(sessionProvider).takeDestination()
            : '/auth/profile-setup',
      );
    } on FirebaseAuthException catch (error) {
      if (mounted) setState(() => _error = _messageFor(error));
    } catch (_) {
      if (mounted) setState(() => _error = context.l10n.t('account.error'));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _messageFor(FirebaseAuthException error) => switch (error.code) {
    'invalid-email' => context.l10n.t('account.invalidEmail'),
    'invalid-credential' ||
    'user-not-found' ||
    'wrong-password' => context.l10n.t('account.invalidCredentials'),
    'email-already-in-use' => context.l10n.t('account.emailInUse'),
    'weak-password' => context.l10n.t('account.weakPassword'),
    'operation-not-allowed' => context.l10n.t('account.emailAuthDisabled'),
    'network-request-failed' => context.l10n.t('account.networkError'),
    _ => context.l10n.t('account.error'),
  };

  @override
  Widget build(BuildContext context) => AGPage(
    title: context.l10n.t(
      _creatingAccount ? 'account.createAccount' : 'account.login',
    ),
    subtitle: context.l10n.t(
      _creatingAccount ? 'account.createAccountBody' : 'account.loginBody',
    ),
    back: false,
    children: [
      const SizedBox(height: AGSpacing.xl),
      Form(
        key: _form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AGField(
              label: context.l10n.t('account.email'),
              hint: 'you@example.com',
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              validator: (value) =>
                  value == null ||
                      !RegExp(
                        r'^[^\s@]+@[^\s@]+\.[^\s@]+$',
                      ).hasMatch(value.trim())
                  ? context.l10n.t('account.invalidEmail')
                  : null,
            ),
            const SizedBox(height: AGSpacing.lg),
            AGField(
              label: context.l10n.t('account.password'),
              hint: context.l10n.t('account.passwordHint'),
              controller: _password,
              obscureText: _obscurePassword,
              validator: (value) => value == null || value.length < 6
                  ? context.l10n.t('account.weakPassword')
                  : null,
              suffix: IconButton(
                tooltip: _obscurePassword
                    ? context.l10n.t('account.showPassword')
                    : context.l10n.t('account.hidePassword'),
                onPressed: () =>
                    setState(() => _obscurePassword = !_obscurePassword),
                icon: Icon(
                  _obscurePassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
              ),
            ),
          ],
        ),
      ),
      if (_error != null) ...[
        const SizedBox(height: AGSpacing.md),
        Text(_error!, style: TextStyle(color: context.colors.danger)),
      ],
      const SizedBox(height: AGSpacing.xl),
      AGButton(
        label: context.l10n.t(
          _creatingAccount ? 'account.createAccount' : 'account.login',
        ),
        loading: _busy,
        onPressed: _submit,
      ),
      const SizedBox(height: AGSpacing.sm),
      TextButton(
        onPressed: _busy
            ? null
            : () => setState(() {
                _creatingAccount = !_creatingAccount;
                _error = null;
              }),
        child: Text(
          context.l10n.t(
            _creatingAccount ? 'account.haveAccount' : 'account.needAccount',
          ),
        ),
      ),
    ],
  );
}

class ProfileSetupScreen extends ConsumerStatefulWidget {
  const ProfileSetupScreen({super.key});
  @override
  ConsumerState<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends ConsumerState<ProfileSetupScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _upi = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _upi.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      await ref
          .read(sessionProvider.notifier)
          .saveProfile(_name.text.trim(), _upi.text.trim());
      if (mounted) context.go(ref.read(sessionProvider).takeDestination());
    } catch (_) {
      if (mounted) agToast(context, context.l10n.t('account.error'));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => AGPage(
    title: context.l10n.t('account.setupTitle'),
    back: false,
    children: [
      const SizedBox(height: AGSpacing.xl),
      Center(
        child: AGAvatar(name: _name.text.isEmpty ? '?' : _name.text, size: 100),
      ),
      const SizedBox(height: AGSpacing.xxl),
      Form(
        key: _form,
        child: Column(
          children: [
            AGField(
              label: context.l10n.t('account.name'),
              hint: context.l10n.t('account.nameHint'),
              controller: _name,
              validator: (value) => (value ?? '').trim().isEmpty
                  ? context.l10n.t('account.nameRequired')
                  : null,
            ),
            const SizedBox(height: AGSpacing.lg),
            AGField(
              label: context.l10n.t('account.upiOptional'),
              hint: context.l10n.t('account.upiHint'),
              controller: _upi,
              keyboardType: TextInputType.emailAddress,
              validator: (value) =>
                  value != null &&
                      value.isNotEmpty &&
                      !RegExp(r'^[\w.\-]+@[\w.\-]+$').hasMatch(value.trim())
                  ? context.l10n.t('account.invalidUpi')
                  : null,
            ),
          ],
        ),
      ),
      const SizedBox(height: AGSpacing.md),
      Text(
        context.l10n.t('account.upiHelp'),
        style: Theme.of(context).textTheme.bodySmall,
      ),
      const SizedBox(height: AGSpacing.xxl),
      AGButton(
        label: context.l10n.t('account.continue'),
        loading: _busy,
        onPressed: _save,
      ),
    ],
  );
}
