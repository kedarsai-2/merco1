import { Controller, Get, Query } from '@nestjs/common';
import { Public } from '../../common/auth/public.decorator';
import { MandalsService } from './mandals.service';
import { ListMandalsQueryDto } from './dto/list-mandals-query.dto';

@Controller('mandals')
export class MandalsController {
  constructor(private readonly mandalsService: MandalsService) {}

  @Public()
  @Get()
  async list(@Query() query: ListMandalsQueryDto) {
    return this.mandalsService.listByDistrict(query.districtId);
  }
}
