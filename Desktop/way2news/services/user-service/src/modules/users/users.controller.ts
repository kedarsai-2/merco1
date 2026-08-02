import { Body, Controller, Delete, Get, Param, Patch, Post, Req, UseGuards } from '@nestjs/common';
import { Roles } from '../../common/auth/roles.decorator';
import { UsersService } from './users.service';
import { UpdateUserPreferencesDto } from './dto/update-user-preferences.dto';
import { RecordReadDto } from './dto/record-read.dto';
import { JwtAuthGuard } from '../../common/auth/jwt-auth.guard';

@Controller('users')
@UseGuards(JwtAuthGuard)
export class UsersController {
  constructor(private readonly usersService: UsersService) {}

  @Roles('user', 'editor', 'admin')
  @Get('me/history')
  async getHistory(@Req() req: { user: { sub: string } }) {
    return this.usersService.getReadHistory(req.user.sub, 20, 0);
  }

  @Roles('user', 'editor', 'admin')
  @Post('me/history')
  async recordHistory(
    @Req() req: { user: { sub: string } },
    @Body() body: RecordReadDto
  ) {
    await this.usersService.recordRead(
      req.user.sub,
      body.articleId,
      body.readDurationSeconds ?? 0
    );
    return { recorded: true };
  }

  @Roles('user', 'editor', 'admin')
  @Get('me')
  async getProfile(@Req() req: { user: { sub: string } }) {
    return this.usersService.findById(req.user.sub);
  }

  @Roles('user', 'editor', 'admin')
  @Patch('me')
  async updateProfile(@Req() req: { user: { sub: string } }, @Body() payload: UpdateUserPreferencesDto) {
    return this.usersService.updatePreferences(req.user.sub, payload);
  }

  // Explicit preferences route — the Flutter client's "Show fewer like this"
  // action PATCHes here with an updated suppressedCategorySlugs list.
  @Roles('user', 'editor', 'admin')
  @Patch('me/preferences')
  async updateMyPreferences(
    @Req() req: { user: { sub: string } },
    @Body() payload: UpdateUserPreferencesDto,
  ) {
    return this.usersService.updatePreferences(req.user.sub, payload);
  }

  // Thin wrappers around the existing `interests` preferences array — a
  // "followed topic" is just a category slug the user follows, and the
  // feed's feedType=followed reads the same field via that preference.
  @Roles('user', 'editor', 'admin')
  @Post('me/topics/:slug')
  async followTopic(@Req() req: { user: { sub: string } }, @Param('slug') slug: string) {
    return this.usersService.followTopic(req.user.sub, slug);
  }

  @Roles('user', 'editor', 'admin')
  @Delete('me/topics/:slug')
  async unfollowTopic(@Req() req: { user: { sub: string } }, @Param('slug') slug: string) {
    return this.usersService.unfollowTopic(req.user.sub, slug);
  }

  @Roles('user', 'editor', 'admin')
  @Get(':id')
  async findById(@Param('id') id: string) {
    return this.usersService.findById(id);
  }

  @Roles('user', 'editor', 'admin')
  @Patch(':id/preferences')
  updatePreferences(@Param('id') id: string, @Body() payload: UpdateUserPreferencesDto) {
    return this.usersService.updatePreferences(id, payload);
  }
}
