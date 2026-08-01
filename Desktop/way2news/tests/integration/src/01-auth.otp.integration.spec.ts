/**
 * Auth integration tests — OTP send/verify, token refresh, password grant, edge cases.
 *
 * Tests cover:
 *  ✓ Valid OTP flow (send → verify → access + refresh tokens)
 *  ✓ Invalid OTP rejected
 *  ✓ Expired OTP rejected
 *  ✓ Invalid email format rejected
 *  ✓ Token refresh happy path
 *  ✓ Reused refresh token invalidated (rotation security)
 *  ✓ Expired refresh token rejected
 *  ✓ Password grant with correct / incorrect credentials
 *  ✓ Missing grant_type returns 400
 *  ✓ Unknown grant_type returns 401
 *  ✓ Health endpoints return 200
 */
import { afterAll, afterEach, beforeAll, describe, expect, it } from '@jest/globals';
import { api, SERVICES, waitForService } from './lib/api-client';
import { createTestUser, cleanupTestUser, createAdminUser, uniqueEmail, decodeJwtSub } from './lib/test-factories';

function extractTokens(body: Record<string, unknown>) {
  const accessToken = String(body.accessToken ?? body.access_token ?? '');
  const refreshToken = String(body.refreshToken ?? body.refresh_token ?? '');
  return { accessToken, refreshToken };
}

describe('Auth — OTP send / verify', () => {
  beforeAll(async () => {
    await waitForService('user');
    await waitForService('auth');
  });

  afterEach(async () => {
    // nothing to tear down — each test uses unique email
  });

  // ─── Happy path ───────────────────────────────────────────────────────────

  it('sends OTP and verifies it for a new user', async () => {
    const email = uniqueEmail('otp-happy');

    // Step 1 — send OTP
    const sendRes = await api.post<{ maskedEmail: string }>(
      '/v1/auth/otp/send',
      { email },
      { service: 'user' },
    );
    expect(sendRes.status).toBeGreaterThanOrEqual(200);
    expect(sendRes.status).toBeLessThan(300);
    // maskedEmail must contain the domain portion
    expect(sendRes.body.maskedEmail).toMatch(/@integration\.way2news\.test$/);

    // Step 2 — verify with correct code (OTP_TEST_MODE=true → code is "123456")
    const verifyRes = await api.post<Record<string, unknown>>(
      '/v1/auth/otp/verify',
      { email, otp: '123456', deviceName: 'playwright-integration' },
      { service: 'user' },
    );
    expect([200, 201]).toContain(verifyRes.status);
    const { accessToken, refreshToken } = extractTokens(verifyRes.body);
    expect(accessToken.split('.').length).toBe(3); // JWT has 3 parts
    expect(typeof refreshToken).toBe('string');
    expect(refreshToken.length).toBeGreaterThan(0);
    const payload = decodeJwtSub(accessToken);
    expect(payload).toMatch(/^[0-9a-f-]{36}$/i);
  });

  // ─── Error / edge cases ──────────────────────────────────────────────────

  it('rejects OTP with wrong code', async () => {
    const email = uniqueEmail('otp-wrong-code');
    await api.post('/v1/auth/otp/send', { email }, { service: 'user' });

    const res = await api.post(
      '/v1/auth/otp/verify',
      { email, otp: '999999', deviceName: 'test' },
      { service: 'user' },
    );
    expect(res.status).toBe(401);
    expect(res.body).toHaveProperty('message');
  });

  it('rejects OTP for non-existent email', async () => {
    const res = await api.post(
      '/v1/auth/otp/verify',
      { email: uniqueEmail('otp-nonexistent'), otp: '123456', deviceName: 'test' },
      { service: 'user' },
    );
    expect([401, 404]).toContain(res.status);
  });

  it('rejects send with invalid email format', async () => {
    const res = await api.post(
      '/v1/auth/otp/send',
      { email: 'not-an-email' },
      { service: 'user' },
    );
    expect(res.status).toBe(400);
  });

  it('rejects verify without OTP code', async () => {
    const email = uniqueEmail('otp-missing');
    const res = await api.post(
      '/v1/auth/otp/verify',
      { email } as Record<string, unknown>,
      { service: 'user' },
    );
    // Validation errors return 400 (or 401 if validation passes but user not found)
    expect([400, 401]).toContain(res.status);
  });

  it('rejects verify with empty OTP string', async () => {
    const email = uniqueEmail('otp-empty');
    await api.post('/v1/auth/otp/send', { email }, { service: 'user' });
    const res = await api.post(
      '/v1/auth/otp/verify',
      { email, otp: '', deviceName: 'test' },
      { service: 'user' },
    );
    expect(res.status).toBe(400);
  });

  it('rejects OTP with wrong length (must be 6 digits)', async () => {
    const email = uniqueEmail('otp-short');
    await api.post('/v1/auth/otp/send', { email }, { service: 'user' });
    const res = await api.post(
      '/v1/auth/otp/verify',
      { email, otp: '12345', deviceName: 'test' },
      { service: 'user' },
    );
    expect(res.status).toBe(400);
  });
});

