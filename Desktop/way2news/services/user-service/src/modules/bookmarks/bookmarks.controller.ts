import { Body, Controller, Delete, Get, Param, Post, Query, Req, UseGuards } from '@nestjs/common';
import { JwtAuthGuard } from '../../common/auth/jwt-auth.guard';
import { Roles } from '../../common/auth/roles.decorator';
import { BookmarksService } from './bookmarks.service';
import { AddBookmarkDto } from './dto/add-bookmark.dto';
import { ListBookmarksQueryDto } from './dto/list-bookmarks-query.dto';

@Controller('users/me/bookmarks')
@UseGuards(JwtAuthGuard)
export class BookmarksController {
  constructor(private readonly bookmarksService: BookmarksService) {}

  @Roles('user', 'editor', 'admin')
  @Get()
  async listBookmarks(
    @Req() req: { user: { sub: string } },
    @Query() query: ListBookmarksQueryDto
  ) {
    return this.bookmarksService.getBookmarks(
      req.user.sub,
      query.limit,
      query.offset
    );
  }

  @Roles('user', 'editor', 'admin')
  @Post()
  async addBookmark(
    @Req() req: { user: { sub: string } },
    @Body() payload: AddBookmarkDto
  ) {
    return this.bookmarksService.addBookmark(req.user.sub, payload.articleId);
  }

  @Roles('user', 'editor', 'admin')
  @Delete(':articleId')
  async removeBookmark(
    @Req() req: { user: { sub: string } },
    @Param('articleId') articleId: string
  ) {
    await this.bookmarksService.removeBookmark(req.user.sub, articleId);
    return { removed: true };
  }
}
