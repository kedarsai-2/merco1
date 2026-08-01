import { validateProductionConfig } from './production-config';

const validProductionEnv: NodeJS.ProcessEnv = {
  NODE_ENV: 'production',
  OTP_TEST_MODE: 'false',
  OTP_EMAIL_PROVIDER: 'smtp',
  CORS_ORIGIN: 'https://app.nexvaani.example',
  RATE_LIMIT_REDIS_ENABLED: 'true',
  RATE_LIMIT_FAIL_CLOSED: 'true',
  REDIS_HOST: 'redis.internal',
  REDIS_PASSWORD: 'test-only-password',
};

describe('validateProductionConfig', () => {
  it('accepts an explicit fail-closed production configuration', () => {
    expect(() => validateProductionConfig(validProductionEnv)).not.toThrow();
  });

  it.each([undefined, 'true'])(
    'rejects OTP_TEST_MODE=%s in production',
    (value) => {
      expect(() =>
        validateProductionConfig({
          ...validProductionEnv,
          OTP_TEST_MODE: value,
        }),
      ).toThrow('OTP_TEST_MODE');
    },
  );

  it.each([
    '*',
    'http://app.nexvaani.example',
    'http://localhost:3000',
  ])('rejects unsafe CORS origin %s', (origin) => {
    expect(() =>
      validateProductionConfig({
        ...validProductionEnv,
        CORS_ORIGIN: origin,
      }),
    ).toThrow('CORS_ORIGIN');
  });

  it('rejects a production limiter that can fall back per instance', () => {
    expect(() =>
      validateProductionConfig({
        ...validProductionEnv,
        RATE_LIMIT_FAIL_CLOSED: 'false',
      }),
    ).toThrow('fail-closed');
  });

  it('does not impose production dependencies in test mode', () => {
    expect(() => validateProductionConfig({ NODE_ENV: 'test' })).not.toThrow();
  });
});
