import { Module } from '@nestjs/common';
import { DatabaseModule } from '../database/database.module';
import { PublishersController } from './publishers.controller';
import { PublishersService } from './publishers.service';
import { PublishersRepository } from './publishers.repository';

@Module({
  imports: [DatabaseModule],
  controllers: [PublishersController],
  providers: [PublishersService, PublishersRepository],
  exports: [PublishersService],
})
export class PublishersModule {}
