import { CategoriesRepository } from './categories.repository';

describe('CategoriesRepository.list', () => {
  it('selects only active categories ordered by sort_order then name', async () => {
    const query = jest.fn().mockResolvedValue({
      rows: [{ id: 'c1', name: 'Politics', slug: 'politics', parentId: null, sortOrder: 0 }]
    });
    const repository = new CategoriesRepository({ query } as any);

    const categories = await repository.list();

    const [sql] = query.mock.calls[0];
    expect(sql).toMatch(/FROM categories/);
    expect(sql).toMatch(/WHERE active = TRUE/);
    expect(sql).toMatch(/ORDER BY sort_order ASC, name ASC/);
    expect(categories).toEqual([{ id: 'c1', name: 'Politics', slug: 'politics', parentId: null, sortOrder: 0 }]);
  });
});
