import { FeedRepository } from './feed.repository';
import { decodeFeedCursor, encodeFeedCursor } from './feed-cursor.util';

describe('FeedRepository.getFeed', () => {
  let query: jest.Mock;
  let repository: FeedRepository;

  beforeEach(() => {
    query = jest.fn().mockResolvedValue({ rows: [] });
    repository = new FeedRepository({ query } as any);
  });

  it('always filters on published status + not deleted + not future-scheduled, with no joins for a bare personalized query', async () => {
    await repository.getFeed({ feedType: 'personalized', limit: 20 });

    const [sql, values] = query.mock.calls[0];
    expect(sql).toMatch(/a\.status = 'published'/);
    expect(sql).toMatch(/a\.deleted_at IS NULL/);
    expect(sql).toMatch(/a\.published_at IS NOT NULL/);
    expect(sql).toMatch(/a\.published_at <= \$1::timestamptz/);
    expect(sql).not.toMatch(/JOIN regions/);
    expect(sql).not.toMatch(/JOIN categories/);
    expect(typeof values[0]).toBe('string');
    expect(values[values.length - 1]).toBe(21);
  });

  it('joins regions and filters by region_id when regionId is given', async () => {
    await repository.getFeed({ feedType: 'personalized', regionId: 'r1', limit: 20 });

    const [sql, values] = query.mock.calls[0];
    expect(sql).toMatch(/JOIN regions r ON r\.id = a\.region_id/);
    expect(sql).toMatch(/a\.region_id = \$2/);
    expect(values).toContain('r1');
  });

  it('joins categories and filters by category_id when categoryId is given', async () => {
    await repository.getFeed({ feedType: 'category', categoryId: 'c1', limit: 20 });

    const [sql, values] = query.mock.calls[0];
    expect(sql).toMatch(/a\.category_id = \$2/);
    expect(values).toContain('c1');
  });

  it('joins regions and filters by state_province when state is given', async () => {
    await repository.getFeed({ feedType: 'state', state: 'Telangana', limit: 20 });

    const [sql, values] = query.mock.calls[0];
    expect(sql).toMatch(/JOIN regions r ON r\.id = a\.region_id/);
    expect(sql).toMatch(/r\.state_province ILIKE \$2/);
    expect(values).toContain('Telangana');
  });

  it('joins categories and filters by slug when interests are given', async () => {
    await repository.getFeed({ feedType: 'followed', interests: ['politics', 'sports'], limit: 20 });

    const [sql, values] = query.mock.calls[0];
    expect(sql).toMatch(/JOIN categories c ON c\.id = a\.category_id/);
    expect(sql).toMatch(/c\.slug = ANY\(\$2\)/);
    expect(values).toContainEqual(['politics', 'sports']);
  });

  it('filters to articles with a ready video asset when feedType=video', async () => {
    await repository.getFeed({ feedType: 'video', limit: 20 });

    const [sql] = query.mock.calls[0];
    expect(sql).toMatch(/media_assets ma/);
    expect(sql).toMatch(/ma\.type = 'video'/);
    expect(sql).toMatch(/ma\.status = 'ready'/);
  });

  it('excludes articles the caller has hidden, only when authenticated', async () => {
    await repository.getFeed({ feedType: 'personalized', userId: 'u1', limit: 20 });
    const [sqlAuthed, valuesAuthed] = query.mock.calls[0];
    expect(sqlAuthed).toMatch(/NOT EXISTS[\s\S]*hidden_articles h/);
    expect(valuesAuthed).toContain('u1');

    query.mockClear();
    await repository.getFeed({ feedType: 'personalized', limit: 20 });
    const [sqlGuest] = query.mock.calls[0];
    expect(sqlGuest).not.toMatch(/hidden_articles/);
  });

  it('orders by score desc then id desc for deterministic tie-breaking', async () => {
    await repository.getFeed({ feedType: 'personalized', limit: 20 });
    const [sql] = query.mock.calls[0];
    expect(sql).toMatch(/ORDER BY score DESC, id DESC/);
  });

  it('joins article_reactions and returns isLiked=true for authenticated user', async () => {
    await repository.getFeed({ feedType: 'personalized', userId: 'u1', limit: 20 });
    const [sql, values] = query.mock.calls[0];
    expect(sql).toMatch(/LEFT JOIN article_reactions ar ON ar\.article_id = a\.id AND ar\.user_id = \$\d+/);
    expect(sql).toMatch(/ar\.id IS NOT NULL/);
    // userId pushed once for hidden_articles and once for the reactions join
    expect(values.filter((v: unknown) => v === 'u1')).toHaveLength(2);
  });

  it('does not join article_reactions for guests', async () => {
    await repository.getFeed({ feedType: 'personalized', limit: 20 });
    const [sql] = query.mock.calls[0];
    expect(sql).not.toMatch(/article_reactions/);
    expect(sql).toMatch(/false AS "isLiked"/);
  });

  it('includes isLiked in the returned FeedArticle (from row spread)', async () => {
    query.mockResolvedValueOnce({
      rows: [{ id: 'a1', score: 50, isLiked: true, title: 'T', slug: 's', excerpt: null, status: 'published', breaking: false, featured: false, regionId: 'r1', categoryId: 'c1', publishedAt: null, createdAt: '2026-01-01' }]
    });
    const page = await repository.getFeed({ feedType: 'personalized', userId: 'u1', limit: 20 });
    expect(page.articles[0].isLiked).toBe(true);
  });

  it('projects verificationState and isDeveloping from articles trust columns', async () => {
    await repository.getFeed({ feedType: 'personalized', limit: 20 });
    const [sql] = query.mock.calls[0];
    expect(sql).toMatch(/a\.verification_state AS "verificationState"/);
    expect(sql).toMatch(/a\.is_developing AS "isDeveloping"/);
  });

  it('passes verificationState through on returned FeedArticle', async () => {
    query.mockResolvedValueOnce({
      rows: [{
        id: 'a1', score: 50, isLiked: false, title: 'T', slug: 's', excerpt: null,
        status: 'published', breaking: false, featured: false, regionId: 'r1',
        categoryId: 'c1', publishedAt: null, createdAt: '2026-01-01',
        verificationState: 'VERIFIED_SOURCE', isDeveloping: true,
      }]
    });
    const page = await repository.getFeed({ feedType: 'personalized', limit: 20 });
    expect(page.articles[0].verificationState).toBe('VERIFIED_SOURCE');
    expect(page.articles[0].isDeveloping).toBe(true);
  });

  it('reuses the cursor-frozen asOf and adds a keyset predicate when a cursor is supplied', async () => {
    const cursor = encodeFeedCursor({ v: 1, asOf: '2026-01-01T00:00:00.000Z', score: 42, id: '11111111-1111-1111-1111-111111111111' });

    await repository.getFeed({ feedType: 'personalized', cursor, limit: 20 });

    const [sql, values] = query.mock.calls[0];
    expect(values[0]).toBe('2026-01-01T00:00:00.000Z');
    expect(sql).toMatch(/score < \$\d+ OR \(score = \$\d+ AND id < \$\d+\)/);
    expect(values).toContain(42);
    expect(values).toContain('11111111-1111-1111-1111-111111111111');
  });

  it('rejects a malformed cursor', async () => {
    await expect(repository.getFeed({ feedType: 'personalized', cursor: 'not-a-real-cursor', limit: 20 })).rejects.toThrow();
  });

  it('returns a nextCursor that decodes back to the last row when more results remain', async () => {
    query.mockResolvedValueOnce({
      rows: [
        { id: '11111111-1111-1111-1111-111111111111', score: 90, title: 'A' },
        { id: '22222222-2222-2222-2222-222222222222', score: 80, title: 'B' }
      ]
    });

    const page = await repository.getFeed({ feedType: 'personalized', limit: 1 });

    expect(page.articles).toHaveLength(1);
    expect(page.articles[0].recommendationScore).toBe(90);
    expect(page.nextCursor).not.toBeNull();
    const decoded = decodeFeedCursor(page.nextCursor as string);
    expect(decoded.id).toBe('11111111-1111-1111-1111-111111111111');
    expect(decoded.score).toBe(90);
  });

  it('returns a null nextCursor when no more results remain', async () => {
    query.mockResolvedValueOnce({ rows: [{ id: '1', score: 1 }] });
    const page = await repository.getFeed({ feedType: 'personalized', limit: 20 });
    expect(page.nextCursor).toBeNull();
  });
});

