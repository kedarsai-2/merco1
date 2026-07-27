import 'package:flutter/material.dart';

/// Spacing, radius, elevation, shadows, and touch-target tokens.
abstract final class AppSpacing {
  AppSpacing._();

  static const double none = 0;
  static const double xxs = 4;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double base = 16;
  static const double lg = 20;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 40;
  static const double huge = 40;
  static const double massive = 40;
  static const double giant = 40;
  static const double colossal = 40;

  static const EdgeInsets pagePadding = EdgeInsets.symmetric(
    horizontal: base,
    vertical: lg,
  );
  static const EdgeInsets cardPadding = EdgeInsets.all(base);
  static const EdgeInsets listItemPadding = EdgeInsets.symmetric(
    horizontal: base,
    vertical: md,
  );
  static const double cardGap = md;
}

abstract final class AppRadius {
  AppRadius._();

  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double base = 16;
  static const double lg = 16;
  static const double xl = 24;
  static const double full = 999;

  static const BorderRadius button = BorderRadius.all(Radius.circular(md));
  static const BorderRadius card = BorderRadius.all(Radius.circular(base));
  static const BorderRadius chip = BorderRadius.all(Radius.circular(md));
  static const BorderRadius input = BorderRadius.all(Radius.circular(md));
  static const BorderRadius bottomSheet = BorderRadius.only(
    topLeft: Radius.circular(xl),
    topRight: Radius.circular(xl),
  );
  static const BorderRadius dialog = BorderRadius.all(Radius.circular(xl));
  static const BorderRadius snackbar = BorderRadius.all(Radius.circular(md));
}

abstract final class AppElevation {
  AppElevation._();

  static const double none = 0;
  static const double xs = 1;
  static const double sm = 2;
  static const double base = 4;
  static const double md = 8;
  static const double lg = 16;
}

abstract final class AppTouchTarget {
  AppTouchTarget._();

  static const double min = 48;
  static const double buttonHeight = 48;
  static const double inputHeight = 48;
  static const double iconButton = 48;
  static const double bottomNavItem = 56;
  static const double categoryTab = 52;
}

abstract final class AppDurations {
  AppDurations._();

  static const Duration instant = Duration.zero;
  static const Duration micro = Duration(milliseconds: 180);
  static const Duration fast = Duration(milliseconds: 180);
  static const Duration base = Duration(milliseconds: 220);
  static const Duration page = Duration(milliseconds: 250);
  static const Duration slow = Duration(milliseconds: 250);
  static const Duration shimmer = Duration(milliseconds: 1500);
  static const Duration banner = Duration(milliseconds: 220);
}
