import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:app/shared/providers/app_providers.dart';
import 'package:app/shared/widgets/ui.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: Padding(
        padding: const EdgeInsets.all(AGSpacing.xxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(AGSpacing.xl),
              decoration: BoxDecoration(
                color: context.colors.primary,
                borderRadius: BorderRadius.circular(AGRadii.large),
              ),
              child: Icon(
                Icons.handshake_rounded,
                size: 56,
                color: context.colors.surface,
              ),
            ),
            const SizedBox(height: AGSpacing.xl),
            Text(
              context.l10n.t('account.brand'),
              style: Theme.of(context).textTheme.displaySmall,
            ),
            const SizedBox(height: AGSpacing.md),
            Text(
              context.l10n.t('account.tagline'),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: AGSpacing.xxl),
            SizedBox(
              width: 120,
              child: LinearProgressIndicator(
                color: context.colors.primary,
                backgroundColor: context.colors.primarySoft,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});
  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  bool _loading = false;

  Future<void> _start() async {
    setState(() => _loading = true);
    try {
      final session = ref.read(sessionProvider.notifier);
      await session.completeOnboarding();
      if (mounted) context.go('/auth/email');
    } catch (_) {
      if (mounted) agToast(context, context.l10n.t('account.error'));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 540),
            child: ListView(
              padding: const EdgeInsets.all(AGSpacing.page),
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.auto_awesome_outlined,
                      color: context.colors.accent,
                      size: 28,
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: _loading ? null : _start,
                      child: Text(context.l10n.t('account.skip')),
                    ),
                  ],
                ),
                const SizedBox(height: AGSpacing.xl),
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(text: context.l10n.t('account.welcomeTitle')),
                      TextSpan(
                        text: context.l10n.t('account.faster'),
                        style: TextStyle(color: context.colors.primary),
                      ),
                      TextSpan(text: context.l10n.t('account.goNow')),
                    ],
                  ),
                  style: text.displaySmall,
                ),
                const SizedBox(height: AGSpacing.lg),
                Text(
                  context.l10n.t('account.welcomeBody'),
                  style: text.bodyLarge?.copyWith(
                    color: context.colors.textSecondary,
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: AGSpacing.xl),
                const _FriendsIllustration(),
                const SizedBox(height: AGSpacing.xl),
                AGCard(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _Feature(
                        icon: Icons.lightbulb_outline_rounded,
                        title: 'account.propose',
                        caption: 'account.shareIdeas',
                      ),
                      _Feature(
                        icon: Icons.auto_awesome_rounded,
                        title: 'account.agree',
                        caption: 'account.withAI',
                        orange: true,
                      ),
                      _Feature(
                        icon: Icons.near_me_rounded,
                        title: 'account.go',
                        caption: 'account.lockSplit',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AGSpacing.xl),
                AGButton(
                  label: context.l10n.t('account.getStarted'),
                  icon: Icons.arrow_forward_rounded,
                  loading: _loading,
                  onPressed: _start,
                ),
                const SizedBox(height: AGSpacing.sm),
                Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      context.l10n.t('account.haveAccount'),
                      style: text.bodySmall,
                    ),
                    TextButton(
                      onPressed: _loading ? null : _start,
                      child: Text(context.l10n.t('account.login')),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Feature extends StatelessWidget {
  const _Feature({
    required this.icon,
    required this.title,
    required this.caption,
    this.orange = false,
  });
  final IconData icon;
  final String title;
  final String caption;
  final bool orange;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(
      children: [
        CircleAvatar(
          backgroundColor: orange
              ? context.colors.primarySoft
              : context.colors.accentSoft,
          child: Icon(
            icon,
            color: orange ? context.colors.primaryDark : context.colors.accent,
          ),
        ),
        const SizedBox(height: AGSpacing.sm),
        Text(
          context.l10n.t(title),
          style: Theme.of(context).textTheme.titleSmall,
        ),
        const SizedBox(height: AGSpacing.xs),
        Text(
          context.l10n.t(caption),
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    ),
  );
}

class _FriendsIllustration extends StatelessWidget {
  const _FriendsIllustration();

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox(
      height: 250,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            left: AGSpacing.lg,
            right: AGSpacing.lg,
            top: AGSpacing.sm,
            bottom: 0,
            child: Container(
              decoration: BoxDecoration(
                color: context.colors.accentSoft,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(120),
                  topRight: Radius.circular(95),
                  bottomLeft: Radius.circular(72),
                  bottomRight: Radius.circular(100),
                ),
              ),
            ),
          ),
          Positioned(
            left: 32,
            top: 40,
            child: Transform.rotate(
              angle: -.2,
              child: Icon(
                Icons.location_on_outlined,
                size: 42,
                color: context.colors.accent.withValues(alpha: .3),
              ),
            ),
          ),
          Positioned(
            right: 24,
            top: 12,
            child: CircleAvatar(
              radius: 28,
              backgroundColor: context.colors.primary,
              child: Icon(
                Icons.favorite_rounded,
                color: context.colors.surface,
                size: 26,
              ),
            ),
          ),
          Positioned(
            right: 44,
            bottom: 22,
            child: Icon(
              Icons.auto_awesome_rounded,
              color: context.colors.accent,
              size: 30,
            ),
          ),
          Positioned(
            bottom: 28,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                _Person(
                  height: 116,
                  skin: context.colors.primarySoft,
                  shirt: context.colors.accent,
                  tilt: -.08,
                ),
                _Person(
                  height: 154,
                  skin: context.colors.surfaceWarm,
                  shirt: context.colors.primary,
                  tilt: 0,
                ),
                _Person(
                  height: 128,
                  skin: context.colors.primarySoft,
                  shirt: context.colors.accent.withValues(alpha: .7),
                  tilt: .08,
                ),
              ],
            ),
          ),
          Positioned(
            left: 20,
            bottom: 30,
            child: CircleAvatar(
              radius: 22,
              backgroundColor: context.colors.surface,
              child: Icon(Icons.check_rounded, color: context.colors.success),
            ),
          ),
        ],
      ),
    ),
  );
}

class _Person extends StatelessWidget {
  const _Person({
    required this.height,
    required this.skin,
    required this.shirt,
    required this.tilt,
  });
  final double height;
  final Color skin;
  final Color shirt;
  final double tilt;

  @override
  Widget build(BuildContext context) => Transform.rotate(
    angle: tilt,
    child: SizedBox(
      width: 82,
      height: height,
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          Positioned(
            bottom: 0,
            child: Container(
              width: 82,
              height: height - 38,
              decoration: BoxDecoration(
                color: shirt,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(42),
                  bottom: Radius.circular(24),
                ),
              ),
            ),
          ),
          Container(
            width: 57,
            height: 64,
            decoration: BoxDecoration(
              color: context.colors.textPrimary,
              borderRadius: BorderRadius.circular(30),
            ),
          ),
          Positioned(
            top: 15,
            child: Container(
              width: 47,
              height: 49,
              decoration: BoxDecoration(
                color: skin,
                borderRadius: BorderRadius.circular(25),
              ),
              child: Center(
                child: Icon(
                  Icons.sentiment_satisfied_alt_rounded,
                  color: context.colors.textPrimary,
                  size: 33,
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
