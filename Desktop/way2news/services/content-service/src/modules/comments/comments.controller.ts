import { Body, Controller, Get, Param, Post, Query, Req } from '@nestjs/common';
import { Public } from '../../common/auth/public.decorator';
import { AuthenticatedUser } from '../../common/auth/auth.types';
import { Roles } from '../../common/auth/roles.decorator';
import { CommentsService } from './comments.service';
import { CreateCommentDto } from './dto/create-comment.dto';

@Controller('articles/:articleId/comments')
export class CommentsController {
  constructor(private readonly commentsService: CommentsService) {}

  @Public()
  @Get()
  async list(
    @Param('articleId') articleId: string,
    @Query('limit') limit?: string,
    @Query('offset') offset?: string
  ) {
    return this.commentsService.getByArticle(
      articleId,
      limit ? parseInt(limit, 10) : undefined,
      offset ? parseInt(offset, 10) : undefined
    );
  }

  @Roles('user', 'editor', 'admin')
  @Post()
  async create(
    @Param('articleId') articleId: string,
    @Body() payload: CreateCommentDto,
    @Req() req: { user: AuthenticatedUser }
  ) {
    if (payload.articleId !== articleId) {
      payload.articleId = articleId;
    }
    return this.commentsService.create(
      articleId,
      req.user.sub,
      payload.body
    );
  }
}
