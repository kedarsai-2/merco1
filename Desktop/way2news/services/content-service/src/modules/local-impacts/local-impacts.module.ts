import { Module } from '@nestjs/common';
import { DatabaseModule } from '../database/database.module';
import { LocalImpactsController } from './local-impacts.controller';
import { LocalImpactsService } from './local-impacts.service';
import { LocalImpactsRepository } from './local-impacts.repository';
import { ArticlesRepository } from '../articles/articles.repository';

@Module({
  imports: [DatabaseModule],
  controllers: [LocalImpactsController],
  providers: [LocalImpactsService, LocalImpactsRepository, ArticlesRepository],
  exports: [LocalImpactsService],
})
export class LocalImpactsModule {}
