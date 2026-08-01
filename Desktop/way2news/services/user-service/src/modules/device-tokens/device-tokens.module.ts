import { Module, OnModuleInit } from '@nestjs/common';
import { DatabaseModule } from '../database/database.module';
import { DeviceTokensController } from './device-tokens.controller';
import { DeviceTokensService } from './device-tokens.service';
import { DeviceTokensRepository } from './device-tokens.repository';

@Module({
  imports: [DatabaseModule],
  controllers: [DeviceTokensController],
  providers: [DeviceTokensService, DeviceTokensRepository],
  exports: [DeviceTokensService, DeviceTokensRepository],
})
export class DeviceTokensModule implements OnModuleInit {
  constructor(private readonly repository: DeviceTokensRepository) {}

  async onModuleInit(): Promise<void> {
    await this.repository.initSchema();
  }
}
