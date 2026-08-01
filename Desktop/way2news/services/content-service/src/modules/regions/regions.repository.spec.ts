import { RegionsRepository } from './regions.repository';

describe('RegionsRepository.listDistricts', () => {
  it('selects active regions with their real UUID ids', async () => {
    const query = jest.fn().mockResolvedValue({
      rows: [{ id: 'r1', name: 'Hyderabad Metro', city: 'Hyderabad', state: 'Telangana', languageCode: 'te' }]
    });
    const repository = new RegionsRepository({ query } as any);

    const districts = await repository.listDistricts();

    const [sql] = query.mock.calls[0];
    expect(sql).toMatch(/FROM regions/);
    expect(sql).toMatch(/WHERE active = TRUE/);
    expect(districts).toEqual([
      { id: 'r1', name: 'Hyderabad Metro', city: 'Hyderabad', state: 'Telangana', languageCode: 'te' }
    ]);
  });
});

describe('RegionsRepository.listStates', () => {
  it('derives a stable slug id from each distinct state name', async () => {
    const query = jest.fn().mockResolvedValue({ rows: [{ state_province: 'Andhra Pradesh' }] });
    const repository = new RegionsRepository({ query } as any);

    const states = await repository.listStates();

    const [sql] = query.mock.calls[0];
    expect(sql).toMatch(/SELECT DISTINCT state_province/);
    expect(states).toEqual([{ id: 'andhra-pradesh', name: 'Andhra Pradesh' }]);
  });
});
