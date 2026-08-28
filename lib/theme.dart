import 'package:flutter/material.dart';

/// Colors and typography ported from the GramUdyam DESIGN.md tokens.
class AppColors {
  static const surface = Color(0xFFFFF9EA);
  static const surfaceDim = Color(0xFFE0DAC4);
  static const surfaceBright = Color(0xFFFFF9EA);
  static const surfaceContainerLowest = Color(0xFFFFFFFF);
  static const surfaceContainerLow = Color(0xFFFAF4DD);
  static const surfaceContainer = Color(0xFFF5EED7);
  static const surfaceContainerHigh = Color(0xFFEFE8D2);
  static const surfaceContainerHighest = Color(0xFFE9E2CC);
  static const onSurface = Color(0xFF1E1C0E);
  static const onSurfaceVariant = Color(0xFF40493D);
  static const inverseSurface = Color(0xFF333121);
  static const inverseOnSurface = Color(0xFFF8F1DA);
  static const outline = Color(0xFF707A6C);
  static const outlineVariant = Color(0xFFBFCABA);

  static const primary = Color(0xFF0D631B);
  static const onPrimary = Color(0xFFFFFFFF);
  static const primaryContainer = Color(0xFF2E7D32);
  static const onPrimaryContainer = Color(0xFFCBFFC2);
  static const inversePrimary = Color(0xFF88D982);

  static const secondary = Color(0xFF964900);
  static const onSecondary = Color(0xFFFFFFFF);
  static const secondaryContainer = Color(0xFFFC820C);
  static const onSecondaryContainer = Color(0xFF5E2C00);

  static const tertiary = Color(0xFF005A8C);
  static const onTertiary = Color(0xFFFFFFFF);
  static const tertiaryContainer = Color(0xFF0073B2);
  static const onTertiaryContainer = Color(0xFFE9F2FF);

  static const error = Color(0xFFBA1A1A);
  static const onError = Color(0xFFFFFFFF);
  static const errorContainer = Color(0xFFFFDAD6);
  static const onErrorContainer = Color(0xFF93000A);

  static const background = Color(0xFFFFF9EA);
  static const onBackground = Color(0xFF1E1C0E);
  static const surfaceVariant = Color(0xFFE9E2CC);
}

class AppRadius {
  static const sm = 4.0;
  static const md = 8.0;
  static const lg = 12.0;
  static const xl = 24.0;
  static const full = 999.0;
}

class AppSpacing {
  static const unit = 8.0;
  static const containerPadding = 24.0;
  static const gutter = 16.0;
  static const touchTargetMin = 56.0;
  static const stackGap = 20.0;
}

ThemeData buildAppTheme() {
  final base = ThemeData(useMaterial3: true, fontFamily: 'NotoSansFallback');
  return base.copyWith(
    scaffoldBackgroundColor: AppColors.background,
    colorScheme: const ColorScheme.light(
      primary: AppColors.primary,
      onPrimary: AppColors.onPrimary,
      primaryContainer: AppColors.primaryContainer,
      onPrimaryContainer: AppColors.onPrimaryContainer,
      secondary: AppColors.secondary,
      onSecondary: AppColors.onSecondary,
      secondaryContainer: AppColors.secondaryContainer,
      onSecondaryContainer: AppColors.onSecondaryContainer,
      tertiary: AppColors.tertiary,
      onTertiary: AppColors.onTertiary,
      tertiaryContainer: AppColors.tertiaryContainer,
      onTertiaryContainer: AppColors.onTertiaryContainer,
      error: AppColors.error,
      onError: AppColors.onError,
      errorContainer: AppColors.errorContainer,
      onErrorContainer: AppColors.onErrorContainer,
      surface: AppColors.surface,
      onSurface: AppColors.onSurface,
      surfaceContainerHighest: AppColors.surfaceContainerHighest,
      outline: AppColors.outline,
      outlineVariant: AppColors.outlineVariant,
      inverseSurface: AppColors.inverseSurface,
      onInverseSurface: AppColors.inverseOnSurface,
      inversePrimary: AppColors.inversePrimary,
    ),
    textTheme: base.textTheme.apply(
      bodyColor: AppColors.onBackground,
      displayColor: AppColors.onBackground,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.background,
      foregroundColor: AppColors.onBackground,
      elevation: 0,
      centerTitle: true,
    ),
  );
}

/// Text style helpers matching the design tokens (display, headline, body, label).
class AppText {
  static const display = TextStyle(
    fontSize: 32,
    height: 40 / 32,
    fontWeight: FontWeight.w700,
    color: AppColors.primary,
    letterSpacing: -0.5,
  );
  static const headlineLg = TextStyle(
    fontSize: 28,
    height: 36 / 28,
    fontWeight: FontWeight.w700,
    color: AppColors.onBackground,
  );
  static const headlineMd = TextStyle(
    fontSize: 24,
    height: 32 / 24,
    fontWeight: FontWeight.w600,
    color: AppColors.onBackground,
  );
  static const bodyLg = TextStyle(
    fontSize: 20,
    height: 30 / 20,
    fontWeight: FontWeight.w400,
    color: AppColors.onSurfaceVariant,
  );
  static const bodyMd = TextStyle(
    fontSize: 18,
    height: 28 / 18,
    fontWeight: FontWeight.w400,
    color: AppColors.onSurfaceVariant,
  );
  static const labelLg = TextStyle(
    fontSize: 16,
    height: 24 / 16,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.5,
    color: AppColors.onSurface,
  );
}
