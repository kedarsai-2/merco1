export function validateProductionConfig(
  env: NodeJS.ProcessEnv = process.env,
): void {
  if (env.NODE_ENV !== 'production') return;

  if (env.OTP_TEST_MODE !== 'false') {
    throw new Error('OTP_TEST_MODE must be exactly "false" in production');
  }

  const provider = env.OTP_EMAIL_PROVIDER?.trim().toLowerCase();
  if (!provider || !['smtp', 'sendgrid', 'ses'].includes(provider)) {
    throw new Error(
      'OTP_EMAIL_PROVIDER must be smtp, sendgrid, or ses in production',
    );
  }

  const origins = (env.CORS_ORIGIN ?? '')
    .split(',')
    .map((origin) => origin.trim())
    .filter(Boolean);
  if (
    origins.length === 0 ||
    origins.some(
      (origin) =>
        origin === '*' ||
        !origin.startsWith('https://') ||
        origin.includes('localhost') ||
        origin.includes('127.0.0.1'),
    )
  ) {
    throw new Error(
      'CORS_ORIGIN must contain only explicit HTTPS production origins',
    );
  }

  if (
    env.RATE_LIMIT_REDIS_ENABLED !== 'true' ||
    env.RATE_LIMIT_FAIL_CLOSED !== 'true' ||
    !env.REDIS_HOST ||
    !env.REDIS_PASSWORD
  ) {
    throw new Error(
      'Production rate limiting requires authenticated Redis with fail-closed behavior',
    );
  }
}
