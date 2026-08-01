import { Injectable } from '@nestjs/common';
import { DeviceTokensRepository } from './device-tokens.repository';
import { RegisterDeviceTokenDto } from './dto/register-device-token.dto';

@Injectable()
export class DeviceTokensService {
  constructor(private readonly repository: DeviceTokensRepository) {}

  register(userId: string, payload: RegisterDeviceTokenDto) {
    return this.repository.upsert(userId, payload);
  }

  list(userId: string) {
    return this.repository.list(userId);
  }

  async unregister(userId: string, token: string) {
    const removed = await this.repository.deactivate(userId, token);
    return { removed };
  }
}
