import { Module } from '@nestjs/common';
import { DatabaseModule } from '../database/database.module';
import { HiddenArticlesController } from './hidden-articles.controller';
import { HiddenArticlesService } from './hidden-articles.service';
import { HiddenArticlesRepository } from './hidden-articles.repository';

@Module({
  imports: [DatabaseModule],
  controllers: [HiddenArticlesController],
  providers: [HiddenArticlesService, HiddenArticlesRepository],
  exports: [HiddenArticlesService],
})
export class HiddenArticlesModule {}
