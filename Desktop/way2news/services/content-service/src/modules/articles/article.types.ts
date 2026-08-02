export type ArticleStatus =
  | 'draft'
  | 'pending_review'
  | 'changes_requested'
  | 'scheduled'
  | 'published'
  | 'unpublished'
  | 'rejected'
  | 'archived';

export type ArticleRecord = {
  id: string;
  title: string;
  slug: string;
  excerpt: string | null;
  content: string;
  authorId: string;
  publisherId: string;
  regionId: string;
  categoryId: string;
  status: ArticleStatus;
  breaking: boolean;
  featured: boolean;
  publishedAt: string | null;
  scheduledPublishAt: string | null;
  assignedEditorId: string | null;
  rejectedReason: string | null;
  changesRequestedReason: string | null;
  correctionCount: number;
  createdAt: string;
  updatedAt: string;
  isLiked?: boolean;
  /** Populated only when the caller requests ?includeTrust=true on GET /articles/:id. */
  trustData?: TrustData;
  /** Populated only when the caller requests ?includeImpact=true on GET /articles/:id. */
  localImpacts?: LocalImpact[];
};

// ─── Trust Card ───────────────────────────────────────────────────────────────

/**
 * Editorial verification state. NEVER inferred from data (a URL does not imply
 * VERIFIED). Only an authorized editor may change it, and every change is
 * audited. Defaults to UNVERIFIED.
 */
export type VerificationState =
  | 'VERIFIED_SOURCE'
  | 'OFFICIAL_SOURCE'
  | 'PARTNER_SOURCE'
  | 'COMMUNITY_REPORT'
  | 'DEVELOPING'
  | 'DISPUTED'
  | 'UNVERIFIED';

export const VERIFICATION_STATES: VerificationState[] = [
  'VERIFIED_SOURCE',
  'OFFICIAL_SOURCE',
  'PARTNER_SOURCE',
  'COMMUNITY_REPORT',
  'DEVELOPING',
  'DISPUTED',
  'UNVERIFIED',
];

export type SourceLink = {
  id: string;
  url: string;
  label: string | null;
  isPrimary: boolean;
  sortOrder: number;
};

export type PublisherInfo = {
  id: string;
  name: string;
  logoUrl: string | null;
  sourceType: string;
  websiteUrl: string | null;
};

export type TrustData = {
  publisher: PublisherInfo | null;
  verificationState: VerificationState;
  isDeveloping: boolean;
  isSponsored: boolean;
  sponsorDisclosure: string | null;
  sourceLinks: SourceLink[];
  correctionCount: number;
  verificationChangedAt: string | null;
};

// ─── Local Impact ─────────────────────────────────────────────────────────────

export type ImpactType =
  | 'SERVICE_INTERRUPTION'
  | 'ROAD_CLOSURE'
  | 'WEATHER_ALERT'
  | 'DEADLINE'
  | 'EXAM_SCHEDULE'
  | 'SCHOOL_UPDATE'
  | 'TRANSPORT_CHANGE'
  | 'GOVERNMENT_SERVICE'
  | 'PUBLIC_SAFETY'
  | 'EVENT'
  | 'OTHER';

export const IMPACT_TYPES: ImpactType[] = [
  'SERVICE_INTERRUPTION',
  'ROAD_CLOSURE',
  'WEATHER_ALERT',
  'DEADLINE',
  'EXAM_SCHEDULE',
  'SCHOOL_UPDATE',
  'TRANSPORT_CHANGE',
  'GOVERNMENT_SERVICE',
  'PUBLIC_SAFETY',
  'EVENT',
  'OTHER',
];

export type ImpactStatus = 'ANNOUNCED' | 'CONFIRMED' | 'CHANGED' | 'CANCELLED' | 'EXPIRED';

export const IMPACT_STATUSES: ImpactStatus[] = [
  'ANNOUNCED',
  'CONFIRMED',
  'CHANGED',
  'CANCELLED',
  'EXPIRED',
];

export type ImpactLocation = {
  stateId: string | null;
  districtId: string | null;
  mandalId: string | null;
  localityId: string | null;
  locationLabel: string;
};

export type LocalImpact = {
  id: string;
  impactType: ImpactType;
  status: ImpactStatus;
  title: string;
  whoIsAffected: string | null;
  effectiveAt: string | null;
  deadlineAt: string | null;
  expiresAt: string | null;
  officialUrl: string | null;
  officialPhone: string | null;
  officialContactName: string | null;
  verifiedAt: string;
  locations: ImpactLocation[];
};

export type CreateArticlePayload = {
  title: string;
  excerpt?: string;
  content: string;
  authorId: string;
  publisherId: string;
  regionId: string;
  categoryId: string;
  breaking?: boolean;
  featured?: boolean;
};

export type UpdateArticlePayload = Partial<
  Pick<
    CreateArticlePayload,
    'title' | 'excerpt' | 'content' | 'regionId' | 'categoryId' | 'breaking' | 'featured'
  >
>;

export type EditorialLogRecord = {
  id: string;
  articleId: string;
  actorId: string;
  action: string;
  fromStatus: string | null;
  toStatus: string | null;
  reason: string | null;
  metadata: Record<string, unknown>;
  createdAt: string;
};

export type CorrectionRecord = {
  id: string;
  articleId: string;
  editorId: string;
  summary: string;
  correctionType: 'factual' | 'typo' | 'update' | 'retraction';
  previousTitle: string | null;
  previousExcerpt: string | null;
  previousContent: string | null;
  correctedAt: string;
};

// Valid transitions enforced in the service layer
export const ALLOWED_TRANSITIONS: Record<ArticleStatus, ArticleStatus[]> = {
  draft:              ['pending_review'],
  pending_review:     ['published', 'scheduled', 'rejected', 'changes_requested'],
  changes_requested:  ['pending_review'],
  scheduled:          ['published', 'pending_review'],
  published:          ['unpublished', 'archived'],
  unpublished:        ['pending_review', 'archived'],
  rejected:           [],
  archived:           [],
};
