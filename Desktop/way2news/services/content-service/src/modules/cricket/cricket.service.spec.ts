import { NotFoundException } from '@nestjs/common';
import { CricketService } from './cricket.service';
import { MockCricketProvider } from './mock-cricket.provider';

describe('CricketService (mock provider)', () => {
  let service: CricketService;

  beforeEach(() => {
    service = new CricketService(new MockCricketProvider());
  });

  it('returns only sample-labelled matches', async () => {
    const matches = await service.listMatches();
    expect(matches.length).toBeGreaterThan(0);
    expect(matches.every((m) => m.isSampleData)).toBe(true);
  });

  it('filters by status', async () => {
    const live = await service.listMatches('live');
    expect(live.every((m) => m.status === 'live')).toBe(true);
  });

  it('throws NotFound for unknown match id', async () => {
    await expect(service.getMatch('nope')).rejects.toBeInstanceOf(NotFoundException);
  });
});
