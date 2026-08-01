import { Module, Logger } from '@nestjs/common';
import { HealthController } from './modules/health/health.controller';
import { UsersController } from './modules/users/users.controller';
import { UsersService } from './modules/users/users.service';
import { UsersRepository } from './modules/users/users.repository';
import { OtpController } from './modules/otp/otp.controller';
import { OtpService } from './modules/otp/otp.service';
import { OtpRepository } from './modules/otp/otp.repository';
import { OtpRateLimiterService } from './modules/otp/otp-rate-limiter.service';
import { DatabaseModule } from './modules/database/database.module';
import { MigrationService } from './modules/database/migration.service';
import { EventsModule } from './modules/events/events.module';
import { EmailModule } from './modules/email/email.module';
import { BookmarksModule } from './modules/bookmarks/bookmarks.module';
import { DeviceTokensModule } from './modules/device-tokens/device-tokens.module';
import { HiddenArticlesModule } from './modules/hidden-articles/hidden-articles.module';

@Module({
  imports: [
    DatabaseModule,
    EventsModule,
    EmailModule,
    BookmarksModule,
    DeviceTokensModule,
    HiddenArticlesModule
  ],
  controllers: [HealthController, UsersController, OtpController],
  providers: [UsersService, UsersRepository, OtpService, OtpRepository, OtpRateLimiterService, MigrationService]
})
export class AppModule {
  private readonly logger = new Logger(AppModule.name);

  onModuleInit() {
    this.logger.log(
      JSON.stringify({
        event: 'service_initialized',
        service: 'user-service',
        nodeEnv: process.env.NODE_ENV,
        version: process.env.SERVICE_VERSION ?? 'unknown',
      }),
    );
  }
}
