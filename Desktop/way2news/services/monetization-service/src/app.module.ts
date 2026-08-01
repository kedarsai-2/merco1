import { Logger, Module, OnModuleInit } from '@nestjs/common';
import { HealthController } from './modules/health/health.controller';
import { MonetizationController } from './modules/monetization/monetization.controller';
import { MonetizationService } from './modules/monetization/monetization.service';
import { MonetizationRepository } from './modules/monetization/monetization.repository';
import { DatabaseModule } from './modules/database/database.module';
import { MigrationService } from './modules/database/migration.service';
import { EventsModule } from './modules/events/events.module';

const logger = new Logger('AppModule');

@Module({
  imports: [DatabaseModule, EventsModule],
  controllers: [HealthController, MonetizationController],
  providers: [MonetizationService, MonetizationRepository, MigrationService],
})
export class AppModule implements OnModuleInit {
  onModuleInit(): void {
    logger.log(
      JSON.stringify({
        event: 'module_initialized',
        service: 'monetization-service',
        timestamp: new Date().toISOString(),
      }),
    );
  }
}
