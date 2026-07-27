import 'package:flutter/material.dart';

/// Phase 1 semantic palette.
///
/// Feature widgets should resolve colors through [ColorScheme], [AppThemeColors],
/// or the context-aware helpers below. Raw color values belong here, not in
/// screen code.
abstract final class AppColors {
  AppColors._();

  // Light semantic colors.
  static const Color primary = Color(0xFF1D4ED8);
  static const Color primaryPressed = Color(0xFF1E3A8A);
  static const Color primaryContainer = Color(0xFFDBEAFE);
  static const Color brandForeground = Color(0xFF0F2747);
  static const Color accent = Color(0xFFF59E0B);
  static const Color accentContainer = Color(0xFFFEF3C7);
  static const Color background = Color(0xFFF8FAFC);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceSubtle = Color(0xFFF1F5F9);
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF475569);
  static const Color textMuted = Color(0xFF64748B);
  static const Color divider = Color(0xFFE2E8F0);
  static const Color breakingNews = Color(0xFFDC2626);
  static const Color error = Color(0xFFB91C1C);
  static const Color success = Color(0xFF15803D);
  static const Color information = Color(0xFF0369A1);

  // Dark semantic colors.
  static const Color primaryDark = Color(0xFF60A5FA);
  static const Color primaryContainerDark = Color(0xFF1E3A8A);
  static const Color brandForegroundDark = Color(0xFFBFDBFE);
  static const Color accentDark = Color(0xFFFBBF24);
  static const Color accentContainerDark = Color(0xFF3B2B08);
  static const Color backgroundDark = Color(0xFF08111F);
  static const Color surfaceDark = Color(0xFF0F1B2D);
  static const Color surfaceElevatedDark = Color(0xFF172338);
  static const Color textPrimaryDark = Color(0xFFF8FAFC);
  static const Color textSecondaryDark = Color(0xFFCBD5E1);
  static const Color textMutedDark = Color(0xFF94A3B8);
  static const Color dividerDark = Color(0xFF263449);
  static const Color breakingNewsDark = Color(0xFFF87171);
  static const Color errorDark = Color(0xFFFCA5A5);
  static const Color successDark = Color(0xFF4ADE80);
  static const Color informationDark = Color(0xFF38BDF8);

  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color onPrimaryDark = Color(0xFF08111F);

  // Compatibility aliases retained for existing widgets.
  static const Color brand = primary;
  static const Color brandHover = primaryPressed;
  static const Color brandLight = primaryContainer;
  static const Color brandDark = primaryPressed;
  static const Color accentMuted = primaryContainer;
  static const Color accentMutedDark = primaryContainerDark;
  static const Color brandBlue = primary;
  static const Color brandBlueHover = primaryPressed;
  static const Color brandBlueLight = primaryContainer;
  static const Color brandBlueLightDark = primaryContainerDark;
  static const Color highlightYellow = accent;
  static const Color highlightYellowDark = accent;
  static const Color successLight = Color(0xFFDCFCE7);
  static const Color warning = Color(0xFF92400E);
  static const Color warningLight = accentContainer;
  static const Color warningDark = Color(0xFF92400E);
  static const Color errorLight = Color(0xFFFEE2E2);
  static const Color info = information;
  static const Color infoLight = Color(0xFFE0F2FE);
  static const Color danger = breakingNews;
  static const Color surfaceRaised = surface;
  static const Color surfacePressed = surfaceSubtle;
  static const Color surfaceHighest = surface;
  static const Color onSurface = textPrimary;
  static const Color onSurfaceSecondary = textSecondary;
  static const Color onSurfaceMuted = textMuted;
  static const Color onSurfaceTertiary = textMuted;
  static const Color dividerStrong = divider;
  static const Color surfaceDarkRaised = surfaceDark;
  static const Color surfaceDarkVariant = surfaceElevatedDark;
  static const Color surfaceDarkHighest = surfaceElevatedDark;
  static const Color surfaceDarkPressed = surfaceElevatedDark;
  static const Color onSurfaceDark = textPrimaryDark;
  static const Color onSurfaceDarkSecondary = textSecondaryDark;
  static const Color onSurfaceDarkMuted = textMutedDark;

  // Category accents use the semantic palette and avoid saffron for body copy.
  static const Color catPolitics = primaryPressed;
  static const Color catSports = Color(0xFF9A3412);
  static const Color catTechnology = primary;
  static const Color catEntertainment = Color(0xFF7C3AED);
  static const Color catBusiness = information;
  static const Color catEducation = Color(0xFF0F766E);
  static const Color catHealth = success;
  static const Color catCrime = breakingNews;
  static const Color catAgriculture = Color(0xFF3F6212);
  static const Color catWeather = information;
  static const Color catNational = brandForeground;
  static const Color catInternational = Color(0xFF475569);
  static const Color catForYou = primary;
  static const Color catMovies = Color(0xFFBE185D);
  static const Color catLocal = Color(0xFF854D0E);

  static Color categoryColor(String slug) => switch (slug.toLowerCase()) {
        'politics' => catPolitics,
        'sports' => catSports,
        'technology' || 'tech' => catTechnology,
        'entertainment' => catEntertainment,
        'business' => catBusiness,
        'education' => catEducation,
        'health' => catHealth,
        'crime' => catCrime,
        'agriculture' => catAgriculture,
        'weather' => catWeather,
        'national' => catNational,
        'international' => catInternational,
        'movies' || 'cinema' => catMovies,
        'local' => catLocal,
        'foryou' || 'for-you' => catForYou,
        _ => catNational,
      };

  static AppThemeColors semanticOf(BuildContext context) =>
      Theme.of(context).extension<AppThemeColors>() ??
      (Theme.of(context).brightness == Brightness.dark
          ? AppThemeColors.dark
          : AppThemeColors.light);

  static Color surfaceOf(BuildContext context) =>
      semanticOf(context).background;
  static Color surfaceRaisedOf(BuildContext context) =>
      semanticOf(context).surface;
  static Color surfacePressedOf(BuildContext context) =>
      semanticOf(context).surfaceSubtle;
  static Color surfaceHighestOf(BuildContext context) =>
      semanticOf(context).surfaceElevated;
  static Color onSurfaceOf(BuildContext context) =>
      semanticOf(context).textPrimary;
  static Color onSurfaceSecondaryOf(BuildContext context) =>
      semanticOf(context).textSecondary;
  static Color onSurfaceMutedOf(BuildContext context) =>
      semanticOf(context).textMuted;
  static Color dividerOf(BuildContext context) => semanticOf(context).divider;
  static Color brandLightOf(BuildContext context) =>
      semanticOf(context).primaryContainer;
  static Color accentMutedOf(BuildContext context) =>
      semanticOf(context).primaryContainer;
  static Color scaffoldBackgroundOf(BuildContext context) =>
      semanticOf(context).background;

  static Color categoryContainerOf(BuildContext context, String slug) =>
      categoryColor(slug).withValues(
        alpha: Theme.of(context).brightness == Brightness.dark ? 0.24 : 0.12,
      );

  static Color categoryForegroundOf(BuildContext context, String slug) =>
      Theme.of(context).brightness == Brightness.dark
          ? semanticOf(context).textPrimary
          : categoryColor(slug);

  static const Color outline = divider;
  static const Color outlineDark = dividerDark;
  static const Color outlineFocus = primary;

  static Color outlineOf(BuildContext context) => semanticOf(context).divider;
  static Color switchActiveOf(BuildContext context) =>
      Theme.of(context).colorScheme.primary;
}

