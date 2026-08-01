export type NotificationChannel = 'push' | 'email' | 'sms';
export type NotificationStatus = 'pending' | 'sent' | 'failed' | 'retired';

export type NotificationRecord = {
  id: string;
  userId: string;
  articleId: string | null;
  title: string;
  message: string;
  channel: NotificationChannel;
  status: NotificationStatus;
  retryCount: number;
  lastError: string | null;
  isRead: boolean;
  readAt: string | null;
  createdAt: string;
  sentAt: string | null;
  idempotencyKey: string | null;
};

export type CreateNotificationPayload = {
  userId: string;
  articleId?: string;
  title: string;
  message: string;
  channel: NotificationChannel;
  /** When set, a duplicate notification with the same key is silently skipped. */
  idempotencyKey?: string;
};
