import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/theme/app_theme.dart';
import '../domain/models.dart';
export '../../core/localization/app_localizations.dart';
export '../../core/theme/app_theme.dart';
export 'friends_illustration.dart';

class AGPage extends StatelessWidget {
  const AGPage({
    super.key,
    required this.title,
    required this.children,
    this.actions,
    this.bottom,
    this.back = true,
    this.subtitle,
  });
  final String title;
  final List<Widget> children;
  final List<Widget>? actions;
  final Widget? bottom;
  final bool back;
  final String? subtitle;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      automaticallyImplyLeading: false,
      leading: back
          ? Padding(
              padding: const EdgeInsets.only(left: AGSpacing.sm),
              child: AGIconButton(
                icon: Icons.chevron_left_rounded,
                label: context.l10n.t('back'),
                onPressed: () =>
                    context.canPop() ? context.pop() : context.go('/home'),
              ),
            )
          : null,
      title: Text(title),
      actions: actions == null
          ? null
          : [...actions!, const SizedBox(width: AGSpacing.sm)],
    ),
    body: SafeArea(
      top: false,
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ListView(
            padding: const EdgeInsets.all(AGSpacing.page),
            children: [
              if (subtitle != null) ...[
                Text(
                  subtitle!,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: context.colors.textSecondary,
                  ),
                ),
                const SizedBox(height: AGSpacing.xl),
              ],
              for (var i = 0; i < children.length; i++) ...[
                children[i],
                if (i < children.length - 1)
                  const SizedBox(height: AGSpacing.lg),
              ],
              const SizedBox(height: AGSpacing.xl),
            ],
          ),
        ),
      ),
    ),
    bottomNavigationBar: bottom == null
        ? null
        : SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.all(AGSpacing.page),
              decoration: BoxDecoration(
                color: context.colors.background,
                border: Border(top: BorderSide(color: context.colors.divider)),
              ),
              child: Align(
                heightFactor: 1,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: bottom,
                ),
              ),
            ),
          ),
  );
}

class AGCard extends StatelessWidget {
  const AGCard({
    super.key,
    required this.child,
    this.color,
    this.padding,
    this.onTap,
  });
  final Widget child;
  final Color? color;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(AGRadii.card),
      boxShadow: [
        BoxShadow(
          color: context.colors.shadow,
          blurRadius: 20,
          offset: const Offset(0, 6),
        ),
      ],
    ),
    child: Material(
      color: color ?? context.colors.surface,
      borderRadius: BorderRadius.circular(AGRadii.card),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: padding ?? const EdgeInsets.all(AGSpacing.page),
          child: child,
        ),
      ),
    ),
  );
}

class AGButton extends StatelessWidget {
  const AGButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.secondary = false,
    this.loading = false,
  });
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool secondary, loading;
  @override
  Widget build(BuildContext context) {
    final child = loading
        ? Semantics(
            label: context.l10n.t('loading'),
            child: const SizedBox.square(
              dimension: 24,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(child: Text(label, textAlign: TextAlign.center)),
              if (icon != null) ...[
                const SizedBox(width: AGSpacing.md),
                Icon(icon, size: 20),
              ],
            ],
          );
    return SizedBox(
      width: double.infinity,
      child: secondary
          ? OutlinedButton(onPressed: loading ? null : onPressed, child: child)
          : FilledButton(onPressed: loading ? null : onPressed, child: child),
    );
  }
}

class AGIconButton extends StatelessWidget {
  const AGIconButton({
    super.key,
    required this.icon,
    required this.label,
    this.onPressed,
    this.color,
  });
  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final Color? color;
  @override
  Widget build(BuildContext context) => Tooltip(
    message: label,
    child: Container(
      decoration: BoxDecoration(
        color: context.colors.surface,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: context.colors.shadow,
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: IconButton(
        onPressed: onPressed,
        icon: Icon(icon, color: color ?? context.colors.textPrimary),
        constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
        tooltip: label,
      ),
    ),
  );
}

class AGSection extends StatelessWidget {
  const AGSection({super.key, required this.title, this.action, this.onAction});
  final String title;
  final String? action;
  final VoidCallback? onAction;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(title, style: Theme.of(context).textTheme.titleLarge),
      ),
      if (action != null) TextButton(onPressed: onAction, child: Text(action!)),
    ],
  );
}

class AGBadge extends StatelessWidget {
  const AGBadge({super.key, required this.label, this.color, this.icon});
  final String label;
  final Color? color;
  final IconData? icon;
  @override
  Widget build(BuildContext context) {
    final shade = color ?? context.colors.accent;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AGSpacing.md,
        vertical: AGSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: shade.withValues(alpha: .12),
        borderRadius: BorderRadius.circular(AGRadii.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: shade),
            const SizedBox(width: AGSpacing.xs),
          ],
          Flexible(
            child: Text(
              label,
              style: Theme.of(
                context,
              ).textTheme.labelSmall?.copyWith(color: shade),
            ),
          ),
        ],
      ),
    );
  }
}

