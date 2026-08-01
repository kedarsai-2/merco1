import { NotificationsRepository } from './notifications.repository';

describe('NotificationsRepository — read state', () => {
  let query: jest.Mock;
  let repository: NotificationsRepository;

  beforeEach(() => {
    query = jest.fn();
    repository = new NotificationsRepository({ query } as any);
  });

  describe('markAsRead', () => {
    it('scopes the UPDATE to both the notification id and the owning user_id', async () => {
      query.mockResolvedValueOnce({ rows: [{ id: 'n1', userId: 'u1', isRead: true }] });

      await repository.markAsRead('n1', 'u1');

      const [sql, values] = query.mock.calls[0];
      expect(sql).toMatch(/UPDATE notifications/);
      expect(sql).toMatch(/WHERE id = \$1 AND user_id = \$2/);
      expect(sql).toMatch(/SET is_read = TRUE, read_at = COALESCE\(read_at, NOW\(\)\)/);
      expect(values).toEqual(['n1', 'u1']);
    });

    it('returns null (not the row) when the id/user_id pair matches nothing — a foreign, deleted, or unknown id all look identical', async () => {
      query.mockResolvedValueOnce({ rows: [] });

      const result = await repository.markAsRead('n1', 'someone-elses-user-id');

      expect(result).toBeNull();
    });

    it('returns the updated row when the caller owns the notification', async () => {
      const row = { id: 'n1', userId: 'u1', isRead: true, readAt: '2026-01-01T00:00:00.000Z' };
      query.mockResolvedValueOnce({ rows: [row] });

      const result = await repository.markAsRead('n1', 'u1');

      expect(result).toEqual(row);
    });
  });

  describe('markAllAsRead', () => {
    it('scopes the UPDATE to the given user_id and only touches unread rows', async () => {
      query.mockResolvedValueOnce({ rowCount: 3 });

      const updated = await repository.markAllAsRead('u1');

      const [sql, values] = query.mock.calls[0];
      expect(sql).toMatch(/WHERE user_id = \$1 AND is_read = FALSE/);
      expect(values).toEqual(['u1']);
      expect(updated).toBe(3);
    });

    it('returns 0 (not an error) when nothing was unread', async () => {
      query.mockResolvedValueOnce({ rowCount: 0 });

      const updated = await repository.markAllAsRead('u1');

      expect(updated).toBe(0);
    });
  });

  describe('getUnreadCount', () => {
    it('scopes the COUNT to the given user_id and unread rows only', async () => {
      query.mockResolvedValueOnce({ rows: [{ count: '5' }] });

      const count = await repository.getUnreadCount('u1');

      const [sql, values] = query.mock.calls[0];
      expect(sql).toMatch(/WHERE user_id = \$1 AND is_read = FALSE/);
      expect(values).toEqual(['u1']);
      expect(count).toBe(5);
    });

    it('returns 0 when the user has no notifications at all', async () => {
      query.mockResolvedValueOnce({ rows: [{ count: '0' }] });

      expect(await repository.getUnreadCount('u1')).toBe(0);
    });
  });

  describe('list / create projections', () => {
    it('list selects isRead and readAt alongside the existing columns', async () => {
      query.mockResolvedValueOnce({ rows: [] });

      await repository.list({ userId: 'u1' });

      const [sql] = query.mock.calls[0];
      expect(sql).toMatch(/is_read AS "isRead"/);
      expect(sql).toMatch(/read_at AS "readAt"/);
    });

    it('create returns isRead/readAt in its RETURNING projection', async () => {
      query.mockResolvedValueOnce({ rows: [{}] });

      await repository.create({ userId: 'u1', title: 't', message: 'm', channel: 'push' });

      const [sql] = query.mock.calls[0];
      expect(sql).toMatch(/is_read AS "isRead"/);
      expect(sql).toMatch(/read_at AS "readAt"/);
    });
  });
});
