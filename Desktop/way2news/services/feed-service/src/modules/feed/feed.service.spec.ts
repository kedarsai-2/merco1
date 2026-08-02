import { FeedService } from './feed.service';
import { FeedPage } from './feed.types';
import { GetFeedQueryDto } from './dto/get-feed-query.dto';

const createMockRepository = (overrides: Record<string, jest.Mock> = {}) => ({
  getFeed: jest.fn(),
  getTrending: jest.fn(),
  getBreaking: jest.fn(),
  recordRead: jest.fn(),
  ...overrides,
});

const createMockEventPublisher = () => ({
  publish: jest.fn(),
});

describe('FeedService', () => {
  let feedService: FeedService;
  let feedRepository: ReturnType<typeof createMockRepository>;
  let eventPublisher: ReturnType<typeof createMockEventPublisher>;

  const mockPage: FeedPage = {
    articles: [
      {
        id: '11111111-1111-1111-1111-111111111111',
        title: 'Sample Article',
        slug: 'sample-article',
        excerpt: 'An excerpt',
        status: 'published',
        breaking: false,
        featured: false,
        regionId: '44444444-4444-4444-4444-444444444444',
        categoryId: '55555555-5555-5555-5555-555555555555',
        publishedAt: '2025-01-01T00:00:00.000Z',
        createdAt: '2025-01-01T00:00:00.000Z',
        recommendationScore: 42,
        isLiked: false,
        feedReason: { reasonCode: 'GENERAL_FEED', displayParameters: {}, availableActions: ['SHOW_FEWER'] },
      },
    ],
    nextCursor: null,
  };

  beforeEach(() => {
    jest.clearAllMocks();
    feedRepository = createMockRepository();
    eventPublisher = createMockEventPublisher();
    feedService = new FeedService(feedRepository as any, eventPublisher as any);
  });

  describe('getFeed', () => {
    it('derives userId from the authenticated caller, not the query', async () => {
      feedRepository.getFeed.mockResolvedValue(mockPage);

      const query: GetFeedQueryDto = { languages: ['en', 'te'], interests: ['politics'], district: 'Guntur' } as GetFeedQueryDto;

      const result = await feedService.getFeed(query, '22222222-2222-2222-2222-222222222222');

      expect(feedRepository.getFeed).toHaveBeenCalledWith({
        userId: '22222222-2222-2222-2222-222222222222',
        feedType: 'personalized',
        regionId: undefined,
        categoryId: undefined,
        state: undefined,
        languages: ['en', 'te'],
        interests: ['politics'],
        district: 'Guntur',
        cursor: undefined,
        limit: 20,
      });
      expect(result).toEqual(mockPage);
    });

    it('allows a guest (no userId) for the default personalized/public feed', async () => {
      feedRepository.getFeed.mockResolvedValue(mockPage);

      await feedService.getFeed({} as GetFeedQueryDto, undefined);

      expect(feedRepository.getFeed).toHaveBeenCalledWith(expect.objectContaining({ userId: undefined }));
    });

    it('defaults limit to 20 when omitted', async () => {
      feedRepository.getFeed.mockResolvedValue(mockPage);
      await feedService.getFeed({} as GetFeedQueryDto, 'u1');
      expect(feedRepository.getFeed).toHaveBeenCalledWith(expect.objectContaining({ limit: 20 }));
    });

    it('respects an explicit limit', async () => {
      feedRepository.getFeed.mockResolvedValue(mockPage);
      await feedService.getFeed({ limit: 5 } as GetFeedQueryDto, 'u1');
      expect(feedRepository.getFeed).toHaveBeenCalledWith(expect.objectContaining({ limit: 5 }));
    });

    it('rejects feedType=followed for a guest', async () => {
      await expect(
        feedService.getFeed({ feedType: 'followed', interests: ['politics'] } as GetFeedQueryDto, undefined),
      ).rejects.toThrow();
    });

    it('rejects feedType=followed with no interests', async () => {
      await expect(
        feedService.getFeed({ feedType: 'followed' } as GetFeedQueryDto, 'u1'),
      ).rejects.toThrow();
    });

    it('rejects feedType=district with neither regionId nor district', async () => {
      await expect(feedService.getFeed({ feedType: 'district' } as GetFeedQueryDto, 'u1')).rejects.toThrow();
    });

    it('rejects feedType=state with no state', async () => {
      await expect(feedService.getFeed({ feedType: 'state' } as GetFeedQueryDto, 'u1')).rejects.toThrow();
    });

    it('rejects feedType=category with no categoryId', async () => {
      await expect(feedService.getFeed({ feedType: 'category' } as GetFeedQueryDto, 'u1')).rejects.toThrow();
    });
  });

  describe('getTrending / getBreaking', () => {
    it('forwards languages/cursor/limit and userId to the repository', async () => {
      feedRepository.getTrending.mockResolvedValue(mockPage);
      await feedService.getTrending({ languages: ['en'], cursor: 'abc', limit: 5 } as any);
      expect(feedRepository.getTrending).toHaveBeenCalledWith({ languages: ['en'], cursor: 'abc', limit: 5, userId: undefined });
    });

    it('getBreaking defaults limit to 20', async () => {
      feedRepository.getBreaking.mockResolvedValue(mockPage);
      await feedService.getBreaking({} as any);
      expect(feedRepository.getBreaking).toHaveBeenCalledWith(expect.objectContaining({ limit: 20 }));
    });

    it('forwards authenticated userId to getTrending repository call', async () => {
      feedRepository.getTrending.mockResolvedValue(mockPage);
      await feedService.getTrending({ languages: ['hi'] } as any, 'user-123');
      expect(feedRepository.getTrending).toHaveBeenCalledWith(
        expect.objectContaining({ userId: 'user-123' })
      );
    });

    it('forwards authenticated userId to getBreaking repository call', async () => {
      feedRepository.getBreaking.mockResolvedValue(mockPage);
      await feedService.getBreaking({ limit: 10 } as any, 'user-456');
      expect(feedRepository.getBreaking).toHaveBeenCalledWith(
        expect.objectContaining({ userId: 'user-456' })
      );
    });

    it('forwards undefined userId for unauthenticated callers to getTrending', async () => {
      feedRepository.getTrending.mockResolvedValue(mockPage);
      await feedService.getTrending({} as any, undefined);
      expect(feedRepository.getTrending).toHaveBeenCalledWith(
        expect.objectContaining({ userId: undefined })
      );
    });

    it('forwards undefined userId for unauthenticated callers to getBreaking', async () => {
      feedRepository.getBreaking.mockResolvedValue(mockPage);
      await feedService.getBreaking({} as any, undefined);
      expect(feedRepository.getBreaking).toHaveBeenCalledWith(
        expect.objectContaining({ userId: undefined })
      );
    });
  });

  describe('recordRead', () => {
    it('records the read for the authenticated caller and publishes a user.read_article event', async () => {
      const result = await feedService.recordRead('u1', { articleId: 'a1', readDurationSeconds: 30 } as any);

      expect(feedRepository.recordRead).toHaveBeenCalledWith({ userId: 'u1', articleId: 'a1', readDurationSeconds: 30 });
      expect(eventPublisher.publish).toHaveBeenCalledWith(
        expect.objectContaining({
          name: 'user.read_article',
          payload: {
            userId: 'u1',
            articleId: 'a1',
            readDurationSeconds: 30,
          },
        }),
      );
      expect(result).toEqual({ recorded: true });
    });
  });
});