class AGStatus extends StatelessWidget {
  const AGStatus({super.key, required this.status});
  final EventStatus status;
  @override
  Widget build(BuildContext context) => AGBadge(
    label: context.l10n.t(status.name),
    color: switch (status) {
      EventStatus.locked => context.colors.success,
      EventStatus.collecting => context.colors.warning,
      EventStatus.draft ||
      EventStatus.completed => context.colors.textSecondary,
      _ => context.colors.accent,
    },
  );
}

class AGField extends StatelessWidget {
  const AGField({
    super.key,
    required this.label,
    this.controller,
    this.hint,
    this.maxLines = 1,
    this.keyboardType,
    this.validator,
    this.suffix,
    this.obscureText = false,
  });
  final String label;
  final TextEditingController? controller;
  final String? hint;
  final int maxLines;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;
  final Widget? suffix;
  final bool obscureText;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: Theme.of(context).textTheme.titleSmall),
      const SizedBox(height: AGSpacing.sm),
      TextFormField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: keyboardType,
        validator: validator,
        obscureText: obscureText,
        decoration: InputDecoration(hintText: hint, suffixIcon: suffix),
      ),
    ],
  );
}

class AGEmpty extends StatelessWidget {
  const AGEmpty({
    super.key,
    required this.title,
    this.message,
    this.action,
    this.onAction,
    this.icon = Icons.auto_awesome_rounded,
  });
  final String title;
  final String? message, action;
  final VoidCallback? onAction;
  final IconData icon;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(
      vertical: AGSpacing.xxl,
      horizontal: AGSpacing.lg,
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 96,
          height: 96,
          decoration: BoxDecoration(
            color: context.colors.accentSoft,
            borderRadius: BorderRadius.circular(AGRadii.large),
          ),
          child: Icon(icon, size: 44, color: context.colors.accent),
        ),
        const SizedBox(height: AGSpacing.xl),
        Text(
          title,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        if (message != null) ...[
          const SizedBox(height: AGSpacing.sm),
          Text(
            message!,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: context.colors.textSecondary,
            ),
          ),
        ],
        if (action != null) ...[
          const SizedBox(height: AGSpacing.xl),
          AGButton(label: action!, onPressed: onAction),
        ],
      ],
    ),
  );
}

