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
}
