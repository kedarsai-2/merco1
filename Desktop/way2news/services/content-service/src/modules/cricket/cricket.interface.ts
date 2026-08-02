export type CricketMatchStatus = 'live' | 'recent' | 'upcoming';

export type CricketTeam = {
  name: string;
  shortName: string;
  score: string | null;
  overs: string | null;
};

export type CricketMatch = {
  id: string;
  status: CricketMatchStatus;
  series: string;
  format: string;
  venue: string;
  startTime: string;
  teamA: CricketTeam;
  teamB: CricketTeam;
  statusText: string;
  /** True when the data is illustrative sample data, not a licensed live feed. */
  isSampleData: boolean;
};

export const CRICKET_PROVIDER = Symbol('CRICKET_PROVIDER');

/**
 * Data contract every cricket score source must satisfy. Swapping the DI
 * binding for CRICKET_PROVIDER (mock -> licensed provider) is the only change
 * needed to go from sample data to real live scores.
 */
export interface CricketProvider {
  listMatches(status?: CricketMatchStatus): Promise<CricketMatch[]>;
  getMatch(id: string): Promise<CricketMatch | null>;
}
