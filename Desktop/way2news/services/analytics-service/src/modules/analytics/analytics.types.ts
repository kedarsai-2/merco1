export type AnalyticsEventType =
  | 'user.read_article'
  | 'notification.sent'
  | 'notification.article_published_processed';

export type AnalyticsEventRecord = {
  id: string;
  eventType: AnalyticsEventType;
  userId: string | null;
  articleId: string | null;
  payload: Record<string, unknown>;
  occurredAt: string;
  createdAt: string;
};

export type DashboardMetrics = {
  totalReads24h: number;
  uniqueReaders24h: number;
  avgReadDurationSeconds24h: number;
  notificationsSent24h: number;
};
