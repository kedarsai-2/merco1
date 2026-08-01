import { Controller, Get, Query } from '@nestjs/common';
import { Public } from '../../common/auth/public.decorator';
import { RegionsService } from '../regions/regions.service';

@Controller('districts')
export class DistrictsController {
  constructor(private readonly regionsService: RegionsService) {}

  @Public()
  @Get()
  async list(@Query('state') state?: string) {
    const districts = await this.regionsService.listDistricts();
    if (!state) return districts;
    return districts.filter((d) => d.state?.toLowerCase() === state.toLowerCase());
  }
}
