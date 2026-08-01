import { RateLimitGuard } from './rate-limit.guard';
import { SKIP_RATE_LIMIT_KEY } from './rate-limit.constants';

// ---- helpers ----------------------------------------------------------------

class ReflectorStub {
  private store = new Map<string, any>();
  getAllAndOverride<T>(key: string): T | undefined {
    return this.store.get(key);
  }
  setMetadata(key: string, value: any) {
    this.store.set(key, value);
    return () => this.store.delete(key);
  }
}

const createContext = (overrides: {
  isSkip?: boolean;
  ip?: string;
  method?: string;
  route?: { path?: string };
} = {}) => {
  const reflector = new ReflectorStub();
  if (overrides.isSkip !== undefined) {
    reflector.setMetadata(SKIP_RATE_LIMIT_KEY, overrides.isSkip);
  }
  const request: any = {
    ip: overrides.ip ?? '127.0.0.1',
    method: overrides.method ?? 'GET',
    route: overrides.route ?? { path: '/api/test' },
  };
  return {
    switchToHttp: () => ({
      getRequest: () => request,
    }),
    getHandler: () => {},
    getClass: () => {},
    reflector,
  } as any;
};

// ---- tests ------------------------------------------------------------------

describe('RateLimitGuard', () => {
  let guard: RateLimitGuard;

  beforeEach(() => {
    process.env.RATE_LIMIT_WINDOW_MS = '60000';
    process.env.RATE_LIMIT_MAX = '3';
    guard = new RateLimitGuard(new ReflectorStub() as any);
    jest.useFakeTimers();
  });

  afterEach(() => {
    jest.useRealTimers();
    delete process.env.RATE_LIMIT_WINDOW_MS;
    delete process.env.RATE_LIMIT_MAX;
  });

  describe('SkipRateLimit decorator', () => {
    it('should allow request when @SkipRateLimit is set', async () => {
      const ctx = createContext({ isSkip: true });
      await expect(Promise.resolve(guard.canActivate(ctx))).resolves.toBe(true);
    });
  });

  describe('Allow requests under the limit', () => {
    it('should allow the first request from a new IP', async () => {
      const ctx = createContext({ ip: '10.0.0.1', route: { path: '/api/test' } });
      await expect(Promise.resolve(guard.canActivate(ctx))).resolves.toBe(true);
    });

    it('should allow multiple requests up to the configured max', async () => {
      const ctx = createContext({ ip: '10.0.0.2', route: { path: '/api/test' } });
      for (let i = 0; i < 3; i++) {
        await expect(Promise.resolve(guard.canActivate(ctx))).resolves.toBe(true);
      }
    });

    it('should track hits per-IP and per-route combination', async () => {
      // Different route should have its own counter
      const ctxA = createContext({ ip: '10.0.0.3', route: { path: '/api/a' } });
      const ctxB = createContext({ ip: '10.0.0.3', route: { path: '/api/b' } });

      // Exhaust route A
      await expect(Promise.resolve(guard.canActivate(ctxA))).resolves.toBe(true);
      await expect(Promise.resolve(guard.canActivate(ctxA))).resolves.toBe(true);
      await expect(Promise.resolve(guard.canActivate(ctxA))).resolves.toBe(true);
      // Route A should now be rate-limited
      await expect(Promise.resolve(guard.canActivate(ctxA))).rejects.toThrow('Rate limit exceeded');

      // Route B should still be allowed since it has its own counter
      await expect(Promise.resolve(guard.canActivate(ctxB))).resolves.toBe(true);
    });
  });

  describe('Reject requests over the limit', () => {
    it('should throw when the limit is exceeded', async () => {
      const ctx = createContext({ ip: '10.0.0.4', route: { path: '/api/test' } });

      // max=3, so 4th should fail
      await expect(Promise.resolve(guard.canActivate(ctx))).resolves.toBe(true);
      await expect(Promise.resolve(guard.canActivate(ctx))).resolves.toBe(true);
      await expect(Promise.resolve(guard.canActivate(ctx))).resolves.toBe(true);
      await expect(Promise.resolve(guard.canActivate(ctx))).rejects.toThrow('Rate limit exceeded');
    });

    it('should include retry-after hint in the error message', async () => {
      const ctx = createContext({ ip: '10.0.0.5', route: { path: '/api/test' } });

      await expect(Promise.resolve(guard.canActivate(ctx))).resolves.toBe(true);
      await expect(Promise.resolve(guard.canActivate(ctx))).resolves.toBe(true);
      await expect(Promise.resolve(guard.canActivate(ctx))).resolves.toBe(true);
      await expect(Promise.resolve(guard.canActivate(ctx))).rejects.toThrow(/Try again in \d+s/);
    });
  });

  describe('Window reset', () => {
    it('should reset the counter after the window expires', async () => {
      const ctx = createContext({ ip: '10.0.0.6', route: { path: '/api/test' } });

      // max=3
      await expect(Promise.resolve(guard.canActivate(ctx))).resolves.toBe(true);
      await expect(Promise.resolve(guard.canActivate(ctx))).resolves.toBe(true);
      await expect(Promise.resolve(guard.canActivate(ctx))).resolves.toBe(true);
      await expect(Promise.resolve(guard.canActivate(ctx))).rejects.toThrow('Rate limit exceeded');

      // Advance time past the window
      jest.advanceTimersByTime(60001);

      // Should now be allowed again
      await expect(Promise.resolve(guard.canActivate(ctx))).resolves.toBe(true);
      await expect(Promise.resolve(guard.canActivate(ctx))).resolves.toBe(true);
      await expect(Promise.resolve(guard.canActivate(ctx))).resolves.toBe(true);
      await expect(Promise.resolve(guard.canActivate(ctx))).rejects.toThrow('Rate limit exceeded');
    });
  });

  describe('Default configuration', () => {
    it('should use defaults of 100 max hits over 60000 ms when env vars are absent', async () => {
      delete process.env.RATE_LIMIT_WINDOW_MS;
      delete process.env.RATE_LIMIT_MAX;
      const defaultGuard = new RateLimitGuard(new ReflectorStub() as any);

      // First 100 should pass
      for (let i = 0; i < 100; i++) {
        await expect(Promise.resolve(defaultGuard.canActivate(createContext()))).resolves.toBe(true);
      }
      // 101st should fail
      await expect(Promise.resolve(defaultGuard.canActivate(createContext()))).rejects.toThrow('Rate limit exceeded');
    });
  });
});