describe('FeedRepository.getBreaking', () => {
  it('filters to breaking = TRUE', async () => {
    const query = jest.fn().mockResolvedValue({ rows: [] });
    const repository = new FeedRepository({ query } as any);

    await repository.getBreaking({ limit: 20 });

    const [sql] = query.mock.calls[0];
    expect(sql).toMatch(/a\.breaking = TRUE/);
  });
});

describe('FeedRepository.getTrending', () => {
  it('ranks by an engagement-decayed score', async () => {
    const query = jest.fn().mockResolvedValue({ rows: [] });
    const repository = new FeedRepository({ query } as any);

    await repository.getTrending({ limit: 20 });

    const [sql] = query.mock.calls[0];
    expect(sql).toMatch(/views_count/);
    expect(sql).toMatch(/likes_count/);
    expect(sql).toMatch(/comments_count/);
  });
});

describe('FeedRepository.recordRead', () => {
  it('writes to the canonical article_reads table', async () => {
    const query = jest.fn().mockResolvedValue({ rows: [] });
    const repository = new FeedRepository({ query } as any);

    await repository.recordRead({ userId: 'u1', articleId: 'a1', readDurationSeconds: 30 });

    const [sql, values] = query.mock.calls[0];
    expect(sql).toMatch(/INSERT INTO article_reads/);
    expect(values).toEqual(['u1', 'a1', 30]);
  });
});
