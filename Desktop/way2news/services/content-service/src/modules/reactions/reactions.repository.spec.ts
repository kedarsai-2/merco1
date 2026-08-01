import { ReactionsRepository } from './reactions.repository';

describe('ReactionsRepository', () => {
  it('like() increments likes_count only when a new reaction is actually inserted', async () => {
    const query = jest.fn().mockResolvedValueOnce({ rowCount: 1, rows: [{ id: 'r1' }] }).mockResolvedValueOnce({});
    const repository = new ReactionsRepository({ query } as any);

    await repository.like('u1', 'a1');

    expect(query).toHaveBeenCalledTimes(2);
    expect(query.mock.calls[0][0]).toMatch(/INSERT INTO article_reactions/);
    expect(query.mock.calls[0][0]).toMatch(/ON CONFLICT \(user_id, article_id\) DO NOTHING/);
    expect(query.mock.calls[1][0]).toMatch(/UPDATE articles SET likes_count = likes_count \+ 1/);
    expect(query.mock.calls[1][1]).toEqual(['a1']);
  });

  it('like() is idempotent — a duplicate like does not touch likes_count', async () => {
    const query = jest.fn().mockResolvedValueOnce({ rowCount: 0, rows: [] });
    const repository = new ReactionsRepository({ query } as any);

    await repository.like('u1', 'a1');

    expect(query).toHaveBeenCalledTimes(1);
  });

  it('unlike() decrements likes_count (floored at 0) only when a row was actually removed', async () => {
    const query = jest.fn().mockResolvedValueOnce({ rowCount: 1, rows: [{ id: 'r1' }] }).mockResolvedValueOnce({});
    const repository = new ReactionsRepository({ query } as any);

    await repository.unlike('u1', 'a1');

    expect(query).toHaveBeenCalledTimes(2);
    expect(query.mock.calls[1][0]).toMatch(/GREATEST\(0, likes_count - 1\)/);
  });

  it('unlike() is idempotent — unliking a non-existent reaction does not touch likes_count', async () => {
    const query = jest.fn().mockResolvedValueOnce({ rowCount: 0, rows: [] });
    const repository = new ReactionsRepository({ query } as any);

    await repository.unlike('u1', 'a1');

    expect(query).toHaveBeenCalledTimes(1);
  });
});
