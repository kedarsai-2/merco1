import { NotificationsController } from './notifications.controller';

// Authorization tests: every route must scope to req.user.sub (the JWT
// subject set by JwtAuthGuard) and must never trust a client-supplied id —
// there is no `userId` field left in the query DTO, and mark-read/mark-all/
// unread-count never read one from the body either.
describe('NotificationsController — authorization', () => {
  let controller: NotificationsController;
  let service: {
    list: jest.Mock;
    markAsRead: jest.Mock;
    markAllAsRead: jest.Mock;
    getUnreadCount: jest.Mock;
    create: jest.Mock;
  };

  beforeEach(() => {
    service = {
      list: jest.fn().mockResolvedValue([]),
      markAsRead: jest.fn().mockResolvedValue({ id: 'n1', isRead: true }),
      markAllAsRead: jest.fn().mockResolvedValue({ updated: 0 }),
      getUnreadCount: jest.fn().mockResolvedValue({ count: 0 }),
      create: jest.fn(),
    };
    controller = new NotificationsController(service as any);
  });

  it('list() uses req.user.sub, not any value from the query string', async () => {
    await controller.list({ user: { sub: 'user-a' } }, { channel: 'push' } as any);

    expect(service.list).toHaveBeenCalledWith('user-a', { channel: 'push' });
  });

  it('two different callers hitting the same route get scoped to their own sub', async () => {
    await controller.list({ user: { sub: 'user-a' } }, {} as any);
    await controller.list({ user: { sub: 'user-b' } }, {} as any);

    expect(service.list).toHaveBeenNthCalledWith(1, 'user-a', {});
    expect(service.list).toHaveBeenNthCalledWith(2, 'user-b', {});
  });

  it('markRead() scopes to req.user.sub regardless of which id is targeted', async () => {
    await controller.markRead({ user: { sub: 'user-a' } }, 'notification-owned-by-user-b');

    expect(service.markAsRead).toHaveBeenCalledWith('user-a', 'notification-owned-by-user-b');
  });

  it('markAllRead() scopes to req.user.sub with no other identifying input possible', async () => {
    await controller.markAllRead({ user: { sub: 'user-a' } });

    expect(service.markAllAsRead).toHaveBeenCalledWith('user-a');
  });

  it('getUnreadCount() scopes to req.user.sub with no other identifying input possible', async () => {
    await controller.getUnreadCount({ user: { sub: 'user-a' } });

    expect(service.getUnreadCount).toHaveBeenCalledWith('user-a');
  });
});
