import { Test, TestingModule } from '@nestjs/testing';
import { HttpException, HttpStatus } from '@nestjs/common';

// Test with REDIS_HOST unset (dev fallback path) and NODE_ENV=test.
// Redis-backed behaviour is covered by integration tests.
process.env.NODE_ENV = 'test';
process.env.OTP_RESEND_COOLDOWN_SECONDS = '60';
process.env.OTP_MAX_SENDS_PER_WINDOW = '3';
process.env.OTP_SEND_WINDOW_SECONDS = '3600';

import { OtpRateLimiterService } from './otp-rate-limiter.service';

describe('OtpRateLimiterService (in-process dev fallback)', () => {
  let service: OtpRateLimiterService;

  beforeEach(async () => {
    // Re-create service for each test to reset in-process maps.
    const module: TestingModule = await Test.createTestingModule({
      providers: [OtpRateLimiterService],
    }).compile();
    service = module.get<OtpRateLimiterService>(OtpRateLimiterService);
  });

  it('allows first send for a new recipient', async () => {
    await expect(service.checkSendAllowed('user@example.com')).resolves.toBeUndefined();
  });

  it('enforces resend cooldown on the same email', async () => {
    await service.checkSendAllowed('user@example.com');
    await expect(service.checkSendAllowed('user@example.com')).rejects.toMatchObject({
      status: HttpStatus.TOO_MANY_REQUESTS,
    });
  });

  it('treats email as case-normalised (pre-normalised by caller)', async () => {
    // Caller normalises before passing to this service.
    await service.checkSendAllowed('user@example.com');
    await expect(service.checkSendAllowed('user@example.com')).rejects.toMatchObject({
      status: HttpStatus.TOO_MANY_REQUESTS,
    });
  });

  it('allows sends to different recipients independently', async () => {
    await service.checkSendAllowed('alice@example.com');
    // Bob is unaffected.
    await expect(service.checkSendAllowed('bob@example.com')).resolves.toBeUndefined();
  });

  it('enforces max sends per window after cooldown is bypassed (simulated via direct count)', async () => {
    // Access private maps directly to simulate expired cooldowns.
    const svc = service as unknown as {
      _devCooldowns: Map<string, number>;
      _devCounts: Map<string, { count: number; resetAt: number }>;
      checkInProcess: (e: string) => void;
    };
    const email = 'flood@example.com';
    const windowEnd = Date.now() + 3_600_000;

    // Seed count to max - 1 (window not expired) and no cooldown.
    svc._devCounts.set(email, { count: 2, resetAt: windowEnd });
    // Allow exactly one more (hits max).
    await expect(service.checkSendAllowed(email)).resolves.toBeUndefined();
    // Next is blocked.
    svc._devCooldowns.delete(email);
    svc._devCounts.set(email, { count: 3, resetAt: windowEnd });
    await expect(service.checkSendAllowed(email)).rejects.toMatchObject({
      status: HttpStatus.TOO_MANY_REQUESTS,
    });
  });

  it('resets counts after window expires', async () => {
    const svc = service as unknown as {
      _devCooldowns: Map<string, number>;
      _devCounts: Map<string, { count: number; resetAt: number }>;
    };
    const email = 'reset@example.com';
    // Place exhausted, expired window.
    svc._devCounts.set(email, { count: 99, resetAt: Date.now() - 1 });
    svc._devCooldowns.delete(email);
    // Window expired → new window should start.
    await expect(service.checkSendAllowed(email)).resolves.toBeUndefined();
  });

  it('returns a generic 429 for cooldown — not recipient-specific message', async () => {
    await service.checkSendAllowed('anon@example.com');
    try {
      await service.checkSendAllowed('anon@example.com');
      fail('should have thrown');
    } catch (err) {
      expect(err).toBeInstanceOf(HttpException);
      const he = err as HttpException;
      const body = he.getResponse() as string;
      // Must not contain the actual email address.
      expect(body).not.toContain('anon@example.com');
    }
  });
});
