import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

abstract final class AGSpacing {
  static const double xs = 4,
      sm = 8,
      md = 12,
      lg = 16,
      page = 20,
      xl = 24,
      xxl = 32;
}

abstract final class AGRadii {
  static const double small = 12,
      medium = 20,
      large = 28,
      card = 24,
      pill = 999;
}

abstract final class AGMotion {
  static const tap = Duration(milliseconds: 150);
  static const transition = Duration(milliseconds: 300);
  static const reveal = Duration(milliseconds: 800);
}

@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({this.dark = false});
  final bool dark;
  Color get background => Color(dark ? 0xFF15121F : 0xFFFFF8F0);
  Color get surface => Color(dark ? 0xFF201C2E : 0xFFFFFFFF);
  Color get surfaceWarm => Color(dark ? 0xFF2A2438 : 0xFFFFF3E6);
  Color get primary => Color(dark ? 0xFFFF9A47 : 0xFFF7882F);
  Color get primaryDark => const Color(0xFFE97512);
  Color get primarySoft => Color(dark ? 0xFF4A3320 : 0xFFFDE3C8);
  Color get accent => Color(dark ? 0xFF9A82F0 : 0xFF6C4FD1);
  Color get accentSoft => Color(dark ? 0xFF2F2750 : 0xFFE9E3F7);
  Color get accentChip => Color(dark ? 0xFF2F2750 : 0xFFEFEAFB);
  Color get pinkSoft => Color(dark ? 0xFF412938 : 0xFFFBE3E6);
  Color get textPrimary => Color(dark ? 0xFFF4F1FA : 0xFF1E1B2E);
  Color get textSecondary => Color(dark ? 0xFFA9A4B8 : 0xFF6F6C7A);
  Color get textOnPrimary => const Color(0xFFFFFFFF);
  Color get divider => Color(dark ? 0xFF393247 : 0xFFEFE6DA);
  Color get success => const Color(0xFF2FA66A);
  Color get warning => const Color(0xFFF5A623);
  Color get danger => const Color(0xFFE5484D);
  Color get heart => const Color(0xFFE8484F);
  Color get shadow => const Color(0x14785A28);
  @override
  AppColors copyWith({bool? dark}) => AppColors(dark: dark ?? this.dark);
  @override
  AppColors lerp(covariant AppColors? other, double t) =>
      t < .5 ? this : (other ?? this);
}

extension AgreeGoThemeContext on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>()!;
}

abstract final class AppTheme {
  static ThemeData build({bool dark = false}) {
    final c = AppColors(dark: dark);
    final base = ThemeData(
      useMaterial3: true,
      brightness: dark ? Brightness.dark : Brightness.light,
    );
    final body = GoogleFonts.nunitoSansTextTheme(base.textTheme);
    TextStyle nunito(double size, FontWeight weight) => GoogleFonts.nunito(
      fontSize: size,
      fontWeight: weight,
      color: c.textPrimary,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final text = body.copyWith(
      displayLarge: nunito(34, FontWeight.w800).copyWith(height: 1.15),
      displayMedium: nunito(30, FontWeight.w800),
      headlineLarge: nunito(28, FontWeight.w800),
      headlineMedium: nunito(24, FontWeight.w800),
      headlineSmall: nunito(22, FontWeight.w700),
      titleLarge: nunito(20, FontWeight.w800),
      titleMedium: nunito(17, FontWeight.w700),
      titleSmall: nunito(14, FontWeight.w700),
      bodyLarge: GoogleFonts.nunitoSans(
        fontSize: 16,
        color: c.textPrimary,
        height: 1.5,
      ),
      bodyMedium: GoogleFonts.nunitoSans(
        fontSize: 14,
        color: c.textPrimary,
        height: 1.5,
      ),
      bodySmall: GoogleFonts.nunitoSans(
        fontSize: 12,
        color: c.textSecondary,
        height: 1.4,
      ),
      labelLarge: nunito(16, FontWeight.w800),
      labelMedium: nunito(14, FontWeight.w600),
      labelSmall: nunito(12, FontWeight.w700),
    );
    final pill = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AGRadii.pill),
    );
    return base.copyWith(
      extensions: [c],
      scaffoldBackgroundColor: c.background,
      colorScheme:
          ColorScheme.fromSeed(
            seedColor: c.primary,
            brightness: dark ? Brightness.dark : Brightness.light,
          ).copyWith(
            primary: c.primary,
            onPrimary: c.textOnPrimary,
            secondary: c.accent,
            surface: c.surface,
            onSurface: c.textPrimary,
            error: c.danger,
            outline: c.divider,
          ),
      textTheme: text,
      dividerColor: c.divider,
      appBarTheme: AppBarTheme(
        backgroundColor: c.background,
        surfaceTintColor: c.background,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: text.headlineSmall,
        iconTheme: IconThemeData(color: c.textPrimary),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: c.primary,
          foregroundColor: c.textOnPrimary,
          minimumSize: const Size(48, 56),
          shape: pill,
          textStyle: text.labelLarge,
          padding: const EdgeInsets.symmetric(
            horizontal: AGSpacing.xl,
            vertical: AGSpacing.lg,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: c.primary,
          backgroundColor: c.surface,
          minimumSize: const Size(48, 56),
          shape: pill,
          side: BorderSide(color: c.primary, width: 1.5),
          textStyle: text.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: c.primary,
          minimumSize: const Size(48, 48),
          textStyle: text.labelMedium,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: c.surface,
        contentPadding: const EdgeInsets.all(AGSpacing.page),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AGRadii.medium),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AGRadii.medium),
          borderSide: BorderSide(color: c.divider),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AGRadii.medium),
          borderSide: BorderSide(color: c.accent, width: 2),
        ),
        hintStyle: text.bodyMedium?.copyWith(color: c.textSecondary),
      ),
      chipTheme: base.chipTheme.copyWith(
        backgroundColor: c.accentChip,
        selectedColor: c.primarySoft,
        side: BorderSide.none,
        shape: pill,
        labelStyle: text.labelMedium?.copyWith(color: c.accent),
      ),
      cardTheme: CardThemeData(
        color: c.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AGRadii.card),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: c.background,
        surfaceTintColor: c.background,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AGRadii.large),
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: c.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AGRadii.large),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: c.textPrimary,
        contentTextStyle: text.bodyMedium?.copyWith(color: c.surface),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AGRadii.small),
        ),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: c.primary,
        thumbColor: c.primary,
        inactiveTrackColor: c.primarySoft,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: c.accent),
    );
  }
}
