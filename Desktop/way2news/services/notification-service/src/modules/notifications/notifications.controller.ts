import { Body, Controller, Get, Param, ParseUUIDPipe, Post, Query, Req, UseGuards } from '@nestjs/common';
import { Public } from '../../common/auth/public.decorator';
import { Roles } from '../../common/auth/roles.decorator';
import { InternalEventsGuard } from '../../common/guards/internal-events.guard';
import { ArticlePublishedEventDto } from './dto/article-published-event.dto';
import { CreateNotificationDto } from './dto/create-notification.dto';
import { ListNotificationsQueryDto } from './dto/list-notifications-query.dto';
import { NotificationsService } from './notifications.service';

@Controller()
export class NotificationsController {
  constructor(private readonly notificationsService: NotificationsService) {}

  @Roles('user', 'admin')
  @Get('notifications')
  list(@Req() req: { user: { sub: string } }, @Query() query: ListNotificationsQueryDto) {
    return this.notificationsService.list(req.user.sub, query);
  }

  @Roles('user', 'admin')
  @Post('notifications')
  create(@Body() payload: CreateNotificationDto) {
    return this.notificationsService.create(payload);
  }

  @Roles('user', 'admin')
  @Get('notifications/unread-count')
  getUnreadCount(@Req() req: { user: { sub: string } }) {
    return this.notificationsService.getUnreadCount(req.user.sub);
  }

  @Roles('user', 'admin')
  @Post('notifications/read-all')
  markAllRead(@Req() req: { user: { sub: string } }) {
    return this.notificationsService.markAllAsRead(req.user.sub);
  }

  @Roles('user', 'admin')
  @Post('notifications/:id/read')
  markRead(
    @Req() req: { user: { sub: string } },
    @Param('id', new ParseUUIDPipe()) id: string,
  ) {
    return this.notificationsService.markAsRead(req.user.sub, id);
  }

  @Public()
  @UseGuards(InternalEventsGuard)
  @Post('events/article-published')
  handleArticlePublished(@Body() payload: ArticlePublishedEventDto) {
    return this.notificationsService.handleArticlePublished(payload);
  }
}
