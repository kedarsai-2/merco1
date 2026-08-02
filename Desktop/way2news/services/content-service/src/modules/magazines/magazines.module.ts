import { Module } from '@nestjs/common';
import { DatabaseModule } from '../database/database.module';
import { MagazinesController } from './magazines.controller';
import { MagazinesService } from './magazines.service';
import { MagazinesRepository } from './magazines.repository';

@Module({
  imports: [DatabaseModule],
  controllers: [MagazinesController],
  providers: [MagazinesService, MagazinesRepository],
  exports: [MagazinesService],
})
export class MagazinesModule {}
