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
