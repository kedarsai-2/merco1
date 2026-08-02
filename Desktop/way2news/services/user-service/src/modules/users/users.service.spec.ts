import { UsersService } from './users.service';
import { UsersRepository } from './users.repository';
import { NotFoundException } from '@nestjs/common';
import { UserRecord } from './users.types';

// Mock the UsersRepository
const mockPool = {} as any;
const mockExec = jest.fn();

const createMockRepository = (overrides: Record<string, jest.Mock> = {}) => ({
  initSchema: jest.fn(),
  findById: jest.fn(),
  findByEmail: jest.fn(),
  updatePreferences: jest.fn(),
  getReadHistory: jest.fn(),
  recordRead: jest.fn(),
  followTopic: jest.fn(),
  unfollowTopic: jest.fn(),
  ...overrides,
});

const createMockEventPublisher = () => ({ publish: jest.fn() });

describe('UsersService', () => {
  let usersService: UsersService;
  let usersRepository: ReturnType<typeof createMockRepository>;
  let eventPublisher: ReturnType<typeof createMockEventPublisher>;
  const mockUser: UserRecord = {
    id: '550e8400-e29b-41d4-a716-446655440000',
    email: 'test@example.com',
    name: 'Test User',
    interests: ['tech', 'sports'],
    preferredLanguages: ['en', 'hi'],
    district: null,
    state: null,
    suppressedCategorySlugs: [],
    roles: ['user'],
    createdAt: '2025-01-01T00:00:00.000Z',
    updatedAt: '2025-01-01T00:00:00.000Z',
  };

  beforeEach(async () => {
    // Clean all mocks between tests
    jest.clearAllMocks();
    usersRepository = createMockRepository();
    eventPublisher = createMockEventPublisher();

    // Bind repository methods to the mock instance so `this.pool.query` works
    // inside repository implementations. Since we mock at the service level via
    // manual construction, we only need to return the mock directly.
    usersService = new UsersService(usersRepository as any, eventPublisher as any);
  });

  describe('findById', () => {
    it('should return the user when found', async () => {
      usersRepository.findById = jest.fn().mockResolvedValue(mockUser);

      const result = await usersService.findById(mockUser.id);

      expect(usersRepository.findById).toHaveBeenCalledWith(mockUser.id);
      expect(result).toEqual(mockUser);
    });

    it('should throw NotFoundException when user is not found', async () => {
      usersRepository.findById = jest.fn().mockResolvedValue(null);

      await expect(usersService.findById('00000000-0000-0000-0000-000000000000')).rejects.toThrow(
        NotFoundException,
      );
      await expect(usersService.findById('00000000-0000-0000-0000-000000000000')).rejects.toThrow(
        'User 00000000-0000-0000-0000-000000000000 not found',
      );
      expect(usersRepository.findById).toHaveBeenCalledWith('00000000-0000-0000-0000-000000000000');
    });

    it('should pass the id argument to the repository', async () => {
      const id = '11111111-1111-1111-1111-111111111111';
      usersRepository.findById = jest.fn().mockResolvedValue(mockUser);

      await usersService.findById(id);

      expect(usersRepository.findById).toHaveBeenCalledWith(id);
    });
  });

  describe('findByEmail', () => {
    it('should return the user when found by email', async () => {
      usersRepository.findByEmail = jest.fn().mockResolvedValue(mockUser);

      const result = await usersService.findByEmail(mockUser.email);

      expect(usersRepository.findByEmail).toHaveBeenCalledWith(mockUser.email.toLowerCase());
      expect(result).toEqual(mockUser);
    });

    it('should return null when user is not found by email', async () => {
      usersRepository.findByEmail = jest.fn().mockResolvedValue(null);

      const result = await usersService.findByEmail('nonexistent@example.com');

      expect(usersRepository.findByEmail).toHaveBeenCalledWith('nonexistent@example.com');
      expect(result).toBeNull();
    });
  });

  describe('updatePreferences', () => {
    it('should update user preferences and return the updated user', async () => {
      const updatedUser = { ...mockUser, interests: ['tech'], preferredLanguages: ['en'] };
      usersRepository.findById = jest.fn().mockResolvedValue(mockUser);
      usersRepository.updatePreferences = jest.fn().mockResolvedValue(updatedUser);

      const payload = { interests: ['tech'] as string[], preferredLanguages: ['en'] as string[] };
      const result = await usersService.updatePreferences(mockUser.id, payload);

      expect(usersRepository.findById).toHaveBeenCalledWith(mockUser.id);
      expect(usersRepository.updatePreferences).toHaveBeenCalledWith(mockUser.id, payload);
      expect(result).toEqual(updatedUser);
    });

    it('should only update interests when preferredLanguages is omitted', async () => {
      const updatedUser = { ...mockUser, interests: ['music'], preferredLanguages: ['en', 'hi'] };
      usersRepository.findById = jest.fn().mockResolvedValue(mockUser);
      usersRepository.updatePreferences = jest.fn().mockResolvedValue(updatedUser);

      const payload = { interests: ['music'] };
      const result = await usersService.updatePreferences(mockUser.id, payload as any);

      expect(usersRepository.updatePreferences).toHaveBeenCalledWith(mockUser.id, {
        interests: ['music'],
      });
      expect(result).toEqual(updatedUser);
    });

    it('should throw NotFoundException when user does not exist', async () => {
      usersRepository.findById = jest.fn().mockResolvedValue(null);

      await expect(
        usersService.updatePreferences('00000000-0000-0000-0000-000000000000', {} as any),
      ).rejects.toThrow(NotFoundException);
    });

    it('should pass both interests and preferredLanguages to repository', async () => {
      usersRepository.findById = jest.fn().mockResolvedValue(mockUser);
      usersRepository.updatePreferences = jest.fn().mockResolvedValue(mockUser);

      await usersService.updatePreferences(mockUser.id, {
        interests: ['tech', 'science'],
        preferredLanguages: ['en', 'te'],
      });

      expect(usersRepository.updatePreferences).toHaveBeenCalledWith(mockUser.id, {
        interests: ['tech', 'science'],
        preferredLanguages: ['en', 'te'],
      });
    });

    it('should pass district and state to repository', async () => {
      const updatedUser = { ...mockUser, district: 'Guntur', state: 'Andhra Pradesh' };
      usersRepository.findById = jest.fn().mockResolvedValue(mockUser);
      usersRepository.updatePreferences = jest.fn().mockResolvedValue(updatedUser);

      const result = await usersService.updatePreferences(mockUser.id, {
        district: 'Guntur',
        state: 'Andhra Pradesh',
      } as any);

      expect(usersRepository.updatePreferences).toHaveBeenCalledWith(mockUser.id, {
        interests: undefined,
        preferredLanguages: undefined,
        district: 'Guntur',
        state: 'Andhra Pradesh',
      });
      expect(result).toEqual(updatedUser);
    });

    it('should leave district and state untouched when omitted from the payload', async () => {
      usersRepository.findById = jest.fn().mockResolvedValue(mockUser);
      usersRepository.updatePreferences = jest.fn().mockResolvedValue(mockUser);

      await usersService.updatePreferences(mockUser.id, { interests: ['tech'] } as any);

      expect(usersRepository.updatePreferences).toHaveBeenCalledWith(mockUser.id, {
        interests: ['tech'],
        preferredLanguages: undefined,
        district: undefined,
        state: undefined,
      });
    });
  });

  describe('getReadHistory', () => {
    it('should return read history with default pagination values', async () => {
      const mockHistory = [
        { id: '1', articleId: 'a1', readDurationSeconds: 30, createdAt: '2025-01-01T00:00:00.000Z' },
        { id: '2', articleId: 'a2', readDurationSeconds: 45, createdAt: '2025-01-02T00:00:00.000Z' },
      ];
      usersRepository.getReadHistory = jest.fn().mockResolvedValue(mockHistory);

      const result = await usersService.getReadHistory(mockUser.id, 20, 0);

      expect(usersRepository.getReadHistory).toHaveBeenCalledWith(mockUser.id, 20, 0);
      expect(result).toEqual(mockHistory);
    });

    it('should pass explicit limit and offset to repository', async () => {
      usersRepository.getReadHistory = jest.fn().mockResolvedValue([]);

      await usersService.getReadHistory(mockUser.id, 50, 10);

      expect(usersRepository.getReadHistory).toHaveBeenCalledWith(mockUser.id, 50, 10);
    });
  });

  describe('recordRead', () => {
    it('records the read and publishes a user.read_article event', async () => {
      await usersService.recordRead(mockUser.id, 'a1', 30);

      expect(usersRepository.recordRead).toHaveBeenCalledWith(mockUser.id, 'a1', 30);
      expect(eventPublisher.publish).toHaveBeenCalledWith(
        expect.objectContaining({
          name: 'user.read_article',
          payload: { userId: mockUser.id, articleId: 'a1', readDurationSeconds: 30 },
        }),
      );
    });
  });

  describe('followTopic / unfollowTopic', () => {
    it('follows a known topic', async () => {
      usersRepository.followTopic = jest.fn().mockResolvedValue(mockUser);
      const result = await usersService.followTopic(mockUser.id, 'politics');
      expect(usersRepository.followTopic).toHaveBeenCalledWith(mockUser.id, 'politics');
      expect(result).toEqual(mockUser);
    });

    it('rejects an unknown topic slug', async () => {
      await expect(usersService.followTopic(mockUser.id, 'not-a-real-topic')).rejects.toThrow();
      expect(usersRepository.followTopic).not.toHaveBeenCalled();
    });

    it('unfollows a known topic', async () => {
      usersRepository.unfollowTopic = jest.fn().mockResolvedValue(mockUser);
      const result = await usersService.unfollowTopic(mockUser.id, 'sports');
      expect(usersRepository.unfollowTopic).toHaveBeenCalledWith(mockUser.id, 'sports');
      expect(result).toEqual(mockUser);
    });
  });
});