@immutable
class AppThemeColors extends ThemeExtension<AppThemeColors> {
  const AppThemeColors({
    required this.primary,
    required this.onPrimary,
    required this.primaryPressed,
    required this.primaryContainer,
    required this.brandForeground,
    required this.accent,
    required this.accentContainer,
    required this.background,
    required this.surface,
    required this.surfaceSubtle,
    required this.surfaceElevated,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.divider,
    required this.breakingNews,
    required this.error,
    required this.success,
    required this.information,
  });

  final Color primary;
  final Color onPrimary;
  final Color primaryPressed;
  final Color primaryContainer;
  final Color brandForeground;
  final Color accent;
  final Color accentContainer;
  final Color background;
  final Color surface;
  final Color surfaceSubtle;
  final Color surfaceElevated;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color divider;
  final Color breakingNews;
  final Color error;
  final Color success;
  final Color information;

  static const light = AppThemeColors(
    primary: AppColors.primary,
    onPrimary: AppColors.onPrimary,
    primaryPressed: AppColors.primaryPressed,
    primaryContainer: AppColors.primaryContainer,
    brandForeground: AppColors.brandForeground,
    accent: AppColors.accent,
    accentContainer: AppColors.accentContainer,
    background: AppColors.background,
    surface: AppColors.surface,
    surfaceSubtle: AppColors.surfaceSubtle,
    surfaceElevated: AppColors.surface,
    textPrimary: AppColors.textPrimary,
    textSecondary: AppColors.textSecondary,
    textMuted: AppColors.textMuted,
    divider: AppColors.divider,
    breakingNews: AppColors.breakingNews,
    error: AppColors.error,
    success: AppColors.success,
    information: AppColors.information,
  );

