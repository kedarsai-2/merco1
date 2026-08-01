import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'app_text_styles.dart';
import '../design_system/design_tokens.dart';

/// Brand red tuned for dark surfaces — same value the legacy `AppPalette.dark()`
/// used. Brighter than `AppColors.brand` so it stays legible on near-black
/// backgrounds.
const Color _darkBrand = Color(0xFFFF5C5C);

/// Returns a fully configured [ThemeData] for light mode.
ThemeData buildLightTheme() {
  const scheme = ColorScheme.light(
    primary: AppColors.brand,
    onPrimary: Colors.white,
    primaryContainer: AppColors.brandLight,
    onPrimaryContainer: AppColors.brandDark,
    secondary: AppColors.info,
    onSecondary: Colors.black,
    secondaryContainer: AppColors.infoLight,
    onSecondaryContainer: AppColors.info,
    surface: AppColors.surface,
    onSurface: AppColors.onSurface,
    surfaceContainerHighest: AppColors.surfacePressed,
    error: AppColors.error,
    onError: Colors.white,
    outline: AppColors.divider,
    outlineVariant: AppColors.dividerStrong,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    brightness: Brightness.light,
    scaffoldBackgroundColor: AppColors.surfaceRaised,
    fontFamily: 'DM Sans',
    textTheme: const TextTheme(
      displayLarge: AppTextStyles.heroHeadline,
      headlineMedium: AppTextStyles.sectionHeadline,
      titleMedium: AppTextStyles.feedHeadline,
      bodyLarge: AppTextStyles.bodyLarge,
      bodyMedium: AppTextStyles.bodyMedium,
      bodySmall: AppTextStyles.bodySmall,
      labelLarge: AppTextStyles.labelLarge,
      labelMedium: AppTextStyles.label,
      labelSmall: AppTextStyles.overline,
    ),
    cardTheme: CardThemeData(
      color: AppColors.surfaceRaised,
      elevation: AppElevation.xs,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.card,
        side: const BorderSide(color: AppColors.divider, width: 0.5),
      ),
      margin: EdgeInsets.zero,
    ),
    appBarTheme: const AppBarTheme(
      centerTitle: false,
      elevation: 0,
      scrolledUnderElevation: AppElevation.xs,
      backgroundColor: AppColors.surface,
      foregroundColor: AppColors.onSurface,
      titleTextStyle: AppTextStyles.sectionHeadline,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: AppColors.surfaceRaised,
      indicatorColor: AppColors.accentMuted,
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return AppTextStyles.label.copyWith(
          color: selected ? AppColors.brand : AppColors.onSurfaceMuted,
        );
      }),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return IconThemeData(
          color: selected ? AppColors.brand : AppColors.onSurfaceMuted,
          size: 24,
        );
      }),
      height: AppTouchTarget.bottomNavItem,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.brand,
        foregroundColor: Colors.white,
        minimumSize: const Size(0, AppTouchTarget.buttonHeight),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.base),
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.button),
        textStyle: AppTextStyles.labelLarge,
        elevation: 0,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.onSurface,
        minimumSize: const Size(0, AppTouchTarget.buttonHeight),
        side: const BorderSide(color: AppColors.dividerStrong),
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.button),
        textStyle: AppTextStyles.labelLarge,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.base),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.brand,
        minimumSize: const Size(0, AppTouchTarget.min),
        textStyle: AppTextStyles.labelLarge,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surfacePressed,
      border: const OutlineInputBorder(
        borderRadius: AppRadius.input,
        borderSide: BorderSide.none,
      ),
      enabledBorder: const OutlineInputBorder(
        borderRadius: AppRadius.input,
        borderSide: BorderSide(color: AppColors.divider),
      ),
      focusedBorder: const OutlineInputBorder(
        borderRadius: AppRadius.input,
        borderSide: BorderSide(color: AppColors.brand, width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.base,
        vertical: AppSpacing.md,
      ),
      hintStyle: AppTextStyles.bodyMedium.copyWith(
        color: AppColors.onSurfaceMuted,
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: AppRadius.snackbar),
      backgroundColor: AppColors.onSurface,
      contentTextStyle: AppTextStyles.bodySmall.copyWith(color: Colors.white),
    ),
    dividerTheme: const DividerThemeData(
      color: AppColors.divider,
      thickness: 1,
      space: 1,
    ),
    chipTheme: ChipThemeData(
      backgroundColor: AppColors.surfacePressed,
      selectedColor: AppColors.accentMuted,
      labelStyle: AppTextStyles.label,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      shape: RoundedRectangleBorder(borderRadius: AppRadius.chip),
    ),
  );
}

