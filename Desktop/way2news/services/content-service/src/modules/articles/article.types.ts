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