  static const dark = AppThemeColors(
    primary: AppColors.primaryDark,
    onPrimary: AppColors.onPrimaryDark,
    primaryPressed: AppColors.primaryContainerDark,
    primaryContainer: AppColors.primaryContainerDark,
    brandForeground: AppColors.brandForegroundDark,
    accent: AppColors.accentDark,
    accentContainer: AppColors.accentContainerDark,
    background: AppColors.backgroundDark,
    surface: AppColors.surfaceDark,
    surfaceSubtle: AppColors.surfaceElevatedDark,
    surfaceElevated: AppColors.surfaceElevatedDark,
    textPrimary: AppColors.textPrimaryDark,
    textSecondary: AppColors.textSecondaryDark,
    textMuted: AppColors.textMutedDark,
    divider: AppColors.dividerDark,
    breakingNews: AppColors.breakingNewsDark,
    error: AppColors.errorDark,
    success: AppColors.successDark,
    information: AppColors.informationDark,
  );

  @override
  AppThemeColors copyWith({
    Color? primary,
    Color? onPrimary,
    Color? primaryPressed,
    Color? primaryContainer,
    Color? brandForeground,
    Color? accent,
    Color? accentContainer,
    Color? background,
    Color? surface,
    Color? surfaceSubtle,
    Color? surfaceElevated,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? divider,
    Color? breakingNews,
    Color? error,
    Color? success,
    Color? information,
  }) {
    return AppThemeColors(
      primary: primary ?? this.primary,
      onPrimary: onPrimary ?? this.onPrimary,
      primaryPressed: primaryPressed ?? this.primaryPressed,
      primaryContainer: primaryContainer ?? this.primaryContainer,
      brandForeground: brandForeground ?? this.brandForeground,
      accent: accent ?? this.accent,
      accentContainer: accentContainer ?? this.accentContainer,
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceSubtle: surfaceSubtle ?? this.surfaceSubtle,
      surfaceElevated: surfaceElevated ?? this.surfaceElevated,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      divider: divider ?? this.divider,
      breakingNews: breakingNews ?? this.breakingNews,
      error: error ?? this.error,
      success: success ?? this.success,
      information: information ?? this.information,
    );
  }

  @override
  AppThemeColors lerp(ThemeExtension<AppThemeColors>? other, double t) {
    if (other is! AppThemeColors) return this;
    return AppThemeColors(
      primary: Color.lerp(primary, other.primary, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      primaryPressed: Color.lerp(primaryPressed, other.primaryPressed, t)!,
      primaryContainer:
          Color.lerp(primaryContainer, other.primaryContainer, t)!,
      brandForeground: Color.lerp(brandForeground, other.brandForeground, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentContainer: Color.lerp(accentContainer, other.accentContainer, t)!,
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceSubtle: Color.lerp(surfaceSubtle, other.surfaceSubtle, t)!,
      surfaceElevated: Color.lerp(surfaceElevated, other.surfaceElevated, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      divider: Color.lerp(divider, other.divider, t)!,
      breakingNews: Color.lerp(breakingNews, other.breakingNews, t)!,
      error: Color.lerp(error, other.error, t)!,
      success: Color.lerp(success, other.success, t)!,
      information: Color.lerp(information, other.information, t)!,
    );
  }
}
