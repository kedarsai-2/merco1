// Allow-lists for onboarding personalization fields, kept in sync with the
// options actually presented by the Flutter client:
//   - languages: apps/flutter_user/lib/l10n/l10n.dart (AppL10n.supportedLocales)
//   - interests: apps/flutter_user/lib/features/onboarding/pages/interests_selection_page.dart
// district/state are validated as free-text (see 007_add_location_to_users.sql —
// there is no canonical districts/states reference table in this database yet).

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
