import { Body, Controller, Get, HttpCode, HttpStatus, Post } from '@nestjs/common';
import { Throttle } from '@nestjs/throttler';
import { AuthService } from './auth.service';
import { IntrospectRequestDto } from './dto/introspect-request.dto';
import { TokenRequestDto } from './dto/token-request.dto';

@Controller()
export class AuthController {
  constructor(private readonly authService: AuthService) {}

  @Post('auth/token')
  @HttpCode(HttpStatus.OK)
  @Throttle({ default: { limit: 10, ttl: 60_000 } })
  token(@Body() payload: TokenRequestDto) {
    return this.authService.issueToken(payload);
  }

  @Post('auth/introspect')
  @HttpCode(HttpStatus.OK)
  @Throttle({ default: { limit: 60, ttl: 60_000 } })
  introspect(@Body() payload: IntrospectRequestDto) {
    return this.authService.introspect(payload);
  }

  @Get('.well-known/jwks.json')
  jwks() {
    return this.authService.getJwks();
  }
}
