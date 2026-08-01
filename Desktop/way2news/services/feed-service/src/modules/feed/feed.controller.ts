import { Body, Controller, Get, Post, Query, Req } from '@nestjs/common';
import { AuthenticatedUser } from '../../common/auth/auth.types';
import { OptionalAuth } from '../../common/auth/optional-auth.decorator';
import { Roles } from '../../common/auth/roles.decorator';
import { FeedService } from './feed.service';
import { GetFeedQueryDto } from './dto/get-feed-query.dto';
import { GetPublicFeedQueryDto } from './dto/get-public-feed-query.dto';
import { RecordReadDto } from './dto/record-read.dto';

@Controller('feed')
export class FeedController {
  constructor(private readonly feedService: FeedService) {}

  // Guest-safe: an unauthenticated caller gets a safe, non-personalized
  // feed; an authenticated caller's own personalization applies. No role
  // restriction — feeds are readable by anyone.
  @OptionalAuth()
  @Get()
  getFeed(
    @Query() query: GetFeedQueryDto,
    @Req() req: { user?: AuthenticatedUser }
  ) {
    return this.feedService.getFeed(query, req.user?.sub);
  }

  // Non-personalized and cacheable — no auth needed at all.
  // userId is forwarded to exclude hidden articles for authenticated callers.
  @OptionalAuth()
  @Get('trending')
  getTrending(
    @Query() query: GetPublicFeedQueryDto,
    @Req() req: { user?: AuthenticatedUser }
  ) {
    return this.feedService.getTrending(query, req.user?.sub);
  }

  // Non-personalized and cacheable — no auth needed at all.
  // userId is forwarded to exclude hidden articles for authenticated callers.
  @OptionalAuth()
  @Get('breaking')
  getBreaking(
    @Query() query: GetPublicFeedQueryDto,
    @Req() req: { user?: AuthenticatedUser }
  ) {
    return this.feedService.getBreaking(query, req.user?.sub);
  }

  @Roles('user', 'editor', 'admin')
  @Post('read')
  recordRead(
    @Body() payload: RecordReadDto,
    @Req() req: { user: AuthenticatedUser }
  ) {
    return this.feedService.recordRead(req.user.sub, payload);
  }
}
