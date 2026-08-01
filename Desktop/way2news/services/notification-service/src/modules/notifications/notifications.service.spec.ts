import { NotFoundException } from '@nestjs/common';
import { NotificationsService } from './notifications.service';
import { NotificationRecord } from './notification.types';

const createMockRepository = (overrides: Record<string, jest.Mock> = {}) => ({
  create: jest.fn(),
  list: jest.fn(),
  markAsSent: jest.fn(),
  markAsFailed: jest.fn(),
  recordDeliveryLog: jest.fn(),
  listPushTokens: jest.fn(),
  getPushTokensForUser: jest.fn(),
  markAsRead: jest.fn(),
  markAllAsRead: jest.fn(),
  getUnreadCount: jest.fn(),
  ...overrides,
});

const mockEventPublisher = () => ({ publish: jest.fn() });
const mockRealtimeService = () => ({ broadcastBreakingNews: jest.fn() });
const mockFcmService = () => ({ isEnabled: jest.fn().mockReturnValue(false), send: jest.fn() });

describe('NotificationsService — read state', () => {
  let service: NotificationsService;
  let repository: ReturnType<typeof createMockRepository>;

  const mockNotification: NotificationRecord = {
    id: 'n1',
    userId: 'u1',
    articleId: null,
    title: 'Breaking',
    message: 'Something happened',
    channel: 'push',
    status: 'sent',
    retryCount: 0,
    lastError: null,
    isRead: false,
    readAt: null,
    createdAt: '2026-01-01T00:00:00.000Z',
    sentAt: '2026-01-01T00:00:01.000Z',
    idempotencyKey: null,
  };

  beforeEach(() => {
    jest.clearAllMocks();
    repository = createMockRepository();
    service = new NotificationsService(
      repository as any,
      mockEventPublisher() as any,
      mockRealtimeService() as any,
      mockFcmService() as any,
    );
  });

  describe('list', () => {
    it('scopes the query to the userId passed in explicitly (from the JWT), merged with the DTO filters', async () => {
      repository.list = jest.fn().mockResolvedValue([mockNotification]);

      await service.list('u1', { channel: 'push' } as any);

      expect(repository.list).toHaveBeenCalledWith({ userId: 'u1', channel: 'push' });
    });
  });

  describe('markAsRead', () => {
    it('returns the updated notification when the repository confirms ownership', async () => {
      repository.markAsRead = jest.fn().mockResolvedValue({ ...mockNotification, isRead: true });

      const result = await service.markAsRead('u1', 'n1');

      expect(repository.markAsRead).toHaveBeenCalledWith('n1', 'u1');
      expect(result.isRead).toBe(true);
    });

    it('throws NotFoundException when the repository returns null (deleted, unknown, or someone else\'s notification)', async () => {
      repository.markAsRead = jest.fn().mockResolvedValue(null);

      await expect(service.markAsRead('u1', 'not-mine')).rejects.toThrow(NotFoundException);
    });

    it('is idempotent from the caller\'s perspective — calling twice both succeed', async () => {
      repository.markAsRead = jest.fn().mockResolvedValue({ ...mockNotification, isRead: true });

      await service.markAsRead('u1', 'n1');
      const second = await service.markAsRead('u1', 'n1');

      expect(repository.markAsRead).toHaveBeenCalledTimes(2);
      expect(second.isRead).toBe(true);
    });
  });

  describe('markAllAsRead', () => {
    it('forwards the userId and returns the updated count', async () => {
      repository.markAllAsRead = jest.fn().mockResolvedValue(4);

      const result = await service.markAllAsRead('u1');

      expect(repository.markAllAsRead).toHaveBeenCalledWith('u1');
      expect(result).toEqual({ updated: 4 });
    });

    it('returns updated: 0 (not an error) when nothing was unread — idempotent', async () => {
      repository.markAllAsRead = jest.fn().mockResolvedValue(0);

      const result = await service.markAllAsRead('u1');

      expect(result).toEqual({ updated: 0 });
    });
  });

  describe('getUnreadCount', () => {
    it('forwards the userId and wraps the count', async () => {
      repository.getUnreadCount = jest.fn().mockResolvedValue(7);

      const result = await service.getUnreadCount('u1');

      expect(repository.getUnreadCount).toHaveBeenCalledWith('u1');
      expect(result).toEqual({ count: 7 });
    });
  });
});
