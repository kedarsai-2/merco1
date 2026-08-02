import { Module } from '@nestjs/common';
import { DatabaseModule } from '../database/database.module';
import { MandalsController } from './mandals.controller';
import { MandalsService } from './mandals.service';
import { MandalsRepository } from './mandals.repository';

@Module({
  imports: [DatabaseModule],
  controllers: [MandalsController],
  providers: [MandalsService, MandalsRepository],
  exports: [MandalsService],
})
export class MandalsModule {}
