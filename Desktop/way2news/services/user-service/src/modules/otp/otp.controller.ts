import { Body, Controller, Post, Req } from '@nestjs/common';
import { Public } from '../../common/auth/public.decorator';
import { OtpService } from './otp.service';
import { SendOtpDto, VerifyOtpDto, RefreshTokenDto } from './dto/otp.dto';

@Controller('auth')
export class OtpController {
  constructor(private readonly otpService: OtpService) {}

  @Public()
  @Post('otp/send')
  async sendOtp(@Body() payload: SendOtpDto) {
    return this.otpService.sendOtp(payload.email);
  }

  @Public()
  @Post('otp/verify')
  async verifyOtp(@Body() payload: VerifyOtpDto) {
    return this.otpService.verifyOtp(payload.email, payload.otp, payload.deviceName);
  }

  @Public()
  @Post('refresh')
  async refresh(@Body() payload: RefreshTokenDto) {
    return this.otpService.refreshToken(payload.refreshToken);
  }

  @Post('logout')
  async logout(@Body() body: { sessionId?: string }, @Req() req: { user?: { sub: string } }) {
    if (req.user?.sub) {
      await this.otpService.logout(req.user.sub, body.sessionId);
    }
    return { loggedOut: true };
  }
}
