import { MandalsRepository } from './mandals.repository';

describe('MandalsRepository', () => {
  let query: jest.Mock;
  let repository: MandalsRepository;

  beforeEach(() => {
    query = jest.fn().mockResolvedValue({ rows: [] });
    repository = new MandalsRepository({ query } as any);
  });

  it('filters by active status and district id', async () => {
    await repository.listByDistrict('d1');
    const [sql, values] = query.mock.calls[0];
    expect(sql).toMatch(/is_active = TRUE/);
    expect(sql).toMatch(/district_id = \$1/);
    expect(values).toEqual(['d1']);
  });

  it('orders by name ascending', async () => {
    await repository.listByDistrict('d1');
    const [sql] = query.mock.calls[0];
    expect(sql).toMatch(/ORDER BY name ASC/);
  });

  it('maps localized name columns to camelCase', async () => {
    query.mockResolvedValueOnce({
      rows: [{ id: 'm1', name: 'Tenali', nameTe: 'తెనాలి', nameHi: null, districtId: 'd1', stateProvince: 'Andhra Pradesh' }],
    });
    const rows = await repository.listByDistrict('d1');
    expect(rows[0].nameTe).toBe('తెనాలి');
  });
});
