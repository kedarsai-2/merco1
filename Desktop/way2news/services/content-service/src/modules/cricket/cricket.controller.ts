import { Controller, Get, Param, Query } from '@nestjs/common';
import { Public } from '../../common/auth/public.decorator';
import { CricketService } from './cricket.service';
import { ListMatchesQueryDto } from './dto/list-matches-query.dto';

@Controller('cricket')
export class CricketController {
  constructor(private readonly cricketService: CricketService) {}

  @Public()
  @Get('matches')
  async listMatches(@Query() query: ListMatchesQueryDto) {
    return this.cricketService.listMatches(query.status);
  }

  @Public()
  @Get('matches/:id')
  async getMatch(@Param('id') id: string) {
    return this.cricketService.getMatch(id);
  }
}
