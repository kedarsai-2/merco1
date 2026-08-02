import { FeedReason, FeedReasonAction, FeedReasonCode } from './feed.types';

/** Per-article signals used to explain why it surfaced. */
export type FeedReasonArticleSignals = {
  breaking: boolean;
  featured: boolean;
  mandalId?: string | null;
  localityId?: string | null;
};

/** The active request filters — the ONLY source of display parameters. */
export type FeedReasonParams = {
  localityId?: string;
  localityName?: string;
  mandalId?: string;
  mandalName?: string;
  district?: string;
  state?: string;
  languages?: string[];
  interests?: string[];
  feedType: string;
};

/**
 * Computes the single strongest reason an article appeared, in strict priority
 * order. Display parameters are drawn EXCLUSIVELY from the request params — never
 * from stored user rows, scores, or ranking weights. This keeps the explanation
 * honest and private.
 */
export function computeFeedReason(
  article: FeedReasonArticleSignals,
  params: FeedReasonParams,
): FeedReason {
  const build = (
    reasonCode: FeedReasonCode,
    displayParameters: Record<string, string>,
    availableActions: FeedReasonAction[],
  ): FeedReason => ({ reasonCode, displayParameters, availableActions });

  // 1. Breaking overrides everything — public-importance content, no adjustment.
  if (article.breaking) {
    return build('BREAKING_NEWS', {}, []);
  }

  // 2. Locality match (most specific location signal).
  if (params.localityId && article.localityId && params.localityId === article.localityId) {
    const dp: Record<string, string> = params.localityName ? { localityName: params.localityName } : {};
    return build('SELECTED_LOCALITY', dp, ['CHANGE_LOCATION', 'SHOW_FEWER']);
  }

  // 3. Mandal match.
  if (params.mandalId && article.mandalId && params.mandalId === article.mandalId) {
    const dp: Record<string, string> = params.mandalName ? { mandalName: params.mandalName } : {};
    return build('SELECTED_MANDAL', dp, ['CHANGE_LOCATION', 'SHOW_FEWER']);
  }

  // 4. District filter active.
  if (params.district) {
    return build('SELECTED_DISTRICT', { districtName: params.district }, ['CHANGE_LOCATION', 'SHOW_FEWER']);
  }

  // 5. State filter active.
  if (params.state) {
    return build('SELECTED_STATE', { stateName: params.state }, ['CHANGE_LOCATION', 'SHOW_FEWER']);
  }

  // 6. Followed topic / interest filter active.
  if (params.interests && params.interests.length > 0) {
    // Surface the first followed topic as the human-readable reason.
    return build('FOLLOWED_TOPIC', { topicName: params.interests[0] }, ['MANAGE_TOPICS', 'SHOW_FEWER']);
  }

  // 7. Language filter active.
  if (params.languages && params.languages.length > 0) {
    return build('CHOSEN_LANGUAGE', { languageCode: params.languages[0] }, ['SHOW_FEWER']);
  }

  // 8. Editorially featured.
  if (article.featured) {
    return build('EDITORIALLY_FEATURED', {}, ['SHOW_FEWER']);
  }

  // 9. Trending feed.
  if (params.feedType === 'trending') {
    return build('TRENDING', {}, ['SHOW_FEWER']);
  }

  // 10. Fallback.
  return build('GENERAL_FEED', {}, ['SHOW_FEWER']);
}
