import { Module } from '@nestjs/common';
import { DatabaseModule } from '../database/database.module';
import { PollsController } from './polls.controller';
import { PollsService } from './polls.service';
import { PollsRepository } from './polls.repository';

@Module({
  imports: [DatabaseModule],
  controllers: [PollsController],
  providers: [PollsService, PollsRepository],
  exports: [PollsService]
})
export class PollsModule {}
