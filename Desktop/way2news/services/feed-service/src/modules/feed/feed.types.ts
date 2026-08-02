// ─── Why This Story ───────────────────────────────────────────────────────────

/**
 * The single strongest reason this article surfaced. Derived ONLY from the
 * approved feed signals (breaking/featured/location/topic/language/trending).
 * Never exposes raw scores, weights, or user identifiers.
 */
export type FeedReasonCode =
  | 'BREAKING_NEWS'
  | 'SELECTED_LOCALITY'
  | 'SELECTED_MANDAL'
  | 'SELECTED_DISTRICT'
  | 'SELECTED_STATE'
  | 'FOLLOWED_TOPIC'
  | 'CHOSEN_LANGUAGE'
  | 'TRENDING_LOCALLY'
  | 'TRENDING'
  | 'EDITORIALLY_FEATURED'
  | 'GENERAL_FEED';

export type FeedReasonAction = 'CHANGE_LOCATION' | 'MANAGE_TOPICS' | 'SHOW_FEWER';

export type FeedReason = {
  reasonCode: FeedReasonCode;
  /** Externally-visible values only (e.g. a locality name the user typed). Never private user data. */
  displayParameters: Record<string, string>;
  availableActions: FeedReasonAction[];
};

export type FeedArticle = {
  id: string;
  title: string;
  slug: string;
  excerpt: string | null;
  status: string;
  breaking: boolean;
  featured: boolean;
  regionId: string;
  categoryId: string;
  publishedAt: string | null;
  createdAt: string;
  recommendationScore: number;
  isLiked: boolean;
  /** From articles.verification_state (migration 015). Defaults UNVERIFIED. */
  verificationState?: string;
  /** From articles.is_developing (migration 015). */
  isDeveloping?: boolean;
  /** ALWAYS present — worst case GENERAL_FEED. */
  feedReason: FeedReason;
};

export type FeedPage = {
  articles: FeedArticle[];
  nextCursor: string | null;
};

export type RecordReadPayload = {
  userId: string;
  articleId: string;
  readDurationSeconds: number;
};
