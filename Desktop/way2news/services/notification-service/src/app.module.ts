import { Logger, Module, OnModuleInit } from '@nestjs/common';
import { HealthController } from './modules/health/health.controller';
import { NotificationsController } from './modules/notifications/notifications.controller';
import { NotificationsService } from './modules/notifications/notifications.service';
import { NotificationsRepository } from './modules/notifications/notifications.repository';
import { DatabaseModule } from './modules/database/database.module';
import { MigrationService } from './modules/database/migration.service';
import { EventsModule } from './modules/events/events.module';
import { RealtimeModule } from './modules/realtime/realtime.module';
import { PushModule } from './modules/push/push.module';

const logger = new Logger('AppModule');

@Module({
  imports: [DatabaseModule, EventsModule, RealtimeModule, PushModule],
  controllers: [HealthController, NotificationsController],
  providers: [NotificationsService, NotificationsRepository, MigrationService],
})
export class AppModule implements OnModuleInit {
  onModuleInit(): void {
    logger.log(
      JSON.stringify({
        event: 'module_initialized',
        service: 'notification-service',
        timestamp: new Date().toISOString(),
      }),
    );
  }
}
