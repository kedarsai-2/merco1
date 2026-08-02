import { Module } from '@nestjs/common';
import { DatabaseModule } from '../database/database.module';
import { LocalitiesController } from './localities.controller';
import { LocalitiesService } from './localities.service';
import { LocalitiesRepository } from './localities.repository';

@Module({
  imports: [DatabaseModule],
  controllers: [LocalitiesController],
  providers: [LocalitiesService, LocalitiesRepository],
  exports: [LocalitiesService],
})
export class LocalitiesModule {}
