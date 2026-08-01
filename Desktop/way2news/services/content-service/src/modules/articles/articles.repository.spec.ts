import { ArticlesRepository } from './articles.repository';
import { decodeArticleCursor, encodeArticleCursor } from './article-cursor.util';

describe('ArticlesRepository.list', () => {
  let query: jest.Mock;
  let repository: ArticlesRepository;

  beforeEach(() => {
    query = jest.fn().mockResolvedValue({ rows: [] });
    repository = new ArticlesRepository({ query } as any);
  });

  it('always excludes soft-deleted and future-scheduled articles, with no joins when no personalization filters are given', async () => {
    await repository.list({ status: 'published', limit: 20 });

    const [sql, values] = query.mock.calls[0];
    expect(sql).not.toMatch(/JOIN regions/);
    expect(sql).not.toMatch(/JOIN categories/);
    expect(sql).toMatch(/a\.deleted_at IS NULL/);
    expect(sql).toMatch(/a\.published_at IS NULL OR a\.published_at <= NOW\(\)/);
    expect(sql).toMatch(/a\.status = \$1/);
    expect(values).toEqual(['published', 21]);
  });

  it('joins regions and filters by language_code when languages are given', async () => {
    await repository.list({ languages: ['en', 'te'], limit: 20 });

    const [sql, values] = query.mock.calls[0];
    expect(sql).toMatch(/JOIN regions r ON r\.id = a\.region_id/);
    expect(sql).toMatch(/r\.language_code = ANY\(\$1\)/);
    expect(values).toEqual([['en', 'te'], 21]);
  });

  it('joins regions and filters case-insensitively by city when district is given', async () => {
    await repository.list({ district: 'Guntur', limit: 20 });

    const [sql, values] = query.mock.calls[0];
    expect(sql).toMatch(/JOIN regions r ON r\.id = a\.region_id/);
    expect(sql).toMatch(/r\.city ILIKE \$1/);
    expect(values).toEqual(['Guntur', 21]);
  });

  it('joins categories and filters by slug when interests are given', async () => {
    await repository.list({ interests: ['politics', 'sports'], limit: 20 });

    const [sql, values] = query.mock.calls[0];
    expect(sql).toMatch(/JOIN categories c ON c\.id = a\.category_id/);
    expect(sql).toMatch(/c\.slug = ANY\(\$1\)/);
    expect(values).toEqual([['politics', 'sports'], 21]);
  });

  it('combines all filters into a single WHERE clause with both joins', async () => {
    await repository.list({
      status: 'published',
      regionId: '44444444-4444-4444-4444-444444444444',
      languages: ['en'],
      district: 'Guntur',
      interests: ['politics'],
      limit: 10,
    });

    const [sql, values] = query.mock.calls[0];
    expect(sql).toMatch(/JOIN regions r ON r\.id = a\.region_id/);
    expect(sql).toMatch(/JOIN categories c ON c\.id = a\.category_id/);
    expect(values).toEqual([
      'published',
      '44444444-4444-4444-4444-444444444444',
      ['en'],
      'Guntur',
      ['politics'],
      11,
    ]);
  });

  it('orders by created_at then id for deterministic tie-breaking', async () => {
    await repository.list({ limit: 20 });
    const [sql] = query.mock.calls[0];
    expect(sql).toMatch(/ORDER BY a\.created_at DESC, a\.id DESC/);
  });

  it('decodes an opaque cursor into a keyset predicate', async () => {
    const cursor = encodeArticleCursor({
      v: 1,
      createdAt: '2026-01-01T00:00:00.000Z',
      id: '11111111-1111-1111-1111-111111111111',
    });

    await repository.list({ cursor, limit: 20 });

    const [sql, values] = query.mock.calls[0];
    expect(sql).toMatch(/a\.created_at < \$\d+ OR \(a\.created_at = \$\d+ AND a\.id < \$\d+\)/);
    expect(values).toContain('2026-01-01T00:00:00.000Z');
    expect(values).toContain('11111111-1111-1111-1111-111111111111');
  });

  it('rejects a malformed cursor', async () => {
    await expect(repository.list({ cursor: 'not-a-real-cursor', limit: 20 })).rejects.toThrow();
  });

  it('paginates using limit+1, and reports an opaque nextCursor that decodes back to the last row when more rows exist', async () => {
    const rows = Array.from({ length: 6 }, (_, i) => ({
      id: `1111111${i}-1111-1111-1111-11111111111${i}`,
      createdAt: `2025-01-0${i + 1}T00:00:00.000Z`,
    }));
    query.mockResolvedValueOnce({ rows });

    const result = await repository.list({ limit: 5 });

    expect(query.mock.calls[0][0]).toMatch(/LIMIT \$\d+/);
    expect(query.mock.calls[0][1][query.mock.calls[0][1].length - 1]).toBe(6);
    expect(result.articles).toHaveLength(5);
    expect(result.nextCursor).not.toBeNull();
    const decoded = decodeArticleCursor(result.nextCursor as string);
    expect(decoded.id).toBe(rows[4].id);
    expect(decoded.createdAt).toBe(rows[4].createdAt);
  });

  it('reports a null nextCursor when no more rows exist', async () => {
    query.mockResolvedValueOnce({ rows: [{ id: '11111111-1111-1111-1111-111111111111', createdAt: '2025-01-01T00:00:00.000Z' }] });
    const result = await repository.list({ limit: 20 });
    expect(result.nextCursor).toBeNull();
  });
});

