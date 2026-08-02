import { Injectable } from '@nestjs/common';
import {
  CricketMatch,
  CricketMatchStatus,
  CricketProvider,
} from './cricket.interface';

/**
 * Development stand-in for a licensed cricket data feed. Returns clearly
 * labelled sample fixtures (isSampleData: true) with neutral placeholder
 * teams — never real live scores. Replace by binding a licensed provider to
 * CRICKET_PROVIDER in cricket.module.ts.
 */
@Injectable()
export class MockCricketProvider implements CricketProvider {
  private readonly matches: CricketMatch[] = [
    {
      id: 'sample-live-1',
      status: 'live',
      series: 'Sample One-Day Series',
      format: 'ODI',
      venue: 'Sample Stadium',
      startTime: new Date().toISOString(),
      teamA: { name: 'Team Alpha', shortName: 'ALP', score: '182/4', overs: '34.2' },
      teamB: { name: 'Team Bravo', shortName: 'BRV', score: null, overs: null },
      statusText: 'Sample data — live scores require a licensed provider',
      isSampleData: true,
    },
    {
      id: 'sample-recent-1',
      status: 'recent',
      series: 'Sample T20 Cup',
      format: 'T20',
      venue: 'Sample Arena',
      startTime: new Date(Date.now() - 86_400_000).toISOString(),
      teamA: { name: 'Team Charlie', shortName: 'CHR', score: '156/7', overs: '20' },
      teamB: { name: 'Team Delta', shortName: 'DLT', score: '157/5', overs: '19.1' },
      statusText: 'Sample data — final result illustrative only',
      isSampleData: true,
    },
    {
      id: 'sample-upcoming-1',
      status: 'upcoming',
      series: 'Sample Test Championship',
      format: 'Test',
      venue: 'Sample Ground',
      startTime: new Date(Date.now() + 172_800_000).toISOString(),
      teamA: { name: 'Team Echo', shortName: 'ECH', score: null, overs: null },
      teamB: { name: 'Team Foxtrot', shortName: 'FOX', score: null, overs: null },
      statusText: 'Sample data — scheduled fixture placeholder',
      isSampleData: true,
    },
  ];

  async listMatches(status?: CricketMatchStatus): Promise<CricketMatch[]> {
    if (!status) return this.matches;
    return this.matches.filter((match) => match.status === status);
  }

  async getMatch(id: string): Promise<CricketMatch | null> {
    return this.matches.find((match) => match.id === id) ?? null;
  }
}
