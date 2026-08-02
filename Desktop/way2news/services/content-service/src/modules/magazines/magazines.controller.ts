import { Controller, Get, Param, ParseUUIDPipe } from '@nestjs/common';
import { Public } from '../../common/auth/public.decorator';
import { MagazinesService } from './magazines.service';

@Controller('magazines')
export class MagazinesController {
  constructor(private readonly magazinesService: MagazinesService) {}

  @Public()
  @Get()
  async listShelf() {
    return this.magazinesService.listShelf();
  }

  @Public()
  @Get(':slug')
  async listEditions(@Param('slug') slug: string) {
    return this.magazinesService.listEditions(slug);
  }

  @Public()
  @Get(':slug/:editionId')
  async getEdition(
    @Param('slug') slug: string,
    @Param('editionId', new ParseUUIDPipe()) editionId: string
  ) {
    return this.magazinesService.getEdition(slug, editionId);
  }
}
