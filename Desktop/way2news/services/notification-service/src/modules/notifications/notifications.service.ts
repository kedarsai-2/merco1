import {
  Inject,
  Injectable,
  Logger,
  NotFoundException,
} from '@nestjs/common';
import { EVENT_PUBLISHER } from '../events/events.constants';
import { EventPublisher } from '../events/event-publisher.interface';
import { FcmService } from '../push/fcm.service';
import { RealtimeService } from '../realtime/realtime.service';
import { CreateNotificationDto } from './dto/create-notification.dto';
import { ListNotificationsQueryDto } from './dto/list-notifications-query.dto';
import { ArticlePublishedEventDto } from './dto/article-published-event.dto';
import { NotificationsRepository } from './notifications.repository';
import { NotificationRecord } from './notification.types';

const MAX_DELIVERY_ATTEMPTS = 5;
const BASE_RETRY_DELAY_MS = 1000;
const MAX_RETRY_DELAY_MS = 30000;

@Injectable()
export class NotificationsService {
  private readonly logger = new Logger(NotificationsService.name);

  constructor(
    private readonly notificationsRepository: NotificationsRepository,
    @Inject(EVENT_PUBLISHER) private readonly eventPublisher: EventPublisher,
    private readonly realtimeService: RealtimeService,
    private readonly fcmService: FcmService,
  ) {}

  async create(payload: CreateNotificationDto): Promise<NotificationRecord> {
    const notification = await this.notificationsRepository.create(payload);
    if (!notification) {
      // Idempotency conflict — already delivered, return a sentinel
      return { id: '', userId: payload.userId, articleId: payload.articleId ?? null, title: payload.title, message: payload.message, channel: payload.channel, status: 'sent', retryCount: 0, lastError: null, isRead: false, readAt: null, createdAt: new Date().toISOString(), sentAt: new Date().toISOString(), idempotencyKey: null };
    }
    await this.deliverWithRetry(notification.id, payload.channel, {
      userId: payload.userId,
      title: payload.title,
      message: payload.message,
      articleId: payload.articleId,
    });

    return this.toSent(notification);
  }

  async list(userId: string, query: ListNotificationsQueryDto): Promise<NotificationRecord[]> {
    return this.notificationsRepository.list({ userId, ...query });
  }

  /** Throws NotFoundException for a deleted/unknown id, or one owned by another user. */
  async markAsRead(userId: string, notificationId: string): Promise<NotificationRecord> {
    const updated = await this.notificationsRepository.markAsRead(notificationId, userId);
    if (!updated) {
      throw new NotFoundException(`Notification ${notificationId} not found`);
    }
    return updated;
  }

  async markAllAsRead(userId: string): Promise<{ updated: number }> {
    const updated = await this.notificationsRepository.markAllAsRead(userId);
    return { updated };
  }

  async getUnreadCount(userId: string): Promise<{ count: number }> {
    const count = await this.notificationsRepository.getUnreadCount(userId);
    return { count };
  }

  async handleArticlePublished(event: ArticlePublishedEventDto): Promise<{ queued: number; broadcast: boolean }> {
    const publishedAt = new Date().toISOString();
    let broadcast = false;

    if (event.breaking) {
      this.realtimeService.broadcastBreakingNews({
        id: event.articleId,
        title: event.title,
        content: event.excerpt,
        publishedAt,
        imageUrl: event.imageUrl,
      });
      broadcast = true;
    }

    const targetUsers = await this.fetchTargetUsers(event.articleId, event.regionId);
    let queued = 0;

    for (const userId of targetUsers) {
      try {
        // Idempotency key prevents duplicate notifications when the
        // article-published event is retried (Kafka at-least-once).
        const idempotencyKey = `article_published:${event.articleId}:${userId}`;
        const notification = await this.notificationsRepository.create({
          userId,
          articleId: event.articleId,
          title: event.breaking ? `Breaking: ${event.title}` : event.title,
          message: event.excerpt,
          channel: 'push',
          idempotencyKey,
        });
        if (!notification) {
          // Already delivered for this article+user pair — skip silently
          continue;
        }
        await this.deliverWithRetry(notification.id, 'push', {
          userId,
          title: notification.title,
          message: notification.message,
          articleId: event.articleId,
        });
        queued++;
      } catch (error) {
        this.logger.warn(`Failed to enqueue notification for user ${userId}: ${error}`);
      }
    }

    await this.eventPublisher.publish({
      name: 'notification.article_published_processed',
      payload: { articleId: event.articleId, recipients: queued, broadcast },
      occurredAt: publishedAt,
    });

    return { queued, broadcast };
  }

  private async fetchTargetUsers(articleId: string, regionId?: string): Promise<string[]> {
    void articleId;
    void regionId;
    return this.notificationsRepository.listPushTokens();
  }

  private async deliverWithRetry(
    notificationId: string,
    channel: string,
    payload: {
      userId: string;
      title: string;
      message: string;
      articleId?: string;
    },
  ): Promise<void> {
    let attempt = 0;
    let error: string | null = null;

    while (attempt < MAX_DELIVERY_ATTEMPTS) {
      try {
        this.logger.log(`Delivering notification ${notificationId} via ${channel} (attempt ${attempt + 1})`);

        if (channel === 'push' && this.fcmService.isEnabled()) {
          const tokens = await this.notificationsRepository.getPushTokensForUser(payload.userId);
          if (tokens.length === 0) {
            throw new Error('No registered push tokens for user');
          }

          let delivered = false;
          for (const token of tokens) {
            const ok = await this.fcmService.send({
              token,
              title: payload.title,
              body: payload.message,
              data: payload.articleId ? { articleId: payload.articleId } : undefined,
            });
            delivered = delivered || ok;
          }

          if (!delivered) {
            throw new Error('FCM delivery failed for all tokens');
          }
        }

        await this.notificationsRepository.markAsSent(notificationId);
        return;
      } catch (err) {
        attempt++;
        error = err instanceof Error ? err.message : 'Unknown delivery error';
        this.logger.warn(`Delivery attempt ${attempt} failed for ${notificationId}: ${error}`);

        if (attempt < MAX_DELIVERY_ATTEMPTS) {
          const delayMs = Math.min(
            BASE_RETRY_DELAY_MS * Math.pow(2, attempt - 1),
            MAX_RETRY_DELAY_MS,
          );
          await new Promise((r) => setTimeout(r, delayMs));
        }
      }
    }

    await this.moveToDlq(notificationId, error ?? 'Max attempts exhausted');
    await this.notificationsRepository.markAsFailed(notificationId, error);
  }

  private async moveToDlq(notificationId: string, reason: string): Promise<void> {
    try {
      await this.notificationsRepository.recordDeliveryLog(
        notificationId,
        MAX_DELIVERY_ATTEMPTS,
        'failed',
        reason,
      );
      this.logger.error(`Notification ${notificationId} moved to DLQ: ${reason}`);
    } catch {
      this.logger.error(`Failed to record DLQ entry for ${notificationId}`);
    }
  }

  private toSent(notification: NotificationRecord): NotificationRecord {
    return {
      ...notification,
      status: 'sent',
      sentAt: new Date().toISOString(),
    };
  }
}
