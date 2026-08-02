import { LocalitiesRepository } from './localities.repository';

describe('LocalitiesRepository', () => {
  let query: jest.Mock;
  let repository: LocalitiesRepository;

  beforeEach(() => {
    query = jest.fn().mockResolvedValue({ rows: [] });
    repository = new LocalitiesRepository({ query } as any);
  });

  it('filters by active status and mandal id', async () => {
    await repository.listByMandal('m1');
    const [sql, values] = query.mock.calls[0];
    expect(sql).toMatch(/is_active = TRUE/);
    expect(sql).toMatch(/mandal_id = \$1/);
    expect(values).toEqual(['m1']);
  });

  it('orders by name ascending', async () => {
    await repository.listByMandal('m1');
    const [sql] = query.mock.calls[0];
    expect(sql).toMatch(/ORDER BY name ASC/);
  });
});
