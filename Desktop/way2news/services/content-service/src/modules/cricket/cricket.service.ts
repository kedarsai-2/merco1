import { Inject, Injectable, NotFoundException } from '@nestjs/common';
import {
  CRICKET_PROVIDER,
  CricketMatch,
  CricketMatchStatus,
  CricketProvider,
} from './cricket.interface';

@Injectable()
export class CricketService {
  constructor(
    @Inject(CRICKET_PROVIDER) private readonly provider: CricketProvider
  ) {}

  listMatches(status?: CricketMatchStatus): Promise<CricketMatch[]> {
    return this.provider.listMatches(status);
  }

  async getMatch(id: string): Promise<CricketMatch> {
    const match = await this.provider.getMatch(id);
    if (!match) throw new NotFoundException('Match not found');
    return match;
  }
}
