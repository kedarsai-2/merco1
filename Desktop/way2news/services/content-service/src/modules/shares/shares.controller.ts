import { Controller, Inject, Param, Post, Req } from '@nestjs/common';
import { AuthenticatedUser } from '../../common/auth/auth.types';
import { Public } from '../../common/auth/public.decorator';
import { EVENT_PUBLISHER } from '../events/events.constants';
import { EventPublisher } from '../events/event-publisher.interface';

@Controller('articles')
export class SharesController {
  constructor(@Inject(EVENT_PUBLISHER) private readonly eventPublisher: EventPublisher) {}

  // Guest-safe (sharing doesn't require an account) and best-effort — mirrors
  // the client's recordArticleRead fire-and-forget pattern. No response body
  // beyond an acknowledgement; the share *count* lives in analytics, not here.
  // @Public() here still attaches req.user when a valid token is sent (see
  // JwtAuthGuard) — it's only "no auth required," not "always anonymous".
  @Public()
  @Post(':id/share')
  async share(@Param('id') id: string, @Req() req: { user?: AuthenticatedUser }) {
    await this.eventPublisher.publish({
      name: 'article.shared',
      payload: { articleId: id, userId: req.user?.sub ?? null },
      occurredAt: new Date().toISOString()
    });
    return { recorded: true };
  }
}
