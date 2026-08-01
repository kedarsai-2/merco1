// Allow-lists for feed personalization filters. Mirrors
// services/content-service/src/modules/articles/personalization.constants.ts and
// services/user-service/src/modules/users/personalization.constants.ts —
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

/**
 * `personalized` (default) applies the caller's saved filters as ranking
 * boosts; `district`/`state`/`category`/`video` narrow to one dimension via
 * regionId/state/categoryId/media type; `followed` restricts to the
 * caller's own interests (requires auth). Trending/breaking are separate,
 * non-personalized public routes — see FeedController.
 */
export const FEED_TYPES = ['personalized', 'district', 'state', 'category', 'followed', 'video'] as const;

