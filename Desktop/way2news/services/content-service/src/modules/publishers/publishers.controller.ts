import { Body, Controller, Get, Param, Patch, Post } from '@nestjs/common';
import { Roles } from '../../common/auth/roles.decorator';
import { PublishersService } from './publishers.service';
import { CreatePublisherDto } from './dto/create-publisher.dto';
import { UpdatePublisherDto } from './dto/update-publisher.dto';

@Controller('publishers')
export class PublishersController {
  constructor(private readonly publishersService: PublishersService) {}

  @Roles('admin', 'super_admin')
  @Get()
  list() {
    return this.publishersService.list();
  }

  @Roles('admin', 'super_admin')
  @Get(':id')
  findById(@Param('id') id: string) {
    return this.publishersService.findById(id);
  }

  @Roles('admin', 'super_admin')
  @Post()
  create(@Body() dto: CreatePublisherDto) {
    return this.publishersService.create(dto);
  }

  @Roles('admin', 'super_admin')
  @Patch(':id')
  update(@Param('id') id: string, @Body() dto: UpdatePublisherDto) {
    return this.publishersService.update(id, dto);
  }
}
