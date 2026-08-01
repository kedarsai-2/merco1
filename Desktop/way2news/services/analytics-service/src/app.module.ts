import { Logger, Module, OnModuleInit } from '@nestjs/common';
import { HealthController } from './modules/health/health.controller';
import { AnalyticsController } from './modules/analytics/analytics.controller';
import { AnalyticsService } from './modules/analytics/analytics.service';
import { AnalyticsRepository } from './modules/analytics/analytics.repository';
import { DatabaseModule } from './modules/database/database.module';
import { MigrationService } from './modules/database/migration.service';
import { EventsModule } from './modules/events/events.module';
import { KafkaEventConsumer } from './modules/events/kafka-event.consumer';

const logger = new Logger('AppModule');

@Module({
  imports: [DatabaseModule, EventsModule],
  controllers: [HealthController, AnalyticsController],
  providers: [AnalyticsService, AnalyticsRepository, MigrationService, KafkaEventConsumer],
})
export class AppModule implements OnModuleInit {
  onModuleInit(): void {
    logger.log(
      JSON.stringify({
        event: 'module_initialized',
        service: 'analytics-service',
        timestamp: new Date().toISOString(),
      }),
    );
  }
}