class AGSkeleton extends StatelessWidget {
  const AGSkeleton({super.key});
  @override
  Widget build(BuildContext context) => Semantics(
    label: context.l10n.t('loading'),
    child: Column(
      children: List.generate(
        3,
        (index) => Padding(
          padding: const EdgeInsets.only(bottom: AGSpacing.lg),
          child: AGCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 100,
                  decoration: BoxDecoration(
                    color: context.colors.surfaceWarm,
                    borderRadius: BorderRadius.circular(AGRadii.medium),
                  ),
                ),
                const SizedBox(height: AGSpacing.lg),
                FractionallySizedBox(
                  widthFactor: .6,
                  child: Container(
                    height: 16,
                    color: context.colors.surfaceWarm,
                  ),
                ),
                const SizedBox(height: AGSpacing.sm),
                Container(height: 12, color: context.colors.surfaceWarm),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class AGError extends StatelessWidget {
  const AGError({super.key, this.error, required this.onRetry});
  final Object? error;
  final VoidCallback onRetry;
  @override
  Widget build(BuildContext context) => AGEmpty(
    title: context.l10n.t('somethingWrong'),
    message: context.l10n.t('errorMessage'),
    icon: Icons.cloud_off_rounded,
    action: context.l10n.t('retry'),
    onAction: onRetry,
  );
}

class AGAsync<T> extends StatelessWidget {
  const AGAsync({
    super.key,
    required this.value,
    required this.builder,
    required this.onRetry,
  });
  final AsyncValue<T> value;
  final Widget Function(T) builder;
  final VoidCallback onRetry;
  @override
  Widget build(BuildContext context) => value.when(
    data: builder,
    error: (e, _) => AGError(error: e, onRetry: onRetry),
    loading: () => const Padding(
      padding: EdgeInsets.all(AGSpacing.page),
      child: AGSkeleton(),
    ),
  );
}

class AGAvatar extends StatelessWidget {
  const AGAvatar({super.key, required this.name, this.size = 40});
  final String name;
  final double size;
  @override
  Widget build(BuildContext context) {
    final parts = name.trim().split(RegExp(r'\s+'));
    final initials = parts
        .where((p) => p.isNotEmpty)
        .take(2)
        .map((p) => p.characters.first)
        .join()
        .toUpperCase();
    final palette = [
      context.colors.accentSoft,
      context.colors.primarySoft,
      context.colors.pinkSoft,
    ];
    return Semantics(
      label: name,
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: palette[name.codeUnits.fold<int>(0, (a, b) => a + b) % 3],
          shape: BoxShape.circle,
          border: Border.all(color: context.colors.surface, width: 2),
        ),
        child: Text(
          initials,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: context.colors.accent,
            fontSize: size * .32,
          ),
        ),
      ),
    );
  }
}

class AGAvatarStack extends StatelessWidget {
  const AGAvatarStack({super.key, required this.names});
  final List<String> names;
  @override
  Widget build(BuildContext context) => SizedBox(
    height: 32,
    width: 32 + math.min(names.length, 4) * 22.0,
    child: Stack(
      children: [
        for (var i = 0; i < math.min(names.length, 4); i++)
          Positioned(
            left: i * 22.0,
            child: AGAvatar(name: names[i], size: 32),
          ),
        if (names.length > 4)
          Positioned(
            left: 88,
            child: CircleAvatar(
              radius: 16,
              backgroundColor: context.colors.accentSoft,
              child: Text(
                '+${names.length - 4}',
                style: Theme.of(context).textTheme.labelSmall,
              ),
            ),
          ),
      ],
    ),
  );
}

class AGScoreRing extends StatelessWidget {
  const AGScoreRing({super.key, required this.score, this.size = 120});
  final double score, size;
  @override
  Widget build(BuildContext context) => Semantics(
    label: '${context.l10n.t('fit')}: ${score.round()}%',
    child: TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: score),
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : AGMotion.reveal,
      builder: (context, value, _) => SizedBox.square(
        dimension: size,
        child: CustomPaint(
          painter: _ScorePainter(value: value, colors: context.colors),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${value.round()}',
                  style: Theme.of(
                    context,
                  ).textTheme.displayLarge?.copyWith(fontSize: size * .29),
                ),
                Text(
                  context.l10n.t('fit'),
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class _ScorePainter extends CustomPainter {
  _ScorePainter({required this.value, required this.colors});
  final double value;
  final AppColors colors;
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final circle = rect.deflate(7);
    canvas.drawArc(
      circle,
      0,
      2 * math.pi,
      false,
      Paint()
        ..color = colors.divider
        ..strokeWidth = 8
        ..style = PaintingStyle.stroke,
    );
    canvas.drawArc(
      circle,
      -math.pi / 2,
      2 * math.pi * value.clamp(0, 100) / 100,
      false,
      Paint()
        ..shader = SweepGradient(
          startAngle: -math.pi / 2,
          endAngle: 1.5 * math.pi,
          colors: [colors.warning, colors.success],
        ).createShader(rect)
        ..strokeWidth = 8
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_ScorePainter oldDelegate) =>
      oldDelegate.value != value || oldDelegate.colors != colors;
}

class AGScoreBar extends StatelessWidget {
  const AGScoreBar({super.key, required this.label, required this.score});
  final String label;
  final double score;
  @override
  Widget build(BuildContext context) => Column(
    children: [
      Row(
        children: [
          Expanded(child: Text(label)),
          Text(
            '${score.round()}%',
            style: Theme.of(context).textTheme.titleSmall,
          ),
        ],
      ),
      const SizedBox(height: AGSpacing.sm),
      ClipRRect(
        borderRadius: BorderRadius.circular(AGRadii.pill),
        child: LinearProgressIndicator(
          value: score.clamp(0, 100) / 100,
          minHeight: 8,
          color: score >= 80
              ? context.colors.success
              : score >= 50
              ? context.colors.warning
              : context.colors.danger,
          backgroundColor: context.colors.surfaceWarm,
        ),
      ),
      const SizedBox(height: AGSpacing.lg),
    ],
  );
}

class AGCategory extends StatelessWidget {
  const AGCategory({
    super.key,
    required this.label,
    required this.emoji,
    this.selected = false,
    required this.onTap,
  });
  final String label, emoji;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Semantics(
    selected: selected,
    button: true,
    child: InkWell(
      borderRadius: BorderRadius.circular(AGRadii.medium),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AGSpacing.xs,
          vertical: AGSpacing.sm,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: AGMotion.tap,
              width: 56,
              height: 56,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: context.colors.surface,
                border: Border.all(
                  color: selected
                      ? context.colors.accent
                      : context.colors.divider,
                  width: selected ? 2 : 1,
                ),
              ),
              child: Text(emoji, style: const TextStyle(fontSize: 25)),
            ),
            const SizedBox(height: AGSpacing.sm),
            Text(
              label,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: selected
                    ? context.colors.accent
                    : context.colors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class AGInfo extends StatelessWidget {
  const AGInfo({super.key, required this.label, required this.icon});
  final String label;
  final IconData icon;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(AGSpacing.md),
    decoration: BoxDecoration(
      color: context.colors.surfaceWarm,
      borderRadius: BorderRadius.circular(AGRadii.small),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: context.colors.accent, size: 18),
        const SizedBox(width: AGSpacing.sm),
        Flexible(
          child: Text(label, style: Theme.of(context).textTheme.labelMedium),
        ),
      ],
    ),
  );
}

class AGEventCard extends StatelessWidget {
  const AGEventCard({
    super.key,
    required this.event,
    required this.groupName,
    this.onTap,
    this.onFavorite,
  });
  final PlanEvent event;
  final String groupName;
  final VoidCallback? onTap, onFavorite;
  @override
  Widget build(BuildContext context) => AGCard(
    padding: EdgeInsets.zero,
    onTap: onTap,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 146,
          width: double.infinity,
          decoration: BoxDecoration(
            color: event.category == 'Food'
                ? context.colors.pinkSoft
                : context.colors.accentSoft,
          ),
          child: Stack(
            children: [
              Positioned(
                right: -18,
                bottom: -28,
                child: Icon(
                  Icons.auto_awesome_rounded,
                  size: 130,
                  color: context.colors.accent.withValues(alpha: .06),
                ),
              ),
              Center(
                child: Text(event.emoji, style: const TextStyle(fontSize: 65)),
              ),
              Positioned(
                top: AGSpacing.md,
                right: AGSpacing.md,
                child: AGIconButton(
                  icon: event.isFavorite
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  label: context.l10n.t('favorite'),
                  color: event.isFavorite ? context.colors.heart : null,
                  onPressed: onFavorite,
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(AGSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                event.title,
                style: Theme.of(context).textTheme.titleMedium,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: AGSpacing.xs),
              Text(groupName, style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: AGSpacing.md),
              Text(
                '${DateFormat('EEE, d MMM').format(event.date)} · ${event.headcount}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: AGSpacing.md),
              Wrap(
                spacing: AGSpacing.sm,
                runSpacing: AGSpacing.sm,
                children: [
                  AGStatus(status: event.status),
                  if (event.fitScore > 0)
                    AGBadge(
                      label: context.l10n.t('fitPercent', {
                        'score': event.fitScore.round().toString(),
                      }),
                      icon: Icons.auto_awesome_rounded,
                    ),
                ],
              ),
              const SizedBox(height: AGSpacing.md),
              Row(
                children: [
                  Icon(
                    Icons.location_on_outlined,
                    size: 16,
                    color: context.colors.accent,
                  ),
                  const SizedBox(width: AGSpacing.xs),
                  Expanded(
                    child: Text(
                      event.location,
                      style: Theme.of(context).textTheme.bodySmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class AGIdeaCard extends StatelessWidget {
  const AGIdeaCard({super.key, required this.idea, this.trailing, this.onTap});
  final Idea idea;
  final Widget? trailing;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => AGCard(
    onTap: onTap,
    child: Row(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: context.colors.accentSoft,
            borderRadius: BorderRadius.circular(AGRadii.small),
          ),
          child: Icon(
            idea.category == 'Food'
                ? Icons.restaurant_rounded
                : idea.category == 'Movie'
                ? Icons.movie_outlined
                : Icons.sports_rounded,
            color: context.colors.accent,
          ),
        ),
        const SizedBox(width: AGSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(idea.title, style: Theme.of(context).textTheme.titleMedium),
              Text(
                context.l10n.t('perPerson', {
                  'amount': idea.cost.round().toString(),
                }),
                style: Theme.of(context).textTheme.bodySmall,
              ),
              Text(idea.location, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
        ?trailing,
      ],
    ),
  );
}

void agToast(BuildContext context, String text) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(text), duration: const Duration(seconds: 3)),
  );
}

Future<bool> agConfirm(
  BuildContext context, {
  required String title,
  String? message,
  String? confirmLabel,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: message == null ? null : Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(ctx.l10n.t('cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(confirmLabel ?? ctx.l10n.t('confirm')),
          ),
        ],
      ),
    ) ??
    false;
Future<T?> agSheet<T>(
  BuildContext context, {
  required String title,
  required Widget child,
}) => showModalBottomSheet<T>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  showDragHandle: true,
  builder: (ctx) => Padding(
    padding: EdgeInsets.fromLTRB(
      AGSpacing.page,
      AGSpacing.sm,
      AGSpacing.page,
      AGSpacing.page + MediaQuery.viewInsetsOf(ctx).bottom,
    ),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(ctx).textTheme.headlineSmall),
          const SizedBox(height: AGSpacing.xl),
          child,
        ],
      ),
    ),
  ),
);
