import {
  CanActivate,
  ExecutionContext,
  Injectable,
  Logger,
  HttpException,
  HttpStatus,
  ServiceUnavailableException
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
  private readonly failClosed: boolean;
  private readonly redisClient: Redis | null;
  private cleanupInterval: NodeJS.Timeout | null = null;

  constructor(private readonly reflector: Reflector) {
    this.windowMs = Number(process.env.RATE_LIMIT_WINDOW_MS ?? '60000');
    this.max = Number(process.env.RATE_LIMIT_MAX ?? '100');
    this.redisEnabled = process.env.RATE_LIMIT_REDIS_ENABLED === 'true';
    this.redisPrefix = process.env.RATE_LIMIT_REDIS_PREFIX ?? 'nexvaani:ratelimit';
    this.failClosed =
      process.env.RATE_LIMIT_FAIL_CLOSED === 'true' ||
      process.env.NODE_ENV === 'production';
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
      this.redisClient.on('connect', () => {
        this.logger.log('Redis connected for rate limiting');
      });
    }

    this.cleanupInterval = setInterval(() => this.sweepStaleEntries(), 5 * 60_000);
    this.cleanupInterval.unref();
  }

  onModuleDestroy(): void {
    if (this.cleanupInterval) {
      clearInterval(this.cleanupInterval);
      this.cleanupInterval = null;
    }
    if (this.redisClient) {
      this.redisClient.disconnect();
    }
  }

  private sweepStaleEntries(): void {
    const now = Date.now();
    let removed = 0;
    for (const [key, entry] of this.hits) {
      if (entry.resetAt < now) {
        this.hits.delete(key);
        removed++;
      }
    }
    if (removed > 0) {
      this.logger.debug(`Rate limiter: swept ${removed} stale in-memory entries`);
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
      user?: { sub?: string; id?: string };
    }>();
    const ip = request.ip ?? 'unknown';
    const routeKey = `${request.method}:${request.route?.path ?? 'unknown'}`;
    const userId = request.user?.sub ?? request.user?.id;
    const key = `${userId ? `user:${userId}` : `ip:${ip}`}:${routeKey}`;
    const now = Date.now();

    if (this.redisClient) {
      try {
        const status = this.redisClient.status;
        if (status === 'wait' || status === 'connecting') {
          await this.redisClient.connect();
        } else if (status === 'ready') {
          // already connected, proceed
        } else {
          await this.redisClient.connect();
        }
        return await this.checkWithRedis(key);
      } catch (error) {
        if (this.failClosed) {
          this.logger.error('Redis rate-limit check failed; rejecting request');
          throw new ServiceUnavailableException(
            'Request protection is temporarily unavailable',
          );
        }
        this.logger.warn(
          `Redis rate-limit check failed, falling back to in-memory: ${
            error instanceof Error ? error.message : 'unknown Redis error'
          }`,
        );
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
      throw new RateLimitExceededException(Math.ceil((entry.resetAt - now) / 1000));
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
      throw new RateLimitExceededException(retryIn);
    }

    return true;
  }
}

class RateLimitExceededException extends HttpException {
  constructor(retryAfterSeconds: number) {
    super(
      `Rate limit exceeded. Try again in ${retryAfterSeconds}s.`,
      HttpStatus.TOO_MANY_REQUESTS
    );
  }
}
