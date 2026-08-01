import { HiddenArticlesRepository } from './hidden-articles.repository';

describe('HiddenArticlesRepository', () => {
  it('hide() upserts idempotently on (user_id, article_id)', async () => {
    const query = jest.fn().mockResolvedValue({ rows: [{ id: 'h1', userId: 'u1', articleId: 'a1', reason: null, createdAt: 'now' }] });
    const repository = new HiddenArticlesRepository({ query } as any);

    await repository.hide('u1', 'a1');

    const [sql, values] = query.mock.calls[0];
    expect(sql).toMatch(/INSERT INTO hidden_articles/);
    expect(sql).toMatch(/ON CONFLICT \(user_id, article_id\) DO UPDATE/);
    expect(values).toEqual(['u1', 'a1', null]);
  });

  it('unhide() reports whether a row was actually removed', async () => {
    const query = jest.fn().mockResolvedValue({ rowCount: 1 });
    const repository = new HiddenArticlesRepository({ query } as any);

    const removed = await repository.unhide('u1', 'a1');

    expect(removed).toBe(true);
    const [sql, values] = query.mock.calls[0];
    expect(sql).toMatch(/DELETE FROM hidden_articles/);
    expect(values).toEqual(['u1', 'a1']);
  });

  it('list() scopes to the given user only', async () => {
    const query = jest.fn().mockResolvedValue({ rows: [] });
    const repository = new HiddenArticlesRepository({ query } as any);

    await repository.list('u1', 10, 0);

    const [sql, values] = query.mock.calls[0];
    expect(sql).toMatch(/WHERE user_id = \$1/);
    expect(values).toEqual(['u1', 10, 0]);
  });
});
