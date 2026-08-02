import { Controller, Get, Query } from '@nestjs/common';
import { Public } from '../../common/auth/public.decorator';
import { LocalitiesService } from './localities.service';
import { ListLocalitiesQueryDto } from './dto/list-localities-query.dto';

@Controller('localities')
export class LocalitiesController {
  constructor(private readonly localitiesService: LocalitiesService) {}

  @Public()
  @Get()
  async list(@Query() query: ListLocalitiesQueryDto) {
    return this.localitiesService.listByMandal(query.mandalId);
  }
}
