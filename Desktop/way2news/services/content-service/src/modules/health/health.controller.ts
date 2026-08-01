import { Controller, Get } from '@nestjs/common';
import { Public } from '../../common/auth/public.decorator';

@Controller('health')
export class HealthController {
  @Public()
  @Get()
  getHealth(): { service: string; status: string; timestamp: string } {
    return {
      service: 'content-service',
      status: 'ok',
      timestamp: new Date().toISOString()
    };
  }
}
