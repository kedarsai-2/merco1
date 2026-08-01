// jest.mock must be the very first statement — it gets hoisted but only if nothing precedes it
jest.mock('jsonwebtoken', () => ({
  verify: jest.fn(),
}));

import { verify } from 'jsonwebtoken';
import { JwtAuthGuard } from './jwt-auth.guard';
import { IS_PUBLIC_KEY } from './auth.constants';
import { UnauthorizedException, InternalServerErrorException } from '@nestjs/common';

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
  isPublic?: boolean;
  headers?: Record<string, any>;
} = {}) => {
  const reflector = new ReflectorStub();
  if (overrides.isPublic !== undefined) {
    reflector.setMetadata(IS_PUBLIC_KEY, overrides.isPublic);
  }
  const request: any = { headers: overrides.headers ?? {} };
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

describe('JwtAuthGuard', () => {
  let guard: JwtAuthGuard;
  let reflector: ReflectorStub;

  beforeEach(() => {
    process.env.JWT_SECRET = 'test-secret-key';
    process.env.JWT_ALGORITHM = 'HS256';
    process.env.JWT_ISSUER = 'way2news-auth';
    process.env.JWT_AUDIENCE = 'way2news-api';
    (verify as jest.Mock).mockClear();
    reflector = new ReflectorStub();
    guard = new JwtAuthGuard(reflector as any);
  });

  afterEach(() => {
    delete process.env.JWT_SECRET;
    delete process.env.JWT_ALGORITHM;
    delete process.env.JWT_ISSUER;
    delete process.env.JWT_AUDIENCE;
  });

  describe('Public endpoints', () => {
    it('should allow access when @Public() decorator is set', () => {
      reflector.setMetadata(IS_PUBLIC_KEY, true);
      const ctx = createContext({ isPublic: false });
      expect(guard.canActivate(ctx)).toBe(true);
    });
  });

  describe('Missing token', () => {
    it('should reject when Authorization header is absent', () => {
      const ctx = createContext({ headers: {} });
      expect(() => guard.canActivate(ctx)).toThrow(UnauthorizedException);
      expect(() => guard.canActivate(ctx)).toThrow('Missing or invalid authorization header');
    });

    it('should reject when Authorization header does not start with Bearer', () => {
      const ctx = createContext({ headers: { authorization: 'Basic abc' } });
      expect(() => guard.canActivate(ctx)).toThrow(UnauthorizedException);
      expect(() => guard.canActivate(ctx)).toThrow('Missing or invalid authorization header');
    });

    it('should reject when Authorization header is "Bearer" without a token', () => {
      const ctx = createContext({ headers: { authorization: 'Bearer' } });
      expect(() => guard.canActivate(ctx)).toThrow(UnauthorizedException);
    });
  });

  describe('Malformed / invalid token', () => {
    it('should reject a malformed token string', () => {
      (verify as jest.Mock).mockImplementationOnce(() => {
        throw new Error('invalid token');
      });

      const ctx = createContext({ headers: { authorization: 'Bearer not-a-real-token' } });
      expect(() => guard.canActivate(ctx)).toThrow(UnauthorizedException);
      expect(() => guard.canActivate(ctx)).toThrow('Invalid or expired token');
    });

    it('should reject an empty bearer token', () => {
      const ctx = createContext({ headers: { authorization: 'Bearer ' } });
      expect(() => guard.canActivate(ctx)).toThrow(UnauthorizedException);
    });
  });

  describe('Expired token', () => {
    it('should reject an expired token', () => {
      (verify as jest.Mock).mockImplementationOnce(() => {
        const err = new Error('jwt expired');
        (err as any).name = 'TokenExpiredError';
        throw err;
      });

      const ctx = createContext({ headers: { authorization: 'Bearer expired-token' } });
      expect(() => guard.canActivate(ctx)).toThrow(UnauthorizedException);
      expect(() => guard.canActivate(ctx)).toThrow('Invalid or expired token');
    });
  });

  describe('Missing JWT_SECRET', () => {
    it('should throw InternalServerErrorException when JWT_SECRET is not set', () => {
      delete process.env.JWT_SECRET;
      const ctx = createContext({ headers: { authorization: 'Bearer some-token' } });

      expect(() => guard.canActivate(ctx)).toThrow(InternalServerErrorException);
      expect(() => guard.canActivate(ctx)).toThrow('JWT_SECRET is not configured');
    });
  });

  describe('Valid token', () => {
    it('should accept a valid token and attach user to request', () => {
      (verify as jest.Mock).mockReturnValueOnce({
        sub: 'user-123',
        roles: ['admin'],
      });

      const ctx = createContext({ headers: { authorization: 'Bearer valid-token' } });
      const result = guard.canActivate(ctx);

      expect(result).toBe(true);
      expect(verify).toHaveBeenCalledWith('valid-token', 'test-secret-key', {
        algorithms: ['HS256'],
        issuer: 'way2news-auth',
        audience: 'way2news-api',
        clockTolerance: 0,
      });
      const req = (ctx.switchToHttp().getRequest() as any);
      expect(req.user).toEqual({ sub: 'user-123', roles: ['admin'] });
    });

    it('should accept a token with Keycloak-style realm_access.roles', () => {
      (verify as jest.Mock).mockReturnValueOnce({
        sub: 'user-456',
        realm_access: { roles: ['subscriber', 'editor'] },
      });

      const ctx = createContext({ headers: { authorization: 'Bearer keycloak-token' } });
      const result = guard.canActivate(ctx);

      expect(result).toBe(true);
      const req = (ctx.switchToHttp().getRequest() as any);
      expect(req.user).toEqual({ sub: 'user-456', roles: ['subscriber', 'editor'] });
    });

    it('should fall back to empty roles when neither roles nor realm_access is present', () => {
      (verify as jest.Mock).mockReturnValueOnce({
        sub: 'user-789',
      });

      const ctx = createContext({ headers: { authorization: 'Bearer simple-token' } });
      guard.canActivate(ctx);

      const req = (ctx.switchToHttp().getRequest() as any);
      expect(req.user).toEqual({ sub: 'user-789', roles: [] });
    });

    it('should default sub to "unknown" when sub is missing from payload', () => {
      (verify as jest.Mock).mockReturnValueOnce({
        roles: ['viewer'],
      });

      const ctx = createContext({ headers: { authorization: 'Bearer token-no-sub' } });
      guard.canActivate(ctx);

      const req = (ctx.switchToHttp().getRequest() as any);
      expect(req.user.sub).toBe('unknown');
      expect(req.user.roles).toEqual(['viewer']);
    });
  });

  describe('JWT algorithm', () => {
    it('should use HS256 as default when JWT_ALGORITHM is not set', () => {
      delete process.env.JWT_ALGORITHM;
      (verify as jest.Mock).mockReturnValueOnce({ sub: 'u1', roles: [] });

      const ctx = createContext({ headers: { authorization: 'Bearer tok' } });
      guard.canActivate(ctx);

      expect(verify).toHaveBeenCalledWith('tok', 'test-secret-key', {
        algorithms: ['HS256'],
        issuer: 'way2news-auth',
        audience: 'way2news-api',
        clockTolerance: 0,
      });
    });

    it('should use the configured algorithm', () => {
      process.env.JWT_ALGORITHM = 'HS512';
      (verify as jest.Mock).mockReturnValueOnce({ sub: 'u1', roles: [] });

      const ctx = createContext({ headers: { authorization: 'Bearer tok' } });
      guard.canActivate(ctx);

      expect(verify).toHaveBeenCalledWith('tok', 'test-secret-key', {
        algorithms: ['HS512'],
        issuer: 'way2news-auth',
        audience: 'way2news-api',
        clockTolerance: 0,
      });
    });
  });
});
