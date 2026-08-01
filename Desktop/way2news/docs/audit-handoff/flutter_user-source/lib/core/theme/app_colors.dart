import 'package:flutter/material.dart';

/// Way2News color palette — true-black dark surfaces, vibrant Way2News red
/// brand accents, electric blue for interactive controls, and bright yellow
/// for unread counters (matching the production app's identity).
abstract final class AppColors {
  AppColors._();

  // ── Brand / Accent (Way2News Red) ────────────────────────────────────────
  /// Primary brand color — Way2News vibrant red.
  static const Color brand = Color(0xFFC62828);

  /// Pressed/hovered state of brand.
  static const Color brandHover = Color(0xFF8E0000);

  /// Tinted background using brand — red 50.
  static const Color brandLight = Color(0xFFFFEBEE);

  /// Darker text-on-light variant — red 900.
  static const Color brandDark = Color(0xFF7F0000);

  /// Selected-chip/nav-indicator background — red 100.
  static const Color accentMuted = Color(0xFFFFCDD2);

  /// Selected-chip/nav-indicator background in dark mode — deep maroon.
  static const Color accentMutedDark = Color(0xFF3A0A0A);

  /// Text/icon color on top of `brand` — pure white for AA contrast.
  static const Color onPrimary = Color(0xFFFFFFFF);

  // ── Secondary Accent (Way2News Blue) ────────────────────────────────────
  /// Bright interactive blue — used for "+" actions, toggle ON states,
  /// and select highlights (matches the production reference).
  static const Color brandBlue = Color(0xFF2196F3);

  /// Pressed state of brand blue.
  static const Color brandBlueHover = Color(0xFF1976D2);

  /// Light tint of brand blue for backgrounds.
  static const Color brandBlueLight = Color(0xFFE3F2FD);

  /// Dark-mode variant of brand blue tint.
  static const Color brandBlueLightDark = Color(0xFF0D2A40);

  // ── Highlight (Way2News Yellow) ─────────────────────────────────────────
  /// Used for unread badges and notification counters.
  static const Color highlightYellow = Color(0xFFFFC107);

  /// Slightly muted yellow for text on light surfaces.
  static const Color highlightYellowDark = Color(0xFFFFA000);

  // ── Semantic ────────────────────────────────────────────────────────────
  static const Color success = Color(0xFF15803D);
  static const Color successLight = Color(0xFFF0FDF4);
  static const Color warning = Color(0xFF92400E);
  static const Color warningLight = Color(0xFFFFFBEB);
  static const Color warningDark = Color(0xFF92400E);
  // MEDIUM FIX: error was the same red as brand (#E53935), making destructive
  // "Delete" / "Sign Out" actions visually indistinguishable from primary
  // CTAs. Use a deeper, distinct destructive red (Material 3 error token).
  static const Color error = Color(0xFFB3261E);
  static const Color errorLight = Color(0xFFFEF2F2);
  static const Color info = Color(0xFF2196F3);
  static const Color infoLight = Color(0xFFE3F2FD);

  /// Breaking-news / live-banner red — brighter than `brand`.
  static const Color danger = Color(0xFFB71C1C);

  // ── Surface Light ───────────────────────────────────────────────────────
  static const Color surface = Color(0xFFFAFAFA);
  static const Color surfaceRaised = Color(0xFFFFFFFF);
  static const Color surfacePressed = Color(0xFFF5F5F5);
  static const Color surfaceVariant = Color(0xFFF5F5F5);
  static const Color surfaceHighest = Color(0xFFFFFFFF);

  static const Color onSurface = Color(0xFF1A1A1A);
  static const Color onSurfaceSecondary = Color(0xFF4A4A4A);
  static const Color onSurfaceMuted = Color(0xFF616161);
  static const Color onSurfaceTertiary = Color(0xFF616161);

  static const Color divider = Color(0xFFEEEEEE);
  static const Color dividerStrong = Color(0xFFE0E0E0);

  // ── Surface Dark (true black) ──────────────────────────────────────────
  static const Color surfaceDark = Color(0xFF000000);
  static const Color surfaceDarkRaised = Color(0xFF0A0A0A);
  static const Color surfaceDarkVariant = Color(0xFF141414);
  static const Color surfaceDarkHighest = Color(0xFF1C1C1C);
  static const Color surfaceDarkPressed = Color(0xFF262626);

  static const Color onSurfaceDark = Color(0xFFFFFFFF);
  static const Color onSurfaceDarkSecondary = Color(0xFFB3B3B3);
  static const Color onSurfaceDarkMuted = Color(0xFF808080);

  static const Color dividerDark = Color(0xFF1F1F1F);

  // ── Category Colours (Way2News palette) ────────────────────────────────
  /// Maps visible category accents on the production reference.
  /// Shopping/For You uses brand blue, Politics uses red, Sports uses
  /// orange, Crime/Breaking uses deep red, etc.
  static const Color catPolitics = Color(0xFFC62828);
  static const Color catSports = Color(0xFFC45100);
  static const Color catTechnology = Color(0xFF0B65C2);
  static const Color catEntertainment = Color(0xFF7B1FA2);
  static const Color catBusiness = Color(0xFF7A5700);
  static const Color catEducation = Color(0xFF00838F);
  static const Color catHealth = Color(0xFF00695C);
  static const Color catCrime = Color(0xFFC62828);
  static const Color catAgriculture = Color(0xFF558B2F);
  static const Color catWeather = Color(0xFF0277BD);
  static const Color catNational = Color(0xFFC62828);
  static const Color catInternational = Color(0xFF546E7A);
  static const Color catForYou = Color(0xFF0B65C2);
  static const Color catMovies = Color(0xFFE91E63);
  static const Color catLocal = Color(0xFF6D5600);

  /// Resolves a category slug to its display colour.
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

  // ── Context-aware helpers ───────────────────────────────────────────────

  static Color surfaceOf(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? surfaceDark : surface;

  static Color surfaceRaisedOf(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? surfaceDarkRaised
          : surfaceRaised;

  static Color onSurfaceOf(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? onSurfaceDark
          : onSurface;

  static Color onSurfaceSecondaryOf(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? onSurfaceDarkSecondary
          : onSurfaceSecondary;

  static Color onSurfaceMutedOf(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? onSurfaceDarkMuted
          : onSurfaceMuted;

  static Color dividerOf(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? dividerDark : divider;

  static Color brandLightOf(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? accentMutedDark
          : brandLight;

  static Color scaffoldBackgroundOf(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? surfaceDark : surface;

  // ── Outline / Input ─────────────────────────────────────────────────────
  static const Color outline = Color(0xFFE0E0E0);
  static const Color outlineDark = Color(0xFF2A2A2A);

  /// Focus outline colour — uses brand blue for visibility across themes.
  static const Color outlineFocus = Color(0xFF2196F3);

  static Color outlineOf(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? outlineDark : outline;

  // ── Toggle / Switch colours ─────────────────────────────────────────────
  /// Track colour when a switch is in the ON position — production app
  /// uses blue, not brand red, so it stands out as a control state.
  static Color switchActiveOf(BuildContext context) => brandBlue;
}
