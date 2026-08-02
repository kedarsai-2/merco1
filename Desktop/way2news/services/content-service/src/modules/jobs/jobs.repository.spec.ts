import { JobsRepository } from './jobs.repository';

describe('JobsRepository', () => {
  let query: jest.Mock;
  let repository: JobsRepository;

  beforeEach(() => {
    query = jest.fn().mockResolvedValue({ rows: [] });
    repository = new JobsRepository({ query } as any);
  });

  it('excludes expired listings (deadline in the past) and inactive rows', async () => {
    await repository.list({ page: 1, pageSize: 20 });
    const [sql] = query.mock.calls[0];
    expect(sql).toMatch(/is_active = TRUE/);
    expect(sql).toMatch(/apply_end_date >= CURRENT_DATE/);
  });

  it('sorts by soonest deadline first', async () => {
    await repository.list({ page: 1, pageSize: 20 });
    const [sql] = query.mock.calls[0];
    expect(sql).toMatch(/ORDER BY apply_end_date ASC/);
  });

  it('filters by category and state when supplied', async () => {
    await repository.list({ category: 'railway', stateId: 's1', page: 2, pageSize: 10 });
    const [sql, values] = query.mock.calls[0];
    expect(sql).toMatch(/category = \$1/);
    expect(sql).toMatch(/state_id = \$2/);
    expect(values).toContain('railway');
    expect(values).toContain('s1');
    // offset = (page-1)*pageSize = 10
    expect(values).toContain(10);
  });

  it('findById returns null when no row', async () => {
    const result = await repository.findById('missing');
    expect(result).toBeNull();
  });
});
