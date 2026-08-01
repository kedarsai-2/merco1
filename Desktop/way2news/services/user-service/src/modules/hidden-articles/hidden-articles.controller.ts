import { Body, Controller, Delete, Get, Param, Post, Query, Req, UseGuards } from '@nestjs/common';
import { JwtAuthGuard } from '../../common/auth/jwt-auth.guard';
import { Roles } from '../../common/auth/roles.decorator';
import { HiddenArticlesService } from './hidden-articles.service';
import { HideArticleDto } from './dto/hide-article.dto';
import { ListHiddenArticlesQueryDto } from './dto/list-hidden-articles-query.dto';

@Controller('users/me/hidden-articles')
@UseGuards(JwtAuthGuard)
export class HiddenArticlesController {
  constructor(private readonly hiddenArticlesService: HiddenArticlesService) {}

  @Roles('user', 'editor', 'admin')
  @Get()
  async list(@Req() req: { user: { sub: string } }, @Query() query: ListHiddenArticlesQueryDto) {
    return this.hiddenArticlesService.list(req.user.sub, query.limit, query.offset);
  }

  @Roles('user', 'editor', 'admin')
  @Post(':articleId')
  async hide(
    @Req() req: { user: { sub: string } },
    @Param('articleId') articleId: string,
    @Body() payload: HideArticleDto
  ) {
    return this.hiddenArticlesService.hide(req.user.sub, articleId, payload.reason);
  }

  @Roles('user', 'editor', 'admin')
  @Delete(':articleId')
  async unhide(@Req() req: { user: { sub: string } }, @Param('articleId') articleId: string) {
    await this.hiddenArticlesService.unhide(req.user.sub, articleId);
    return { removed: true };
  }
}
