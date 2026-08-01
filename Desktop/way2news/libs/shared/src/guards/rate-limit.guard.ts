import { CanActivate, ExecutionContext, Injectable, Logger, UnauthorizedException } from '@nestjs/common';
import { Reflector } from '@nestjs/core';
import { SKIP_RATE_LIMIT_KEY } from '../auth/auth.constants';
import { AuthenticatedUser } from '../auth/auth.types';

interface HitEntry {
  count: number;
  resetAt: number;
}

@Injectable()
export class RateLimitGuard implements CanActivate {
  private readonly hits = new Map<string, HitEntry>();
  private readonly windowMs: number;
  private readonly max: number;
  private readonly logger = new Logger(RateLimitGuard.name);

  constructor(private readonly reflector: Reflector) {
    this.windowMs = parseInt(process.env.RATE_LIMIT_WINDOW_MS ?? '60000', 10);
    this.max = parseInt(process.env.RATE_LIMIT_MAX ?? '100', 10);
  }

  canActivate(context: ExecutionContext): boolean {
    const isSkipped = this.reflector.getAllAndOverride<boolean>(SKIP_RATE_LIMIT_KEY, [
      context.getHandler(),
      context.getClass(),
    ]);

    if (isSkipped) {
      return true;
    }

    return this.check(context);
  }

  private check(context: ExecutionContext): boolean {
    const request = context.switchToHttp().getRequest<{
      ip: string;
      route?: { path?: string };
      method: string;
      user?: AuthenticatedUser;
    }>();

    const ip = request.ip ?? 'unknown';
    const routePath = request.route?.path ?? 'unknown';
    const routeKey = `${request.method}:${routePath}`;
    const userId = request.user?.sub;
    const key = userId ? `user:${userId}:${routeKey}` : `${ip}:${routeKey}`;
    const now = Date.now();

    let entry = this.hits.get(key);

    if (entry && entry.resetAt < now) {
      this.hits.delete(key);
      entry = undefined;
    }

    if (!entry) {
      entry = { count: 0, resetAt: now + this.windowMs };
    }

    entry.count++;

    if (entry.count > this.max) {
      const retryAfter = Math.ceil((entry.resetAt - now) / 1000);
      this.logger.warn(
        JSON.stringify({
          event: 'rate_limit_exceeded',
          key,
          count: entry.count,
          retryAfter,
        }),
      );
      throw new UnauthorizedException(
        `Rate limit exceeded. Try again in ${retryAfter}s.`,
      );
    }

    this.hits.set(key, entry);
    return true;
  }
}
