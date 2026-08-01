import 'package:flutter/material.dart';

// Theme + Design Tokens

abstract final class AppColors {
  static const brand = Color(0xFFC0392B);
  static const brandDark = Color(0xFF7B241C);
  static const surface = Color(0xFFF7F6F3);
  static const surfaceRaised = Color(0xFFFFFFFF);
  static const surfacePressed = Color(0xFFEDECE8);
  static const surfaceDark = Color(0xFF131311);
  static const surfaceDarkRaised = Color(0xFF1C1B19);
  static const surfaceDarkPressed = Color(0xFF2A2926);
  static const text = Color(0xFF1A1A18);
  static const textMuted = Color(0xFF6B6963);
  static const textDark = Color(0xFFEDECE8);
  static const textDarkMuted = Color(0xFFA8A6A0);
  static const divider = Color(0xFFE4E2DC);
  static const success = Color(0xFF1A7F37);
  static const warning = Color(0xFFD97706);
  static const danger = Color(0xFFC0392B);
  static const info = Color(0xFF2472C8);
  static const outline = Color(0xFFE4E2DC);
  static const onSurfaceMuted = Color(0xFF6B6963);

  static Color onSurfaceOf(BuildContext context) =>
      Theme.of(context).colorScheme.onSurface;
}

abstract final class Space {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const base = 16.0;
  static const lg = 20.0;
  static const xl = 24.0;
  static const xxl = 32.0;
  static const page = EdgeInsets.all(base);
}

abstract final class AppTheme {
  static ThemeData light() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppColors.surface,
      colorScheme: const ColorScheme.light(
        primary: AppColors.brand,
        onPrimary: Colors.white,
        surface: AppColors.surface,
        onSurface: AppColors.text,
        error: AppColors.danger,
      ),
      cardTheme: CardThemeData(
        color: AppColors.surfaceRaised,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.divider),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.text,
        elevation: 0,
        centerTitle: false,
      ),
    );
  }

  static ThemeData dark() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.surfaceDark,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.brand,
        onPrimary: Colors.white,
        surface: AppColors.surfaceDark,
        onSurface: AppColors.textDark,
        error: AppColors.danger,
      ),
      cardTheme: CardThemeData(
        color: AppColors.surfaceDarkRaised,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.surfaceDarkPressed),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.surfaceDark,
        foregroundColor: AppColors.textDark,
        elevation: 0,
        centerTitle: false,
      ),
    );
  }
}
