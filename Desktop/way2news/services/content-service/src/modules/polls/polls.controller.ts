import { Body, Controller, Get, Param, Post, Query, Req } from '@nestjs/common';
import { Public } from '../../common/auth/public.decorator';
import { Roles } from '../../common/auth/roles.decorator';
import { AuthenticatedUser } from '../../common/auth/auth.types';
import { PollsService } from './polls.service';
import { CreatePollDto } from './dto/create-poll.dto';
import { CastVoteDto } from './dto/cast-vote.dto';
import { ListPollsQueryDto } from './dto/list-polls-query.dto';

@Controller('polls')
export class PollsController {
  constructor(private readonly pollsService: PollsService) {}

  @Roles('editor', 'admin')
  @Post()
  async create(
    @Body() dto: CreatePollDto,
    @Req() req: { user: AuthenticatedUser }
  ) {
    return this.pollsService.create(dto, req.user.sub);
  }

  @Public()
  @Get()
  async list(
    @Query() query: ListPollsQueryDto,
    @Req() req: { user?: AuthenticatedUser }
  ) {
    return this.pollsService.list(query, req.user?.sub);
  }

  @Public()
  @Get(':id')
  async getById(
    @Param('id') id: string,
    @Req() req: { user?: AuthenticatedUser }
  ) {
    return this.pollsService.getById(id, req.user?.sub);
  }

  @Roles('user', 'editor', 'admin')
  @Post(':id/votes')
  async vote(
    @Param('id') id: string,
    @Body() dto: CastVoteDto,
    @Req() req: { user: AuthenticatedUser }
  ) {
    return this.pollsService.castVote(id, dto.optionId, req.user.sub);
  }
}
