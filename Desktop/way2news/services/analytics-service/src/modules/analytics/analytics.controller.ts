import { Body, Controller, Get, Post } from '@nestjs/common';
import { Roles } from '../../common/auth/roles.decorator';
import { AnalyticsService } from './analytics.service';
import { TrackArticlePublishedProcessedEventDto } from './dto/track-article-published-processed-event.dto';
import { TrackNotificationEventDto } from './dto/track-notification-event.dto';
import { TrackReadEventDto } from './dto/track-read-event.dto';
import { TrackDifferentiationEventDto } from './dto/track-differentiation-event.dto';

@Controller()
export class AnalyticsController {
  constructor(private readonly analyticsService: AnalyticsService) {}

  @Roles('analyst', 'admin')
  @Get('analytics/dashboard')
  getDashboardMetrics() {
    return this.analyticsService.getDashboardMetrics();
  }

  @Roles('service', 'admin')
  @Post('events/user-read-article')
  trackUserReadArticle(@Body() payload: TrackReadEventDto) {
    return this.analyticsService.trackUserReadArticle(payload);
  }

  @Roles('service', 'admin')
  @Post('events/notification-sent')
  trackNotificationSent(@Body() payload: TrackNotificationEventDto) {
    return this.analyticsService.trackNotificationSent(payload);
  }

  @Roles('service', 'admin')
  @Post('events/article-published-processed')
  trackArticlePublishedProcessed(@Body() payload: TrackArticlePublishedProcessedEventDto) {
    return this.analyticsService.trackArticlePublishedProcessed(payload);
  }

  // Reader-facing differentiation telemetry. Allowed for authenticated readers
  // (the Flutter client fires these directly) as well as service/admin callers.
  // The service sanitizes event_data to strip any PII before persistence.
  @Roles('user', 'editor', 'admin', 'service')
  @Post('events/differentiation')
  trackDifferentiation(@Body() payload: TrackDifferentiationEventDto) {
    return this.analyticsService.trackDifferentiationEvent(payload);
  }
}
