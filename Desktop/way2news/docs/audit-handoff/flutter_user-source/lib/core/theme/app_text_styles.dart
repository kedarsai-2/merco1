import 'package:flutter/material.dart';
import 'app_colors.dart';

/// Typography scale optimised for regional-language news reading.
abstract final class AppTextStyles {
  AppTextStyles._();

  static const _display = 'DM Sans';
  static const _body = 'DM Sans';
  static const _mono = 'JetBrains Mono';

  // ── Display / Headlines ────────────────────────────────────────────────
  static const heroHeadline = TextStyle(
    fontFamily: _display,
    fontSize: 28,
    fontWeight: FontWeight.w700,
    height: 34 / 28,
    letterSpacing: -0.14,
    color: AppColors.onSurface,
  );

  static const feedHeadline = TextStyle(
    fontFamily: _display,
    fontSize: 17,
    fontWeight: FontWeight.w600,
    height: 22 / 17,
    letterSpacing: -0.034,
    color: AppColors.onSurface,
  );

  static const sectionHeadline = TextStyle(
    fontFamily: _display,
    fontSize: 20,
    fontWeight: FontWeight.w700,
    height: 26 / 20,
    color: AppColors.onSurface,
  );

  // ── Body ───────────────────────────────────────────────────────────────
  static const bodyLarge = TextStyle(
    fontFamily: _body,
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 24 / 16,
    color: AppColors.onSurface,
  );

  static const bodyMedium = TextStyle(
    fontFamily: _body,
    fontSize: 15,
    fontWeight: FontWeight.w400,
    height: 22 / 15,
    color: AppColors.onSurface,
  );

  static const bodySmall = TextStyle(
    fontFamily: _body,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 20 / 14,
    color: AppColors.onSurfaceSecondary,
  );

  // ── Labels & Captions ──────────────────────────────────────────────────
  static const caption = TextStyle(
    fontFamily: _body,
    fontSize: 12,
    fontWeight: FontWeight.w400,
    height: 16 / 12,
    letterSpacing: 0.036,
    color: AppColors.onSurfaceMuted,
  );

  static const label = TextStyle(
    fontFamily: _body,
    fontSize: 11,
    fontWeight: FontWeight.w600,
    height: 14 / 11,
    letterSpacing: 0.055,
    color: AppColors.onSurface,
  );

  static const overline = TextStyle(
    fontFamily: _body,
    fontSize: 10,
    fontWeight: FontWeight.w600,
    height: 14 / 10,
    letterSpacing: 0.1,
    color: AppColors.brand,
  );

  /// Tab badge counter — used on highlight-yellow badges.
  static const badge = TextStyle(
    fontFamily: _body,
    fontSize: 10,
    fontWeight: FontWeight.w700,
    height: 1.1,
    color: AppColors.onSurface,
  );

  // ── M3 compatibility aliases ───────────────────────────────────────────
  static const displayLarge = heroHeadline;
  static const displayMedium = sectionHeadline;
  static const displaySmall = sectionHeadline;
  static const headlineLarge = heroHeadline;
  static const headlineMedium = sectionHeadline;
  static const headlineSmall = feedHeadline;
  static const titleLarge = sectionHeadline;
  static const titleMedium = feedHeadline;
  static const titleSmall = bodySmall;
  static const labelLarge = TextStyle(
    fontFamily: _body,
    fontSize: 14,
    fontWeight: FontWeight.w600,
    height: 20 / 14,
    color: AppColors.onSurface,
  );
  static const labelMedium = label;
  static const labelSmall = overline;

  static const bodyXSmall = TextStyle(
    fontFamily: _body,
    fontSize: 12,
    fontWeight: FontWeight.w400,
    height: 16 / 12,
    color: AppColors.onSurfaceMuted,
  );

  static const mono = TextStyle(
    fontFamily: _mono,
    fontSize: 13,
    fontWeight: FontWeight.w400,
    height: 18 / 13,
    color: AppColors.onSurfaceSecondary,
  );

  /// Returns script-adjusted body size for regional languages (+1 sp).
  static TextStyle regionalBody(String languageCode, TextStyle base) {
    const adjusted = {'te', 'kn'};
    if (adjusted.contains(languageCode)) {
      return base.copyWith(fontSize: (base.fontSize ?? 15) + 1);
    }
    return base;
  }
}
