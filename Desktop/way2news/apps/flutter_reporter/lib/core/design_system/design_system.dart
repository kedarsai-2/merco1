/// NexVaani Reporter Design System — barrel export.
library design_system;

export '../theme/app_theme.dart';

import 'package:flutter/material.dart';

abstract final class AppSpacing {
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 12.0;
  static const double base = 16.0;
  static const double lg = 20.0;
  static const double xl = 24.0;
  static const double xxl = 32.0;

  static const EdgeInsets pagePadding = EdgeInsets.all(base);
}

abstract final class AppRadius {
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 12.0;
  static const double lg = 16.0;
  static const double xl = 24.0;
  static const double full = 9999.0;
}

abstract final class AppTextStyles {
  static const TextStyle bodySmall = TextStyle(fontSize: 12.0, height: 1.5);
  static const TextStyle bodyMedium = TextStyle(fontSize: 14.0, height: 1.5);
  static const TextStyle bodyLarge = TextStyle(fontSize: 16.0, height: 1.6);
  static const TextStyle labelSmall = TextStyle(fontSize: 11.0, fontWeight: FontWeight.w500);
  static const TextStyle labelMedium = TextStyle(fontSize: 12.0, fontWeight: FontWeight.w500);
  static const TextStyle titleMedium = TextStyle(fontSize: 16.0, fontWeight: FontWeight.w600);
  static const TextStyle titleLarge = TextStyle(fontSize: 20.0, fontWeight: FontWeight.w700);
}
