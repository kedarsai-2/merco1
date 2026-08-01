// Allow-lists for feed personalization filters, kept in sync with:
//   - languages: apps/flutter_user/lib/l10n/l10n.dart (AppL10n.supportedLocales)
//     and regions.language_code (content-service migration 001)
//   - interests: apps/flutter_user/lib/features/onboarding/pages/interests_selection_page.dart,
//     matched against categories.slug (content-service migration 001)
// Mirrors services/user-service/src/modules/users/personalization.constants.ts —
// duplicated per-service rather than shared, matching this repo's existing
// per-service convention (see MigrationService, which is likewise duplicated).

export const SUPPORTED_LANGUAGE_CODES = ['en', 'hi', 'te', 'ta', 'kn', 'ml', 'mr', 'bn', 'gu'] as const;

export const SUPPORTED_INTERESTS = [
  'politics',
  'sports',
  'entertainment',
  'technology',
  'business',
  'health',
  'education',
  'science',
  'environment',
  'lifestyle',
  'crime',
  'weather'
] as const;
