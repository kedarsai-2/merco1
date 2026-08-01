const { readFileSync } = require('node:fs');
const { resolve } = require('node:path');

function read(path) {
  return readFileSync(resolve(process.cwd(), path), 'utf8');
}

function requireMatch(text, pattern, message) {
  if (!pattern.test(text)) throw new Error(message);
}

function rejectMatch(text, pattern, message) {
  if (pattern.test(text)) throw new Error(message);
}

const compose = read('docker-compose.prod.yml');
const example = read('.env.example');
const gateway = read('deployments/docker/nginx-api-gateway.conf');

requireMatch(
  compose,
  /OTP_TEST_MODE:\s*"false"/,
  'Production compose must force OTP_TEST_MODE=false',
);
requireMatch(
  compose,
  /RATE_LIMIT_FAIL_CLOSED:\s*"true"/,
  'Production rate limiting must fail closed',
);
requireMatch(
  compose,
  /CORS_ORIGIN:\s*"\$\{CORS_ORIGIN:\?/,
  'Production CORS origins must be explicitly supplied',
);
rejectMatch(
  compose,
  /way2news-local|POSTGRES_PASSWORD:\s*postgres|JWT_SECRET:\s*way2news/,
  'Production compose contains a development secret or credential',
);
rejectMatch(
  compose,
  /-\s*"(3000|3001|3002|3003|3004|3005|3006|5433):/,
  'Internal services or PostgreSQL must not publish host ports',
);

requireMatch(
  example,
  /^OTP_TEST_MODE=false$/m,
  '.env.example must use the safe production OTP default',
);
requireMatch(
  example,
  /^VAULT_ENV_FALLBACK=false$/m,
  'Production secret-store fallback must be disabled',
);
requireMatch(
  example,
  /^WAF_ENABLED=true$/m,
  'Production example must require WAF',
);

for (const path of [
  '/v1/monetization',
  '/v1/plans',
  '/v1/subscriptions',
  '/v1/payments',
]) {
  requireMatch(
    gateway,
    new RegExp(String.raw`location ${path} \{\s*return 404;`),
    `${path} must remain publicly disabled`,
  );
}

console.log('Production configuration checks passed');
