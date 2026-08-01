import { Body, Controller, Get, Post, Req, UseGuards } from '@nestjs/common';
import { Roles } from '../../common/auth/roles.decorator';
import { JwtAuthGuard } from '../../common/auth/jwt-auth.guard';
import { DeviceTokensService } from './device-tokens.service';
import { RegisterDeviceTokenDto } from './dto/register-device-token.dto';
import { UnregisterDeviceTokenDto } from './dto/unregister-device-token.dto';

@Controller('users/me/device-tokens')
@UseGuards(JwtAuthGuard)
export class DeviceTokensController {
  constructor(private readonly deviceTokensService: DeviceTokensService) {}

  @Roles('user', 'editor', 'admin', 'reporter')
  @Get()
  list(@Req() req: { user: { sub: string } }) {
    return this.deviceTokensService.list(req.user.sub);
  }

  @Roles('user', 'editor', 'admin', 'reporter')
  @Post()
  register(
    @Req() req: { user: { sub: string } },
    @Body() payload: RegisterDeviceTokenDto,
  ) {
    return this.deviceTokensService.register(req.user.sub, payload);
  }

  @Roles('user', 'editor', 'admin', 'reporter')
  @Post('unregister')
  unregister(
    @Req() req: { user: { sub: string } },
    @Body() payload: UnregisterDeviceTokenDto,
  ) {
    return this.deviceTokensService.unregister(req.user.sub, payload.token);
  }
}
