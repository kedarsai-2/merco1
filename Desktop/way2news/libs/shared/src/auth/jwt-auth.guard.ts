import {
  CanActivate,
  ExecutionContext,
  Injectable,
  Logger,
  UnauthorizedException,
} from '@nestjs/common';
import { Reflector } from '@nestjs/core';
import { verify, JwtPayload, Algorithm } from 'jsonwebtoken';
import { IS_PUBLIC_KEY } from './auth.constants';
import { AuthenticatedUser, JwtClaims, JwtValidationOptions } from './auth.types';

@Injectable()
export class JwtAuthGuard {
  private readonly logger = new Logger(JwtAuthGuard.name);
  private readonly validationOptions: JwtValidationOptions;

  constructor(private readonly reflector: Reflector) {
    this.validationOptions = {
      issuer: process.env.JWT_ISSUER,
      audience: process.env.JWT_AUDIENCE,
      requireExpiration: process.env.NODE_ENV === 'production',
      requireNotBefore: process.env.NODE_ENV === 'production',
      clockSkewSeconds: parseInt(process.env.JWT_CLOCK_SKEW_SECONDS ?? '30', 10),
    };
  }

  canActivate(context: ExecutionContext): boolean {
    const isPublic = this.reflector.getAllAndOverride<boolean>(IS_PUBLIC_KEY, [
      context.getHandler(),
      context.getClass(),
    ]);

    if (isPublic) {
      return true;
    }

    const request = context.switchToHttp().getRequest<{
      headers: { authorization?: string };
      user?: AuthenticatedUser;
    }>();

    const authHeader = request.headers.authorization;
    if (!authHeader?.startsWith('Bearer ')) {
      throw new UnauthorizedException('Missing or invalid authorization header');
    }

    const token = authHeader.slice('Bearer '.length).trim();
    const secret = process.env.JWT_SECRET;
    if (!secret) {
      throw new UnauthorizedException('JWT_SECRET is not configured');
    }

    try {
      const decoded = this.verifyToken(token, secret);
      this.validateClaims(decoded);

      const roles =
        decoded.roles ??
        (decoded as JwtPayload & { realm_access?: { roles?: string[] } }).realm_access
          ?.roles ??
        [];

      request.user = {
        sub: decoded.sub ?? 'unknown',
        roles,
        email: (decoded as JwtPayload).email,
      };

      return true;
    } catch (error) {
      this.logger.warn(`JWT validation failed: ${(error as Error).message}`);
      throw new UnauthorizedException('Invalid or expired token');
    }
  }

  private verifyToken(token: string, secret: string): JwtClaims {
    const algorithms = (process.env.JWT_ALGORITHMS ?? 'HS256,RS256')
      .split(',')
      .map((a) => a.trim());

    return verify(token, secret, { algorithms: algorithms as Algorithm[] }) as JwtClaims;
  }

  private validateClaims(claims: JwtClaims): void {
    const { issuer, audience, requireExpiration, requireNotBefore, clockSkewSeconds } =
      this.validationOptions;

    if (issuer && claims.iss !== issuer) {
      throw new UnauthorizedException(`Token issuer mismatch: expected ${issuer}`);
    }

    if (audience) {
      const expected = Array.isArray(audience) ? audience : [audience];
      const tokenAud = Array.isArray(claims.aud) ? claims.aud : [claims.aud].filter(Boolean);
      const hasMatch = expected.some((e) => tokenAud.includes(e));
      if (!hasMatch) {
        throw new UnauthorizedException('Token audience mismatch');
      }
    }

    if (requireExpiration && !claims.exp) {
      throw new UnauthorizedException('Token must have an expiration time');
    }

    if (requireNotBefore && !claims.nbf) {
      throw new UnauthorizedException('Token must have a not-before time');
    }

    if (claims.exp && clockSkewSeconds) {
      const now = Math.floor(Date.now() / 1000);
      if (now > claims.exp + clockSkewSeconds) {
        throw new UnauthorizedException('Token has expired');
      }
    }
  }
}
