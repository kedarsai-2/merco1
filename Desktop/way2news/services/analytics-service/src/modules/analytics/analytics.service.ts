import { Inject, Injectable } from '@nestjs/common';
import { EVENT_PUBLISHER } from '../events/events.constants';
import { EventPublisher } from '../events/event-publisher.interface';
import { TrackArticlePublishedProcessedEventDto } from './dto/track-article-published-processed-event.dto';
import { TrackNotificationEventDto } from './dto/track-notification-event.dto';
import { TrackReadEventDto } from './dto/track-read-event.dto';
import { AnalyticsRepository } from './analytics.repository';
import { DashboardMetrics } from './analytics.types';

@Injectable()
export class AnalyticsService {
  constructor(
    private readonly analyticsRepository: AnalyticsRepository,
    @Inject(EVENT_PUBLISHER) private readonly eventPublisher: EventPublisher
  ) {}

  async trackUserReadArticle(payload: TrackReadEventDto): Promise<{ tracked: true }> {
    const occurredAt = new Date().toISOString();
    await this.analyticsRepository.insertEvent({
      eventType: 'user.read_article',
      userId: payload.userId,
      articleId: payload.articleId,
      payload: {
        readDurationSeconds: payload.readDurationSeconds
      },
      occurredAt
    });

    await this.eventPublisher.publish({
      name: 'analytics.event_tracked',
      payload: {
        eventType: 'user.read_article'
      },
      occurredAt
    });

    return { tracked: true };
  }

  async trackNotificationSent(payload: TrackNotificationEventDto): Promise<{ tracked: true }> {
    const occurredAt = new Date().toISOString();
    await this.analyticsRepository.insertEvent({
      eventType: 'notification.sent',
      userId: payload.userId,
      payload: {
        notificationId: payload.notificationId,
        channel: payload.channel
      },
      occurredAt
    });

    return { tracked: true };
  }

  async trackArticlePublishedProcessed(
    payload: TrackArticlePublishedProcessedEventDto
  ): Promise<{ tracked: true }> {
    const occurredAt = new Date().toISOString();
    await this.analyticsRepository.insertEvent({
      eventType: 'notification.article_published_processed',
      articleId: payload.articleId,
      payload: {
        recipients: payload.recipients
      },
      occurredAt
    });

    return { tracked: true };
  }

  async getDashboardMetrics(): Promise<DashboardMetrics> {
    return this.analyticsRepository.getDashboardMetrics();
  }

  // ─── Differentiation events ─────────────────────────────────────────────────

  /** Keys that must never be persisted in event_data (case-insensitive substring match). */
  private static readonly PII_KEY_PATTERNS = [
    'email',
    'phone',
    'token',
    'password',
    'lat',
    'lng',
    'lon',
    'gps',
    'coordinate',
    'address',
    'content',
    'body',
    'text',
    'interest',
    'name',
  ];

  /**
   * Removes any key whose name looks like PII, and truncates string values to a
   * safe length. This is a defense-in-depth layer: the client is expected to
   * send only non-identifying metadata, but we never trust it.
   */
  private sanitizeEventData(data?: Record<string, unknown>): Record<string, unknown> {
    if (!data) return {};
    const clean: Record<string, unknown> = {};
    for (const [key, value] of Object.entries(data)) {
      const lower = key.toLowerCase();
      if (AnalyticsService.PII_KEY_PATTERNS.some((p) => lower.includes(p))) continue;
      if (typeof value === 'string') {
        // Short enumerable values only (e.g. 'SHOW_FEWER', 'VERIFIED_SOURCE').
        clean[key] = value.slice(0, 60);
      } else if (typeof value === 'number' || typeof value === 'boolean') {
        clean[key] = value;
      }
      // Objects/arrays are dropped — differentiation metadata is flat by design.
    }
    return clean;
  }

  async trackDifferentiationEvent(payload: {
    eventType: string;
    articleId?: string;
    sessionId?: string;
    userId?: string;
    eventData?: Record<string, unknown>;
  }): Promise<{ tracked: true }> {
    await this.analyticsRepository.insertDifferentiationEvent({
      eventType: payload.eventType,
      articleId: payload.articleId,
      sessionId: payload.sessionId,
      userId: payload.userId,
      eventData: this.sanitizeEventData(payload.eventData),
    });
    return { tracked: true };
  }
}
