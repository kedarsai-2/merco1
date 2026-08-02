import {
  Body,
  Controller,
  Delete,
  Get,
  Param,
  Patch,
  Post,
  Req,
} from '@nestjs/common';
import { Public } from '../../common/auth/public.decorator';
import { Roles } from '../../common/auth/roles.decorator';
import { AuthenticatedUser } from '../../common/auth/auth.types';
import { LocalImpactsService } from './local-impacts.service';
import { CreateImpactDto } from './dto/create-impact.dto';
import { UpdateImpactDto } from './dto/update-impact.dto';

type Req = { user: AuthenticatedUser };

@Controller('articles/:id/impacts')
export class LocalImpactsController {
  constructor(private readonly service: LocalImpactsService) {}

  @Public()
  @Get()
  list(@Param('id') articleId: string) {
    return this.service.listActive(articleId);
  }

  @Roles('reporter', 'editor', 'admin', 'super_admin', 'user')
  @Post()
  create(@Param('id') articleId: string, @Body() dto: CreateImpactDto, @Req() req: Req) {
    return this.service.create(articleId, dto, req.user.sub, req.user.roles);
  }

  @Roles('reporter', 'editor', 'admin', 'super_admin', 'user')
  @Patch(':impactId')
  update(
    @Param('id') articleId: string,
    @Param('impactId') impactId: string,
    @Body() dto: UpdateImpactDto,
    @Req() req: Req,
  ) {
    return this.service.update(articleId, impactId, dto, req.user.sub, req.user.roles);
  }

  @Roles('reporter', 'editor', 'admin', 'super_admin', 'user')
  @Delete(':impactId')
  async delete(
    @Param('id') articleId: string,
    @Param('impactId') impactId: string,
    @Req() req: Req,
  ) {
    await this.service.delete(articleId, impactId, req.user.sub, req.user.roles);
    return { deleted: true };
  }
}
