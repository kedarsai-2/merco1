import { BadRequestException, Inject, Injectable, UnauthorizedException } from '@nestjs/common';
import { EVENT_PUBLISHER } from '../events/events.constants';
import { EventPublisher } from '../events/event-publisher.interface';
import { GetFeedQueryDto } from './dto/get-feed-query.dto';
import { GetPublicFeedQueryDto } from './dto/get-public-feed-query.dto';
import { RecordReadDto } from './dto/record-read.dto';
import { FeedRepository } from './feed.repository';
import { FeedPage } from './feed.types';

@Injectable()
export class FeedService {
  constructor(
    private readonly feedRepository: FeedRepository,
    @Inject(EVENT_PUBLISHER) private readonly eventPublisher: EventPublisher
  ) {}

  async getFeed(query: GetFeedQueryDto, userId?: string): Promise<FeedPage> {
    const feedType = query.feedType ?? 'personalized';

    if (feedType === 'followed') {
      if (!userId) {
        throw new UnauthorizedException('feedType=followed requires authentication');
      }
      if (!query.interests?.length) {
        throw new BadRequestException('feedType=followed requires at least one followed topic (interests)');
      }
    }
    if (feedType === 'district' && !query.regionId && !query.district) {
      throw new BadRequestException('feedType=district requires regionId or district');
    }
    if (feedType === 'state' && !query.state) {
      throw new BadRequestException('feedType=state requires state');
    }
    if (feedType === 'category' && !query.categoryId) {
      throw new BadRequestException('feedType=category requires categoryId');
    }

    return this.feedRepository.getFeed({
      userId,
      feedType,
      regionId: query.regionId,
      mandalId: query.mandalId,
      localityId: query.localityId,
      categoryId: query.categoryId,
      state: query.state,
      languages: query.languages,
      interests: query.interests,
      suppressedInterests: query.suppressedInterests,
      district: query.district,
      localityName: query.localityName,
      mandalName: query.mandalName,
      cursor: query.cursor,
      limit: query.limit ?? 20
    });
  }

  async getTrending(query: GetPublicFeedQueryDto, userId?: string): Promise<FeedPage> {
    return this.feedRepository.getTrending({
      languages: query.languages,
      cursor: query.cursor,
      limit: query.limit ?? 20,
      userId,
    });
  }

  async getBreaking(query: GetPublicFeedQueryDto, userId?: string): Promise<FeedPage> {
    return this.feedRepository.getBreaking({
      languages: query.languages,
      cursor: query.cursor,
      limit: query.limit ?? 20,
      userId,
    });
  }

  async recordRead(userId: string, payload: RecordReadDto): Promise<{ recorded: boolean }> {
    await this.feedRepository.recordRead({ userId, ...payload });
    await this.eventPublisher.publish({
      name: 'user.read_article',
      payload: {
        userId,
        articleId: payload.articleId,
        readDurationSeconds: payload.readDurationSeconds
      },
      occurredAt: new Date().toISOString()
    });

    return { recorded: true };
  }
}
