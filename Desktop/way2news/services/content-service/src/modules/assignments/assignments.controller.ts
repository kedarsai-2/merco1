import { Body, Controller, Get, Param, Patch, Post, Query, Req } from '@nestjs/common';
import { Roles } from '../../common/auth/roles.decorator';
import { AuthenticatedUser } from '../../common/auth/auth.types';
import { CreateAssignmentDto } from './dto/create-assignment.dto';
import { AssignmentsService } from './assignments.service';

@Controller('assignments')
export class AssignmentsController {
  constructor(private readonly assignmentsService: AssignmentsService) {}

  @Roles('editor', 'admin')
  @Post()
  create(@Body() payload: CreateAssignmentDto, @Req() req: { user: AuthenticatedUser }) {
    return this.assignmentsService.create(req.user.sub, payload);
  }

  @Roles('user', 'reporter', 'editor', 'admin')
  @Get()
  list(
    @Req() req: { user: AuthenticatedUser },
    @Query('limit') limit?: string
  ) {
    const parsedLimit = limit ? parseInt(limit, 10) : undefined;
    return this.assignmentsService
      .listForUser(req.user.sub, req.user.roles)
      .then((items) => (parsedLimit ? items.slice(0, parsedLimit) : items));
  }

  @Roles('user', 'reporter', 'editor', 'admin')
  @Get(':id')
  get(@Param('id') id: string, @Req() req: { user: AuthenticatedUser }) {
    return this.assignmentsService.getForUser(req.user.sub, req.user.roles, id);
  }

  @Roles('user', 'reporter')
  @Patch(':id/accept')
  accept(@Param('id') id: string, @Req() req: { user: AuthenticatedUser }) {
    return this.assignmentsService.accept(req.user.sub, id);
  }

  @Roles('user', 'reporter')
  @Patch(':id/decline')
  decline(@Param('id') id: string, @Req() req: { user: AuthenticatedUser }) {
    return this.assignmentsService.decline(req.user.sub, id);
  }
}
