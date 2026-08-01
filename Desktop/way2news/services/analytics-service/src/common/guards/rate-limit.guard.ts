import {
  CanActivate,
  ExecutionContext,
  Injectable,
  Logger,
  UnauthorizedException
} from '@nestjs/common';
import { Reflector } from '@nestjs/core';
import Redis from 'ioredis';
import { SKIP_RATE_LIMIT_KEY } from './rate-limit.constants';

interface HitEntry {
  count: number;
  resetAt: number;
}

@Injectable()
export class RateLimitGuard implements CanActivate {
  private readonly logger = new Logger(RateLimitGuard.name);
  private readonly hits = new Map<string, HitEntry>();
  private readonly windowMs: number;
  private readonly max: number;
  private readonly redisEnabled: boolean;
  private readonly redisPrefix: string;
  private readonly redisClient: Redis | null;

  constructor(private readonly reflector: Reflector) {
    this.windowMs = Number(process.env.RATE_LIMIT_WINDOW_MS ?? '60000');
    this.max = Number(process.env.RATE_LIMIT_MAX ?? '100');
    this.redisEnabled = process.env.RATE_LIMIT_REDIS_ENABLED === 'true';
    this.redisPrefix = process.env.RATE_LIMIT_REDIS_PREFIX ?? 'nexvaani:ratelimit';
    this.redisClient = this.redisEnabled
      ? new Redis({
          host: process.env.REDIS_HOST ?? '127.0.0.1',
          port: Number(process.env.REDIS_PORT ?? '6379'),
          password: process.env.REDIS_PASSWORD || undefined,
          maxRetriesPerRequest: 1,
          enableOfflineQueue: false,
          lazyConnect: true
        })
      : null;

    if (this.redisClient) {
      this.redisClient.on('error', (error) => {
        this.logger.warn(`Redis unavailable for rate limit guard: ${error.message}`);
      });
    }
  }

  canActivate(context: ExecutionContext): boolean | Promise<boolean> {
    const isSkipped = this.reflector.getAllAndOverride<boolean>(SKIP_RATE_LIMIT_KEY, [
      context.getHandler(),
      context.getClass()
    ]);

    if (isSkipped) {
      return true;
    }

    return this.check(context);
  }

  private async check(context: ExecutionContext): Promise<boolean> {
    const request = context.switchToHttp().getRequest<{
      ip: string;
      route?: { path?: string };
      method: string;
    }>();
    const ip = request.ip ?? 'unknown';
    const routeKey = `${request.method}:${request.route?.path ?? 'unknown'}`;
    const key = `${ip}:${routeKey}`;
    const now = Date.now();

    if (this.redisClient) {
      try {
        if (this.redisClient.status === 'wait') {
          await this.redisClient.connect();
        }
        return await this.checkWithRedis(key);
      } catch {
        // Fallback to in-memory limiter when Redis is unavailable.
      }
    }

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
      throw new UnauthorizedException(`Rate limit exceeded. Try again in ${Math.ceil((entry.resetAt - now) / 1000)}s.`);
    }

    this.hits.set(key, entry);
    return true;
  }

  private async checkWithRedis(key: string): Promise<boolean> {
    if (!this.redisClient) {
      return true;
    }
    const redisKey = `${this.redisPrefix}:${key}`;
    const count = await this.redisClient.incr(redisKey);
    if (count === 1) {
      await this.redisClient.pexpire(redisKey, this.windowMs);
    }

    if (count > this.max) {
      const ttlMs = await this.redisClient.pttl(redisKey);
      const retryIn = Math.max(1, Math.ceil((ttlMs > 0 ? ttlMs : this.windowMs) / 1000));
      throw new UnauthorizedException(`Rate limit exceeded. Try again in ${retryIn}s.`);
    }

    return true;
  }
}
