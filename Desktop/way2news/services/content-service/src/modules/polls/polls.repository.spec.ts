import { PollsRepository } from './polls.repository';

describe('PollsRepository', () => {
  let query: jest.Mock;
  let repository: PollsRepository;

  beforeEach(() => {
    query = jest.fn().mockResolvedValue({ rows: [], rowCount: 0 });
    repository = new PollsRepository({ query } as any);
  });

  describe('findById', () => {
    it('selects a single poll by id', async () => {
      query.mockResolvedValueOnce({ rows: [{ id: 'poll-1' }] });

      const result = await repository.findById('poll-1');

      expect(query.mock.calls[0][0]).toMatch(/WHERE id = \$1/);
      expect(query.mock.calls[0][1]).toEqual(['poll-1']);
      expect(result).toEqual({ id: 'poll-1' });
    });

    it('returns null when no poll matches', async () => {
      query.mockResolvedValueOnce({ rows: [] });

      expect(await repository.findById('missing')).toBeNull();
    });
  });

  describe('list', () => {
    it('builds a plain query with no filters', async () => {
      await repository.list({ limit: 20, offset: 0 });

      const [sql, values] = query.mock.calls[0];
      expect(sql).not.toMatch(/WHERE/);
      expect(sql).toMatch(/LIMIT \$1 OFFSET \$2/);
      expect(values).toEqual([20, 0]);
    });

    it('filters by articleId, category, and status together', async () => {
      await repository.list({
        articleId: 'article-1',
        category: 'sports',
        status: 'active',
        limit: 10,
        offset: 5
      });

      const [sql, values] = query.mock.calls[0];
      expect(sql).toMatch(/article_id = \$1/);
      expect(sql).toMatch(/category = \$2/);
      expect(sql).toMatch(/status = \$3/);
      expect(values).toEqual(['article-1', 'sports', 'active', 10, 5]);
    });
  });

  describe('optionBelongsToPoll', () => {
    it('returns true when a matching row exists', async () => {
      query.mockResolvedValueOnce({ rows: [{}], rowCount: 1 });

      expect(await repository.optionBelongsToPoll('poll-1', 'opt-1')).toBe(true);
      expect(query.mock.calls[0][1]).toEqual(['opt-1', 'poll-1']);
    });

    it('returns false when no row matches', async () => {
      query.mockResolvedValueOnce({ rows: [], rowCount: 0 });

      expect(await repository.optionBelongsToPoll('poll-1', 'opt-x')).toBe(false);
    });
  });

  describe('getVoteTally', () => {
    it('groups counts into a Map keyed by optionId', async () => {
      query.mockResolvedValueOnce({
        rows: [
          { optionId: 'opt-1', count: 3 },
          { optionId: 'opt-2', count: 1 }
        ]
      });

      const tally = await repository.getVoteTally('poll-1');

      expect(tally.get('opt-1')).toBe(3);
      expect(tally.get('opt-2')).toBe(1);
    });
  });

  describe('vote', () => {
    it('reports inserted=true and the requested option when the insert succeeds', async () => {
      query.mockResolvedValueOnce({
        rows: [{ optionId: 'opt-1' }],
        rowCount: 1
      });

      const result = await repository.vote('poll-1', 'opt-1', 'user-1');

      expect(result).toEqual({ inserted: true, optionId: 'opt-1' });
      expect(query.mock.calls[0][0]).toMatch(/ON CONFLICT \(poll_id, user_id\) DO NOTHING/);
      expect(query.mock.calls[0][1]).toEqual(['poll-1', 'opt-1', 'user-1']);
    });

    it('falls back to the existing vote when ON CONFLICT DO NOTHING fires (concurrent duplicate)', async () => {
      // First call: the INSERT hits the unique-constraint conflict path —
      // rowCount 0, nothing RETURNING.
      query.mockResolvedValueOnce({ rows: [], rowCount: 0 });
      // Second call: the repository's own getUserVote lookup for the row
      // that actually won the race.
      query.mockResolvedValueOnce({ rows: [{ optionId: 'opt-2' }] });

      const result = await repository.vote('poll-1', 'opt-1', 'user-1');

      expect(result).toEqual({ inserted: false, optionId: 'opt-2' });
      expect(query).toHaveBeenCalledTimes(2);
    });
  });

  describe('createPoll', () => {
    it('runs the insert inside a transaction and creates one option row per option', async () => {
      const clientQuery = jest.fn().mockImplementation((sql: string) => {
        if (sql.includes('INSERT INTO polls')) {
          return Promise.resolve({ rows: [{ id: 'poll-1' }] });
        }
        return Promise.resolve({ rows: [] });
      });
      const client = { query: clientQuery, release: jest.fn() };
      const pool = { connect: jest.fn().mockResolvedValue(client) };
      repository = new PollsRepository(pool as any);

      const pollId = await repository.createPoll({
        question: 'Who wins?',
        options: [{ text: 'A' }, { text: 'B' }, { text: 'C' }],
        createdBy: 'user-1'
      });

      expect(pollId).toBe('poll-1');
      expect(clientQuery.mock.calls[0][0]).toBe('BEGIN');
      expect(clientQuery.mock.calls.filter((c) => c[0].includes('INSERT INTO poll_options'))).toHaveLength(3);
      expect(clientQuery.mock.calls.at(-1)?.[0]).toBe('COMMIT');
      expect(client.release).toHaveBeenCalled();
    });

    it('rolls back the transaction when an insert fails', async () => {
      const clientQuery = jest.fn().mockImplementation((sql: string) => {
        if (sql.includes('INSERT INTO polls')) {
          return Promise.resolve({ rows: [{ id: 'poll-1' }] });
        }
        if (sql.includes('INSERT INTO poll_options')) {
          return Promise.reject(new Error('boom'));
        }
        return Promise.resolve({ rows: [] });
      });
      const client = { query: clientQuery, release: jest.fn() };
      const pool = { connect: jest.fn().mockResolvedValue(client) };
      repository = new PollsRepository(pool as any);

      await expect(
        repository.createPoll({
          question: 'Who wins?',
          options: [{ text: 'A' }, { text: 'B' }],
          createdBy: 'user-1'
        })
      ).rejects.toThrow('boom');

      expect(clientQuery).toHaveBeenCalledWith('ROLLBACK');
      expect(client.release).toHaveBeenCalled();
    });
  });
});
