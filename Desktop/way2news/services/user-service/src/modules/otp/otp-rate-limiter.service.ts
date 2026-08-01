import { Injectable, Logger, HttpException, HttpStatus } from '@nestjs/common';
import { createHmac } from 'crypto';
import Redis from 'ioredis';

// Configurable limits (document each in .env.example / environment schema).
// OTP_RESEND_COOLDOWN_SECONDS   — minimum seconds between OTP sends per recipient  (default 60)
// OTP_MAX_SENDS_PER_WINDOW      — max OTP sends per recipient per window            (default 5)
// OTP_SEND_WINDOW_SECONDS       — window length for the per-recipient send limit    (default 3600)
// OTP_HMAC_SECRET               — secret for hashing recipient addresses in Redis keys (required in prod)

const RESEND_COOLDOWN_S = Number(process.env.OTP_RESEND_COOLDOWN_SECONDS ?? '60');
const MAX_SENDS = Number(process.env.OTP_MAX_SENDS_PER_WINDOW ?? '5');
const SEND_WINDOW_S = Number(process.env.OTP_SEND_WINDOW_SECONDS ?? '3600');

function recipientKey(normalized: string): string {
  const secret = process.env.OTP_HMAC_SECRET;
  if (!secret) {
    if (process.env.NODE_ENV === 'production') {
      throw new Error('OTP_HMAC_SECRET is required in production');
    }
    // Dev-only fallback: still hashed, just not keyed.
    return createHmac('sha256', 'dev-insecure').update(normalized).digest('hex');
  }
  return createHmac('sha256', secret).update(normalized).digest('hex');
}

@Injectable()
export class OtpRateLimiterService {
  private readonly logger = new Logger(OtpRateLimiterService.name);
  private redis: Redis | null = null;

  constructor() {
    const host = process.env.REDIS_HOST;
    if (host) {
      this.redis = new Redis({
        host,
        port: Number(process.env.REDIS_PORT ?? '6379'),
        password: process.env.REDIS_PASSWORD || undefined,
        maxRetriesPerRequest: 1,
        enableOfflineQueue: false,
        lazyConnect: true,
      });
      this.redis.on('error', (err) => {
        this.logger.error(`OTP Redis error: ${err.message}`);
      });
    } else if (process.env.NODE_ENV === 'production') {
      throw new Error('REDIS_HOST is required in production for OTP rate limiting');
    } else {
      this.logger.warn('REDIS_HOST not configured — OTP per-recipient rate limiting uses in-process store (dev only)');
    }
  }

  onModuleDestroy(): void {
    if (this.redis) {
      this.redis.disconnect();
    }
  }

  /**
   * Enforces per-recipient resend cooldown and maximum sends per window.
   * Uses Redis Lua scripts for atomicity under concurrent requests.
   * Falls back to fail-closed in production when Redis is unavailable.
   */
  async checkSendAllowed(normalizedEmail: string): Promise<void> {
    const key = recipientKey(normalizedEmail);
    const cooldownKey = `nexvaani:otp:cooldown:${key}`;
    const countKey = `nexvaani:otp:count:${key}`;

    if (this.redis) {
      try {
        await this.ensureConnected();
        await this.checkWithRedis(cooldownKey, countKey);
        return;
      } catch (err) {
        if (err instanceof HttpException) throw err;
        if (process.env.NODE_ENV === 'production') {
          this.logger.error('OTP Redis unavailable; rejecting send (fail-closed)');
          throw new HttpException(
            'Service temporarily unavailable. Please try again.',
            HttpStatus.SERVICE_UNAVAILABLE,
          );
        }
        this.logger.warn(`OTP Redis error in dev, allowing request: ${(err as Error).message}`);
        return;
      }
    }

    // Dev fallback: in-process (not safe for multi-instance production).
    this.checkInProcess(normalizedEmail);
  }

  private async checkWithRedis(cooldownKey: string, countKey: string): Promise<void> {
    // Atomic Lua: check cooldown + count in a single round-trip.
    const luaScript = `
local cooldownKey = KEYS[1]
local countKey    = KEYS[2]
local now         = tonumber(ARGV[1])
local cooldownTtl = tonumber(ARGV[2])
local maxSends    = tonumber(ARGV[3])
local windowTtl   = tonumber(ARGV[4])

if redis.call('EXISTS', cooldownKey) == 1 then
  return {1, 0}
end

local count = redis.call('INCR', countKey)
if count == 1 then
  redis.call('EXPIRE', countKey, windowTtl)
end

if count > maxSends then
  return {0, count}
end

redis.call('SET', cooldownKey, '1', 'EX', cooldownTtl)
return {0, 0}
`;
    const result = await (this.redis as Redis).eval(
      luaScript,
      2,
      cooldownKey,
      countKey,
      Date.now().toString(),
      RESEND_COOLDOWN_S.toString(),
      MAX_SENDS.toString(),
      SEND_WINDOW_S.toString(),
    ) as [number, number];

    const [cooldownHit, countHit] = result;
    if (cooldownHit === 1) {
      throw new HttpException(
        `Please wait ${RESEND_COOLDOWN_S} seconds before requesting another code.`,
        HttpStatus.TOO_MANY_REQUESTS,
      );
    }
    if (countHit > MAX_SENDS) {
      throw new HttpException(
        'Too many verification codes requested. Please try again later.',
        HttpStatus.TOO_MANY_REQUESTS,
      );
    }
  }

  // Dev-only in-process fallback map.
  private readonly _devCooldowns = new Map<string, number>();
  private readonly _devCounts = new Map<string, { count: number; resetAt: number }>();

  private checkInProcess(normalizedEmail: string): void {
    const now = Date.now();
    const key = normalizedEmail;

    const cooldownExpiry = this._devCooldowns.get(key);
    if (cooldownExpiry && cooldownExpiry > now) {
      throw new HttpException(
        `Please wait before requesting another code.`,
        HttpStatus.TOO_MANY_REQUESTS,
      );
    }

    let entry = this._devCounts.get(key);
    if (!entry || entry.resetAt < now) {
      entry = { count: 0, resetAt: now + SEND_WINDOW_S * 1000 };
    }
    entry.count++;
    if (entry.count > MAX_SENDS) {
      throw new HttpException(
        'Too many verification codes requested. Please try again later.',
        HttpStatus.TOO_MANY_REQUESTS,
      );
    }
    this._devCounts.set(key, entry);
    this._devCooldowns.set(key, now + RESEND_COOLDOWN_S * 1000);
  }

  private async ensureConnected(): Promise<void> {
    if (!this.redis) return;
    const status = this.redis.status;
    if (status !== 'ready') {
      await this.redis.connect();
    }
  }
}
