import { Controller, Get } from '@nestjs/common';
import { Public } from '../../common/auth/public.decorator';
import { RegionsService } from './regions.service';

@Controller('states')
export class StatesController {
  constructor(private readonly regionsService: RegionsService) {}

  @Public()
  @Get()
  list() {
    return this.regionsService.listStates();
  }
}
