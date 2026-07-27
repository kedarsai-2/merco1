import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'app_text_styles.dart';
import '../design_system/design_tokens.dart';

ThemeData buildLightTheme() => _buildTheme(
      brightness: Brightness.light,
      colors: AppThemeColors.light,
      scheme: const ColorScheme.light(
        primary: AppColors.primary,
        onPrimary: AppColors.onPrimary,
        primaryContainer: AppColors.primaryContainer,
        onPrimaryContainer: AppColors.primaryPressed,
        secondary: AppColors.brandForeground,
        onSecondary: AppColors.onPrimary,
        secondaryContainer: AppColors.primaryContainer,
        onSecondaryContainer: AppColors.primaryPressed,
        tertiary: AppColors.accent,
        onTertiary: AppColors.textPrimary,
        tertiaryContainer: AppColors.accentContainer,
        onTertiaryContainer: AppColors.textPrimary,
        surface: AppColors.surface,
        onSurface: AppColors.textPrimary,
        surfaceContainerHighest: AppColors.surfaceSubtle,
        error: AppColors.error,
        onError: AppColors.onPrimary,
        outline: AppColors.divider,
        outlineVariant: AppColors.divider,
      ),
    );

ThemeData buildDarkTheme() => _buildTheme(
      brightness: Brightness.dark,
      colors: AppThemeColors.dark,
      scheme: const ColorScheme.dark(
        primary: AppColors.primaryDark,
        onPrimary: AppColors.onPrimaryDark,
        primaryContainer: AppColors.primaryContainerDark,
        onPrimaryContainer: AppColors.textPrimaryDark,
        secondary: AppColors.brandForegroundDark,
        onSecondary: AppColors.onPrimaryDark,
        secondaryContainer: AppColors.surfaceElevatedDark,
        onSecondaryContainer: AppColors.textPrimaryDark,
        tertiary: AppColors.accentDark,
        onTertiary: AppColors.onPrimaryDark,
        tertiaryContainer: AppColors.accentContainerDark,
        onTertiaryContainer: AppColors.textPrimaryDark,
        surface: AppColors.surfaceDark,
        onSurface: AppColors.textPrimaryDark,
        surfaceContainerHighest: AppColors.surfaceElevatedDark,
        error: AppColors.errorDark,
        onError: AppColors.onPrimaryDark,
        outline: AppColors.dividerDark,
        outlineVariant: AppColors.dividerDark,
      ),
    );