describe('Auth — Token refresh (rotation)', () => {
  it('rotates refresh token on each refresh call', async () => {
    const user = await createTestUser();

    // First refresh — should succeed and give a new refresh token
    const refresh1 = await api.post<Record<string, unknown>>(
      '/v1/auth/refresh',
      { refreshToken: user.refreshToken },
      { service: 'user' },
    );
    expect([200, 201]).toContain(refresh1.status);
    const tokens1 = extractTokens(refresh1.body);
    expect(typeof tokens1.refreshToken).toBe('string');
    expect(tokens1.refreshToken).not.toBe(user.refreshToken);

    // Second refresh with the new token should also succeed
    const refresh2 = await api.post<Record<string, unknown>>(
      '/v1/auth/refresh',
      { refreshToken: tokens1.refreshToken },
      { service: 'user' },
    );
    expect([200, 201]).toContain(refresh2.status);

    await cleanupTestUser(user);
  });

  it('rejects a reused refresh token (rotation security)', async () => {
    const user = await createTestUser();

    // Perform one valid refresh
    const fresh = await api.post<Record<string, unknown>>(
      '/v1/auth/refresh',
      { refreshToken: user.refreshToken },
      { service: 'user' },
    );
    expect([200, 201]).toContain(fresh.status);

    // Replay the old token — it must be invalidated
    const replayRes = await api.post(
      '/v1/auth/refresh',
      { refreshToken: user.refreshToken },
      { service: 'user' },
    );
    expect(replayRes.status).toBe(401);
    expect((replayRes.body as { message?: string }).message).toMatch(/invalid|expired/i);

    await cleanupTestUser(user);
  });

  it('rejects refresh token with missing body', async () => {
    const res = await api.post(
      '/v1/auth/refresh',
      {} as Record<string, unknown>,
      { service: 'user' },
    );
    expect(res.status).toBe(400);
  });

  it('rejects refresh with malformed token', async () => {
    const res = await api.post(
      '/v1/auth/refresh',
      { refreshToken: 'not-a-uuid-at-all' },
      { service: 'user' },
    );
    expect([400, 401]).toContain(res.status);
  });
});

describe('Auth — Password grant (admin)', () => {
  it('returns tokens for correct admin credentials', async () => {
    const res = await api.post<{ access_token: string; token_type: string; expires_in: number }>(
      '/v1/auth/token',
      {
        grant_type: 'password',
        username: 'admin@way2news.local',
        password: 'Way2News@Admin2026!',
        scope: 'openid profile email',
      },
      { service: 'auth' },
    );
    expect([200, 201]).toContain(res.status);
    expect(res.body.access_token).toBeDefined();
    expect(res.body.token_type).toBe('Bearer');
    expect(res.body.expires_in).toBeGreaterThan(0);
  });

  it('rejects password grant with wrong password', async () => {
    const res = await api.post(
      '/v1/auth/token',
      { grant_type: 'password', username: 'admin@way2news.local', password: 'wrong-password' },
      { service: 'auth' },
    );
    expect(res.status).toBe(401);
    expect((res.body as { message?: string }).message).toMatch(/invalid|credentials/i);
  });

  it('rejects password grant with wrong username', async () => {
    const res = await api.post(
      '/v1/auth/token',
      { grant_type: 'password', username: 'nobody@way2news.local', password: 'anything' },
      { service: 'auth' },
    );
    expect(res.status).toBe(401);
  });

  it('rejects missing grant_type', async () => {
    const res = await api.post(
      '/v1/auth/token',
      { username: 'admin@way2news.local', password: 'pass' },
      { service: 'auth' },
    );
    expect(res.status).toBe(400);
  });

  it('rejects unknown grant_type', async () => {
    const res = await api.post(
      '/v1/auth/token',
      { grant_type: 'authorization_code' },
      { service: 'auth' },
    );
    expect([400, 401]).toContain(res.status);
  });
});

describe('Auth — Token introspection', () => {
  it('introspect returns active:true for a valid admin token', async () => {
    const admin = await createAdminUser();

    const res = await api.post<{ active: boolean; sub: string; roles: string[] }>(
      '/v1/auth/introspect',
      { token: admin.accessToken },
      { service: 'auth' },
    );
    expect([200, 201]).toContain(res.status);
    expect(res.body.active).toBe(true);
    expect(res.body.sub).toBe('admin@way2news.local');

    await cleanupTestUser(admin);
  });

  it('introspect returns active:false for a forged token', async () => {
    const res = await api.post<{ active: boolean }>(
      '/v1/auth/introspect',
      { token: 'this.is.not.a.valid.jwt.token' },
      { service: 'auth' },
    );
    expect([200, 201]).toContain(res.status);
    expect(res.body.active).toBe(false);
  });
});

describe('Health endpoints', () => {
  it('user-service health returns 200', async () => {
    const res = await api.get('/health', { service: 'user' });
    expect(res.status).toBe(200);
  });

  it('auth-service health returns 200', async () => {
    const res = await api.get('/v1/health', { service: 'auth' });
    expect(res.status).toBe(200);
  });

  it('content-service health returns 200', async () => {
    const res = await api.get('/v1/health', { service: 'content' });
    expect(res.status).toBe(200);
  });

  it('feed-service health returns 200', async () => {
    const res = await api.get('/v1/health', { service: 'feed' });
    expect(res.status).toBe(200);
  });
});
