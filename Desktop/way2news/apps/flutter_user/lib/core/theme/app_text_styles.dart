import 'package:flutter/material.dart';
import 'app_colors.dart';

/// Phase 1 typography roles.
///
/// The font families are declared here so the app can use bundled Inter and
/// Noto Sans Telugu assets when present, while still falling back cleanly on
/// platforms where the font files are not yet bundled.
abstract final class AppTypography {
  AppTypography._();

  static const String latinFontFamily = 'Inter';
  static const String teluguFontFamily = 'Noto Sans Telugu';
  static const List<String> fontFallback = [
    teluguFontFamily,
    'Noto Sans',
    'Roboto',
    'Arial',
    'sans-serif',
  ];

  static const display = TextStyle(
    fontFamily: latinFontFamily,
    fontFamilyFallback: fontFallback,
    fontSize: 32,
    fontWeight: FontWeight.w800,
    height: 40 / 32,
    letterSpacing: 0,
    color: AppColors.textPrimary,
  );

  static const storyHeadline = TextStyle(
    fontFamily: latinFontFamily,
    fontFamilyFallback: fontFallback,
    fontSize: 24,
    fontWeight: FontWeight.w800,
    height: 31 / 24,
    letterSpacing: 0,
    color: AppColors.textPrimary,
  );

  static const screenTitle = TextStyle(
    fontFamily: latinFontFamily,
    fontFamilyFallback: fontFallback,
    fontSize: 22,
    fontWeight: FontWeight.w700,
    height: 28 / 22,
    letterSpacing: 0,
    color: AppColors.textPrimary,
  );

  static const sectionTitle = TextStyle(
    fontFamily: latinFontFamily,
    fontFamilyFallback: fontFallback,
    fontSize: 18,
    fontWeight: FontWeight.w700,
    height: 24 / 18,
    letterSpacing: 0,
    color: AppColors.textPrimary,
  );

  static const storySummary = TextStyle(
    fontFamily: latinFontFamily,
    fontFamilyFallback: fontFallback,
    fontSize: 17,
    fontWeight: FontWeight.w400,
    height: 26 / 17,
    letterSpacing: 0,
    color: AppColors.textSecondary,
  );

  static const body = TextStyle(
    fontFamily: latinFontFamily,
    fontFamilyFallback: fontFallback,
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 24 / 16,
    letterSpacing: 0,
    color: AppColors.textPrimary,
  );

  static const bodySmall = TextStyle(
    fontFamily: latinFontFamily,
    fontFamilyFallback: fontFallback,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 21 / 14,
    letterSpacing: 0,
    color: AppColors.textSecondary,
  );

  static const button = TextStyle(
    fontFamily: latinFontFamily,
    fontFamilyFallback: fontFallback,
    fontSize: 15,
    fontWeight: FontWeight.w700,
    height: 20 / 15,
    letterSpacing: 0,
    color: AppColors.textPrimary,
  );

  static const metadata = TextStyle(
    fontFamily: latinFontFamily,
    fontFamilyFallback: fontFallback,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    height: 16 / 12,
    letterSpacing: 0,
    color: AppColors.textMuted,
  );

  static TextStyle forLocale(
    Locale? locale,
    TextStyle base, {
    bool allowSizeAdjustment = true,
  }) {
    if (locale?.languageCode == 'te') {
      return base.copyWith(
        fontFamily: teluguFontFamily,
        fontFamilyFallback: const ['Noto Sans', 'Roboto', 'sans-serif'],
        fontSize:
            allowSizeAdjustment ? (base.fontSize ?? 16) + 1 : base.fontSize,
      );
    }
    return base;
  }
}

/// Backward-compatible style names used by existing screens.
abstract final class AppTextStyles {
  AppTextStyles._();

  static const heroHeadline = AppTypography.display;
  static const feedHeadline = AppTypography.storyHeadline;
  static const sectionHeadline = AppTypography.screenTitle;
  static const bodyLarge = AppTypography.storySummary;
  static const bodyMedium = AppTypography.body;
  static const bodySmall = AppTypography.bodySmall;
  static const caption = AppTypography.metadata;
  static const label = TextStyle(
    fontFamily: AppTypography.latinFontFamily,
    fontFamilyFallback: AppTypography.fontFallback,
    fontSize: 12,
    fontWeight: FontWeight.w700,
    height: 16 / 12,
    letterSpacing: 0,
    color: AppColors.textPrimary,
  );
  static const overline = metadata;
  static const badge = TextStyle(
    fontFamily: AppTypography.latinFontFamily,
    fontFamilyFallback: AppTypography.fontFallback,
    fontSize: 11,
    fontWeight: FontWeight.w800,
    height: 14 / 11,
    letterSpacing: 0,
    color: AppColors.textPrimary,
  );

  static const displayLarge = AppTypography.display;
  static const displayMedium = AppTypography.screenTitle;
  static const displaySmall = AppTypography.screenTitle;
  static const headlineLarge = AppTypography.storyHeadline;
  static const headlineMedium = AppTypography.screenTitle;
  static const headlineSmall = AppTypography.sectionTitle;
  static const titleLarge = AppTypography.screenTitle;
  static const titleMedium = AppTypography.sectionTitle;
  static const titleSmall = AppTypography.bodySmall;
  static const labelLarge = AppTypography.button;
  static const labelMedium = label;
  static const labelSmall = metadata;
  static const metadata = AppTypography.metadata;
  static const bodyXSmall = AppTypography.metadata;
  static const mono = TextStyle(
    fontFamily: 'JetBrains Mono',
    fontFamilyFallback: ['Menlo', 'Consolas', 'monospace'],
    fontSize: 13,
    fontWeight: FontWeight.w400,
    height: 18 / 13,
    letterSpacing: 0,
    color: AppColors.textSecondary,
  );

  static TextStyle regionalBody(String languageCode, TextStyle base) {
    return AppTypography.forLocale(
      Locale(languageCode),
      base,
    );
  }
}
