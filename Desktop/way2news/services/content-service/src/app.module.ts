import { Module, Logger, OnModuleInit } from '@nestjs/common';
import { HealthController } from './modules/health/health.controller';
import { ArticlesController } from './modules/articles/articles.controller';
import { ArticlesService } from './modules/articles/articles.service';
import { ArticlesRepository } from './modules/articles/articles.repository';
import { SearchController } from './modules/search/search.controller';
import { SearchService } from './modules/search/search.service';
import { SearchRepository } from './modules/search/search.repository';
import { PostgresSearchClient, OPEN_SEARCH_CLIENT } from './modules/search/search.client';
import { ArticleEventsClient } from './modules/articles/article-events.client';
import { CategoriesController } from './modules/categories/categories.controller';
import { CategoriesService } from './modules/categories/categories.service';
import { CategoriesRepository } from './modules/categories/categories.repository';
import { DistrictsController } from './modules/districts/districts.controller';
import { StatesController } from './modules/regions/states.controller';
import { RegionsService } from './modules/regions/regions.service';
import { RegionsRepository } from './modules/regions/regions.repository';
import { ReactionsController } from './modules/reactions/reactions.controller';
import { ReactionsService } from './modules/reactions/reactions.service';
import { ReactionsRepository } from './modules/reactions/reactions.repository';
import { SharesController } from './modules/shares/shares.controller';
import { DatabaseModule } from './modules/database/database.module';
import { MigrationService } from './modules/database/migration.service';
import { EventsModule } from './modules/events/events.module';
import { CommentsModule } from './modules/comments/comments.module';
import { MediaModule } from './modules/media/media.module';
import { AssignmentsModule } from './modules/assignments/assignments.module';
import { PollsModule } from './modules/polls/polls.module';
import { MandalsModule } from './modules/mandals/mandals.module';
import { LocalitiesModule } from './modules/localities/localities.module';
import { JobsModule } from './modules/jobs/jobs.module';
import { CricketModule } from './modules/cricket/cricket.module';
import { MagazinesModule } from './modules/magazines/magazines.module';
import { PublishersModule } from './modules/publishers/publishers.module';
import { LocalImpactsModule } from './modules/local-impacts/local-impacts.module';
import { SchedulerService } from './modules/scheduler/scheduler.service';

@Module({
  imports: [
    DatabaseModule,
    EventsModule,
    CommentsModule,
    MediaModule,
    AssignmentsModule,
    PollsModule,
    MandalsModule,
    LocalitiesModule,
    JobsModule,
    CricketModule,
    MagazinesModule,
    PublishersModule,
    LocalImpactsModule,
  ],
  controllers: [
    HealthController,
    ArticlesController,
    SearchController,
    CategoriesController,
    DistrictsController,
    StatesController,
    ReactionsController,
    SharesController,
  ],
  providers: [
    ArticlesService,
    ArticlesRepository,
    ArticleEventsClient,
    SchedulerService,
    SearchService,
    SearchRepository,
    PostgresSearchClient,
    {
      provide: OPEN_SEARCH_CLIENT,
      useExisting: PostgresSearchClient,
    },
    CategoriesService,
    CategoriesRepository,
    RegionsService,
    RegionsRepository,
    ReactionsService,
    ReactionsRepository,
    MigrationService,
  ],
})
export class AppModule implements OnModuleInit {
  private readonly logger = new Logger(AppModule.name);

  async onModuleInit(): Promise<void> {
    this.logger.log(JSON.stringify({
      event: 'module_initialized',
      service: 'content-service',
      timestamp: new Date().toISOString(),
    }));
  }
}
