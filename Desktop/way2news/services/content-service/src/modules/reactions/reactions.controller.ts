import { Controller, Delete, Param, Post, Req } from '@nestjs/common';
import { AuthenticatedUser } from '../../common/auth/auth.types';
import { Roles } from '../../common/auth/roles.decorator';
import { ReactionsService } from './reactions.service';

@Controller('articles')
export class ReactionsController {
  constructor(private readonly reactionsService: ReactionsService) {}

  @Roles('user', 'editor', 'admin')
  @Post(':id/reactions')
  like(@Param('id') id: string, @Req() req: { user: AuthenticatedUser }) {
    return this.reactionsService.like(req.user.sub, id);
  }

  @Roles('user', 'editor', 'admin')
  @Delete(':id/reactions')
  unlike(@Param('id') id: string, @Req() req: { user: AuthenticatedUser }) {
    return this.reactionsService.unlike(req.user.sub, id);
  }
}
