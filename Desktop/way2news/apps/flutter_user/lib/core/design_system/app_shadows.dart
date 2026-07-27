import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import 'design_tokens.dart';

/// Elevation shadows for cards, sheets, and floating elements.
abstract final class AppShadows {
  AppShadows._();

  static List<BoxShadow> card(Brightness brightness) =>
      brightness == Brightness.dark ? _cardDark : _cardLight;

  static List<BoxShadow> elevated(Brightness brightness) =>
      brightness == Brightness.dark ? _elevatedDark : _elevatedLight;

  static List<BoxShadow> floating(Brightness brightness) =>
      brightness == Brightness.dark ? _floatingDark : _floatingLight;

  static const _cardLight = [
    BoxShadow(
      color: Color(0x0A000000),
      blurRadius: 4,
      offset: Offset(0, 1),
    ),
  ];

  static const _cardDark = [
    BoxShadow(
      color: Color(0x40000000),
      blurRadius: 8,
      offset: Offset(0, 2),
    ),
  ];

  static const _elevatedLight = [
    BoxShadow(
      color: Color(0x0F000000),
      blurRadius: 12,
      offset: Offset(0, 4),
    ),
    BoxShadow(
      color: Color(0x0A000000),
      blurRadius: 4,
      offset: Offset(0, 1),
    ),
  ];

  static const _elevatedDark = [
    BoxShadow(
      color: Color(0x50000000),
      blurRadius: 16,
      offset: Offset(0, 4),
    ),
  ];

  static const _floatingLight = [
    BoxShadow(
      color: Color(0x1A000000),
      blurRadius: 24,
      offset: Offset(0, 8),
    ),
  ];

  static const _floatingDark = [
    BoxShadow(
      color: Color(0x60000000),
      blurRadius: 32,
      offset: Offset(0, 8),
    ),
  ];

  static BoxDecoration cardDecoration(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return BoxDecoration(
      color: brightness == Brightness.dark
          ? AppColors.surfaceDarkRaised
          : AppColors.surfaceRaised,
      borderRadius: AppRadius.card,
      boxShadow: card(brightness),
      border: Border.all(
        color: brightness == Brightness.dark
            ? AppColors.dividerDark
            : AppColors.divider,
        width: 0.5,
      ),
    );
  }
}