/// Returns a fully configured [ThemeData] for dark mode.
ThemeData buildDarkTheme() {
  const scheme = ColorScheme.dark(
    primary: _darkBrand,
    onPrimary: Colors.black,
    primaryContainer: AppColors.accentMutedDark,
    onPrimaryContainer: Color(0xEBFF5C5C), // _darkBrand with alpha 0.92
    secondary: AppColors.info,
    onSecondary: Colors.black,
    surface: AppColors.surfaceDark,
    onSurface: AppColors.onSurfaceDark,
    surfaceContainerHighest: AppColors.surfaceDarkPressed,
    error: AppColors.error,
    onError: Colors.white,
    outline: AppColors.dividerDark,
    outlineVariant: AppColors.dividerDark,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: AppColors.surfaceDark,
    fontFamily: 'DM Sans',
    textTheme: TextTheme(
      displayLarge: AppTextStyles.heroHeadline.copyWith(
        color: AppColors.onSurfaceDark,
      ),
      headlineMedium: AppTextStyles.sectionHeadline.copyWith(
        color: AppColors.onSurfaceDark,
      ),
      titleMedium: AppTextStyles.feedHeadline.copyWith(
        color: AppColors.onSurfaceDark,
      ),
      bodyLarge: AppTextStyles.bodyLarge.copyWith(
        color: AppColors.onSurfaceDark,
      ),
      bodyMedium: AppTextStyles.bodyMedium.copyWith(
        color: AppColors.onSurfaceDark,
      ),
      bodySmall: AppTextStyles.bodySmall.copyWith(
        color: AppColors.onSurfaceDarkSecondary,
      ),
      labelLarge: AppTextStyles.labelLarge.copyWith(
        color: AppColors.onSurfaceDark,
      ),
      labelMedium: AppTextStyles.label.copyWith(
        color: AppColors.onSurfaceDark,
      ),
      labelSmall: AppTextStyles.overline,
    ),
    cardTheme: CardThemeData(
      color: AppColors.surfaceDarkRaised,
      elevation: AppElevation.none,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.card,
        side: const BorderSide(color: AppColors.dividerDark, width: 0.5),
      ),
      margin: EdgeInsets.zero,
    ),
    appBarTheme: AppBarTheme(
      centerTitle: false,
      elevation: 0,
      scrolledUnderElevation: AppElevation.xs,
      backgroundColor: AppColors.surfaceDark,
      foregroundColor: AppColors.onSurfaceDark,
      titleTextStyle: AppTextStyles.sectionHeadline.copyWith(
        color: AppColors.onSurfaceDark,
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: AppColors.surfaceDarkRaised,
      indicatorColor: AppColors.accentMutedDark,
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return AppTextStyles.label.copyWith(
          color: selected ? _darkBrand : AppColors.onSurfaceDarkMuted,
        );
      }),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return IconThemeData(
          color: selected ? _darkBrand : AppColors.onSurfaceDarkMuted,
          size: 24,
        );
      }),
      height: AppTouchTarget.bottomNavItem,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: _darkBrand,
        foregroundColor: Colors.white,
        minimumSize: const Size(0, AppTouchTarget.buttonHeight),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.base),
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.button),
        textStyle: AppTextStyles.labelLarge,
        elevation: 0,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.onSurfaceDark,
        minimumSize: const Size(0, AppTouchTarget.buttonHeight),
        side: const BorderSide(color: AppColors.dividerDark),
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.button),
        textStyle: AppTextStyles.labelLarge,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.base),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: _darkBrand,
        minimumSize: const Size(0, AppTouchTarget.min),
        textStyle: AppTextStyles.labelLarge,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surfaceDarkHighest,
      border: const OutlineInputBorder(
        borderRadius: AppRadius.input,
        borderSide: BorderSide.none,
      ),
      enabledBorder: const OutlineInputBorder(
        borderRadius: AppRadius.input,
        borderSide: BorderSide(color: AppColors.dividerDark),
      ),
      focusedBorder: const OutlineInputBorder(
        borderRadius: AppRadius.input,
        borderSide: BorderSide(color: _darkBrand, width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.base,
        vertical: AppSpacing.md,
      ),
      hintStyle: AppTextStyles.bodyMedium.copyWith(
        color: AppColors.onSurfaceDarkMuted,
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: AppRadius.snackbar),
      backgroundColor: AppColors.surfaceDarkPressed,
      contentTextStyle: AppTextStyles.bodySmall.copyWith(
        color: AppColors.onSurfaceDark,
      ),
    ),
    dividerTheme: const DividerThemeData(
      color: AppColors.dividerDark,
      thickness: 1,
      space: 1,
    ),
    chipTheme: ChipThemeData(
      backgroundColor: AppColors.surfaceDarkPressed,
      selectedColor: AppColors.accentMutedDark,
      labelStyle: AppTextStyles.label,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      shape: RoundedRectangleBorder(borderRadius: AppRadius.chip),
    ),
  );
}