describe('ArticlesRepository.findById', () => {
  it('excludes soft-deleted and future-scheduled articles', async () => {
    const query = jest.fn().mockResolvedValue({ rows: [] });
    const repository = new ArticlesRepository({ query } as any);

    await repository.findById('a1');

    const [sql, values] = query.mock.calls[0];
    expect(sql).toMatch(/a\.deleted_at IS NULL/);
    expect(sql).toMatch(/a\.published_at IS NULL OR a\.published_at <= NOW\(\)/);
    expect(values).toEqual(['a1']);
  });

  it('LEFT JOINs article_reactions and returns isLiked when likedByUserId is provided', async () => {
    const query = jest.fn().mockResolvedValue({ rows: [{ id: 'a1', isLiked: true }] });
    const repository = new ArticlesRepository({ query } as any);

    await repository.findById('a1', 'u1');

    const [sql, values] = query.mock.calls[0];
    expect(sql).toMatch(/LEFT JOIN article_reactions ar ON ar\.article_id = a\.id AND ar\.user_id = \$2/);
    expect(sql).toMatch(/ar\.id IS NOT NULL/);
    expect(values).toEqual(['a1', 'u1']);
  });

  it('returns false AS isLiked when no likedByUserId (guest)', async () => {
    const query = jest.fn().mockResolvedValue({ rows: [{ id: 'a1', isLiked: false }] });
    const repository = new ArticlesRepository({ query } as any);

    await repository.findById('a1');

    const [sql] = query.mock.calls[0];
    expect(sql).toMatch(/false AS "isLiked"/);
    expect(sql).not.toMatch(/article_reactions/);
  });
});

describe('ArticlesRepository.list — isLiked', () => {
  it('LEFT JOINs article_reactions when likedByUserId is provided', async () => {
    const query = jest.fn().mockResolvedValue({ rows: [] });
    const repository = new ArticlesRepository({ query } as any);

    await repository.list({ limit: 20, likedByUserId: 'u1' });

    const [sql, values] = query.mock.calls[0];
    expect(sql).toMatch(/LEFT JOIN article_reactions ar ON ar\.article_id = a\.id AND ar\.user_id = \$\d+/);
    expect(sql).toMatch(/ar\.id IS NOT NULL/);
    expect(values).toContain('u1');
  });

  it('uses false AS isLiked when no likedByUserId (guest list)', async () => {
    const query = jest.fn().mockResolvedValue({ rows: [] });
    const repository = new ArticlesRepository({ query } as any);

    await repository.list({ status: 'published', limit: 20 });

    const [sql] = query.mock.calls[0];
    expect(sql).toMatch(/false AS "isLiked"/);
    expect(sql).not.toMatch(/article_reactions/);
  });
});
