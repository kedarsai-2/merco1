import { Logger, Module, OnModuleInit } from '@nestjs/common';
import { HealthController } from './modules/health/health.controller';
import { FeedController } from './modules/feed/feed.controller';
import { FeedService } from './modules/feed/feed.service';
import { FeedRepository } from './modules/feed/feed.repository';
import { DatabaseModule } from './modules/database/database.module';
import { MigrationService } from './modules/database/migration.service';
import { EventsModule } from './modules/events/events.module';

const logger = new Logger('AppModule');

@Module({
  imports: [DatabaseModule, EventsModule],
  controllers: [HealthController, FeedController],
  providers: [FeedService, FeedRepository, MigrationService],
})
export class AppModule implements OnModuleInit {
  constructor(private readonly feedRepository: FeedRepository) {}

  async onModuleInit(): Promise<void> {
    await this.feedRepository.initSchema();
    logger.log(
      JSON.stringify({
        event: 'module_initialized',
        service: 'feed-service',
        timestamp: new Date().toISOString(),
      }),
    );
  }
}
