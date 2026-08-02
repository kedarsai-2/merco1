import { Controller, Get, Param, ParseUUIDPipe, Query } from '@nestjs/common';
import { Public } from '../../common/auth/public.decorator';
import { JobsService } from './jobs.service';
import { ListJobsQueryDto } from './dto/list-jobs-query.dto';

@Controller('jobs')
export class JobsController {
  constructor(private readonly jobsService: JobsService) {}

  @Public()
  @Get()
  async list(@Query() query: ListJobsQueryDto) {
    return this.jobsService.list({
      category: query.category,
      stateId: query.stateId,
      page: query.page ?? 1,
      pageSize: query.pageSize ?? 20,
    });
  }

  @Public()
  @Get(':id')
  async findById(@Param('id', new ParseUUIDPipe()) id: string) {
    return this.jobsService.findById(id);
  }
}
