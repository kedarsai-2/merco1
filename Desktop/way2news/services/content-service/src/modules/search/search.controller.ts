import { Controller, Get, Query, Req } from '@nestjs/common';
import { Public } from '../../common/auth/public.decorator';
import { AuthenticatedUser } from '../../common/auth/auth.types';
import { SearchService } from './search.service';

@Controller('search')
export class SearchController {
  constructor(private readonly searchService: SearchService) {}

  @Public()
  @Get()
  search(
    @Query() query: { q: string; regionId?: string; limit?: string; cursor?: string },
    @Req() req: { user?: AuthenticatedUser }
  ) {
    return this.searchService.search({
      query: query.q,
      regionId: query.regionId,
      limit: query.limit ? Number(query.limit) : 20,
      cursor: query.cursor,
      likedByUserId: req.user?.sub,
    });
  }

  @Public()
  @Get('suggestions')
  suggestions(@Query('q') q: string, @Query('limit') limit?: string) {
    return this.searchService.suggestions(q, limit ? Number(limit) : 5);
  }
}
