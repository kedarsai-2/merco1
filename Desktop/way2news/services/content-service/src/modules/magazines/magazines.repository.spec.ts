import { MagazinesRepository } from './magazines.repository';

describe('MagazinesRepository', () => {
  let query: jest.Mock;
  let repository: MagazinesRepository;

  beforeEach(() => {
    query = jest.fn().mockResolvedValue({ rows: [] });
    repository = new MagazinesRepository({ query } as any);
  });

  it('shelf returns latest published edition per magazine slug', async () => {
    await repository.listShelf();
    const [sql] = query.mock.calls[0];
    expect(sql).toMatch(/DISTINCT ON \(magazine_slug\)/);
    expect(sql).toMatch(/is_published = TRUE/);
    expect(sql).toMatch(/edition_date DESC/);
  });

  it('getEdition returns null when the edition is absent', async () => {
    query.mockResolvedValueOnce({ rows: [] });
    const result = await repository.getEdition('business', 'e1');
    expect(result).toBeNull();
  });

  it('getEdition only includes published, non-deleted articles', async () => {
    query
      .mockResolvedValueOnce({ rows: [{ id: 'e1', magazineSlug: 'business', title: 'T', editionDate: '2026-08-01', coverImageUrl: null, summary: null, language: 'te' }] })
      .mockResolvedValueOnce({ rows: [] });
    await repository.getEdition('business', 'e1');
    const [articlesSql] = query.mock.calls[1];
    expect(articlesSql).toMatch(/a\.status = 'published'/);
    expect(articlesSql).toMatch(/a\.deleted_at IS NULL/);
  });
});
