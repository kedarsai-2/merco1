import {
  CanActivate,
  ExecutionContext,
  Injectable,
  InternalServerErrorException,
  UnauthorizedException
} from '@nestjs/common';
import { Reflector } from '@nestjs/core';
import { verify } from 'jsonwebtoken';
import { IS_OPTIONAL_AUTH_KEY, IS_PUBLIC_KEY } from './auth.constants';
import { AuthenticatedUser } from './auth.types';

@Injectable()
export class JwtAuthGuard implements CanActivate {
  constructor(private readonly reflector: Reflector) {}

  canActivate(context: ExecutionContext): boolean {
    const isPublic = this.reflector.getAllAndOverride<boolean>(IS_PUBLIC_KEY, [
      context.getHandler(),
      context.getClass()
    ]);
    if (isPublic) {
      return true;
    }

    const isOptionalAuth = this.reflector.getAllAndOverride<boolean>(IS_OPTIONAL_AUTH_KEY, [
      context.getHandler(),
      context.getClass()
    ]);

    const request = context.switchToHttp().getRequest<{
      headers: { authorization?: string };
      user?: AuthenticatedUser;
    }>();

    const authHeader = request.headers.authorization;
    if (!authHeader?.startsWith('Bearer ')) {
      if (isOptionalAuth) {
        return true;
      }
      throw new UnauthorizedException('Missing or invalid authorization header');
    }

    const token = authHeader.slice('Bearer '.length).trim();
    const secret = process.env.JWT_SECRET;
    const issuer = process.env.JWT_ISSUER ?? process.env.AUTH_ISSUER ?? 'nexvaani-auth';
    const audience = process.env.JWT_AUDIENCE ?? process.env.AUTH_AUDIENCE ?? 'nexvaani-api';
    const clockTolerance = Number(process.env.JWT_CLOCK_SKEW_SECONDS ?? '0');
    if (!secret) {
      throw new InternalServerErrorException('JWT_SECRET is not configured');
    }

    try {
      const decoded = verify(token, secret, {
        algorithms: [(process.env.JWT_ALGORITHM ?? 'HS256') as 'HS256'],
        issuer,
        audience,
        clockTolerance
      }) as {
        sub?: string;
        roles?: string[];
        realm_access?: { roles?: string[] };
      };

      request.user = {
        sub: decoded.sub ?? 'unknown',
        roles: decoded.roles ?? decoded.realm_access?.roles ?? []
      };
      return true;
    } catch {
      throw new UnauthorizedException('Invalid or expired token');
    }
  }
}