ThemeData _buildTheme({
  required Brightness brightness,
  required AppThemeColors colors,
  required ColorScheme scheme,
}) {
  final isDark = brightness == Brightness.dark;
  final textTheme = _textTheme(colors);

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    brightness: brightness,
    scaffoldBackgroundColor: colors.background,
    fontFamily: AppTypography.latinFontFamily,
    fontFamilyFallback: AppTypography.fontFallback,
    textTheme: textTheme,
    extensions: <ThemeExtension<dynamic>>[colors],
    cardTheme: CardThemeData(
      color: colors.surface,
      elevation: isDark ? AppElevation.none : AppElevation.xs,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.card,
        side: BorderSide(color: colors.divider, width: 0.5),
      ),
      margin: EdgeInsets.zero,
    ),
    appBarTheme: AppBarTheme(
      centerTitle: false,
      elevation: 0,
      scrolledUnderElevation: AppElevation.xs,
      backgroundColor: colors.background,
      foregroundColor: colors.textPrimary,
      surfaceTintColor: Colors.transparent,
      titleTextStyle: AppTypography.screenTitle.copyWith(
        color: colors.textPrimary,
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: colors.surface,
      indicatorColor: colors.primaryContainer,
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return AppTextStyles.label.copyWith(
          color: selected ? colors.primary : colors.textMuted,
        );
      }),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return IconThemeData(
          color: selected ? colors.primary : colors.textMuted,
          size: 24,
        );
      }),
      height: AppTouchTarget.bottomNavItem,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: colors.primary,
        foregroundColor: scheme.onPrimary,
        disabledBackgroundColor: colors.textMuted.withValues(alpha: 0.25),
        disabledForegroundColor: colors.textMuted,
        minimumSize: const Size(0, AppTouchTarget.buttonHeight),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.base),
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.button),
        textStyle: AppTypography.button,
        elevation: 0,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: colors.primary,
        minimumSize: const Size(0, AppTouchTarget.buttonHeight),
        side: BorderSide(color: colors.divider),
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.button),
        textStyle: AppTypography.button,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.base),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: colors.primary,
        minimumSize: const Size(0, AppTouchTarget.min),
        textStyle: AppTypography.button,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: colors.surfaceSubtle,
      border: const OutlineInputBorder(
        borderRadius: AppRadius.input,
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: AppRadius.input,
        borderSide: BorderSide(color: colors.divider),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: AppRadius.input,
        borderSide: BorderSide(color: colors.primary, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: AppRadius.input,
        borderSide: BorderSide(color: colors.error, width: 1.5),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: AppRadius.input,
        borderSide: BorderSide(color: colors.error, width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.base,
        vertical: AppSpacing.md,
      ),
      hintStyle: AppTypography.body.copyWith(color: colors.textMuted),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: AppRadius.snackbar),
      backgroundColor: isDark ? colors.surfaceElevated : colors.brandForeground,
      elevation: AppElevation.md,
      insetPadding: const EdgeInsets.fromLTRB(
        AppSpacing.base,
        AppSpacing.sm,
        AppSpacing.base,
        AppSpacing.base,
      ),
      contentTextStyle: AppTypography.bodySmall.copyWith(
        color: AppColors.onPrimary,
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: colors.surfaceElevated,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: AppRadius.dialog),
      titleTextStyle: AppTypography.sectionTitle.copyWith(
        color: colors.textPrimary,
      ),
      contentTextStyle: AppTypography.body.copyWith(
        color: colors.textSecondary,
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: colors.surfaceElevated,
      modalBackgroundColor: colors.surfaceElevated,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: AppRadius.bottomSheet,
      ),
      dragHandleColor: colors.divider,
      showDragHandle: true,
    ),
    dividerTheme: DividerThemeData(
      color: colors.divider,
      thickness: 1,
      space: 1,
    ),
    chipTheme: ChipThemeData(
      backgroundColor: colors.surfaceSubtle,
      selectedColor: colors.primaryContainer,
      labelStyle: AppTextStyles.label.copyWith(color: colors.textPrimary),
      secondaryLabelStyle:
          AppTextStyles.label.copyWith(color: colors.textPrimary),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      shape: RoundedRectangleBorder(borderRadius: AppRadius.chip),
    ),
    iconTheme: IconThemeData(color: colors.textSecondary),
    progressIndicatorTheme: ProgressIndicatorThemeData(color: colors.primary),
  );
}

TextTheme _textTheme(AppThemeColors colors) {
  return TextTheme(
    displayLarge: AppTypography.display.copyWith(color: colors.textPrimary),
    headlineLarge:
        AppTypography.storyHeadline.copyWith(color: colors.textPrimary),
    headlineMedium:
        AppTypography.screenTitle.copyWith(color: colors.textPrimary),
    headlineSmall:
        AppTypography.sectionTitle.copyWith(color: colors.textPrimary),
    titleLarge: AppTypography.screenTitle.copyWith(color: colors.textPrimary),
    titleMedium: AppTypography.sectionTitle.copyWith(color: colors.textPrimary),
    titleSmall: AppTypography.bodySmall.copyWith(color: colors.textPrimary),
    bodyLarge: AppTypography.storySummary.copyWith(color: colors.textSecondary),
    bodyMedium: AppTypography.body.copyWith(color: colors.textPrimary),
    bodySmall: AppTypography.bodySmall.copyWith(color: colors.textSecondary),
    labelLarge: AppTypography.button.copyWith(color: colors.textPrimary),
    labelMedium: AppTextStyles.label.copyWith(color: colors.textPrimary),
    labelSmall: AppTypography.metadata.copyWith(color: colors.textMuted),
  );
}
