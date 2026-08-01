# NexVaani — Environment Variable Matrix

All services read configuration exclusively from environment variables.
No secret defaults exist in production code.

---

## New Variables Added in This Pass

| Variable | Service | Required | Default (dev) | Description |
|---|---|---|---|---|
| `OTP_RESEND_COOLDOWN_SECONDS` | user-service | No | 60 | Minimum seconds between OTP sends to same recipient |
| `OTP_MAX_SENDS_PER_WINDOW` | user-service | No | 5 | Max OTP sends per recipient per window |
| `OTP_SEND_WINDOW_SECONDS` | user-service | No | 3600 | Window length for per-recipient send counter |
| `OTP_HMAC_SECRET` | user-service | **Yes in prod** | dev insecure | HMAC secret for hashing recipient addresses in Redis keys |

## Pre-existing Variables (rebrand-sensitive defaults)

| Variable | Old default | New default | Description |
|---|---|---|---|
| `JWT_ISSUER` | `way2news-auth` | `nexvaani-auth` | JWT issuer claim |
| `JWT_AUDIENCE` | `way2news-api` | `nexvaani-api` | JWT audience claim |
| `REPORTER_EMAIL_SUFFIX` | `@reporter.way2news` | `@reporter.nexvaani` | Email domain for reporter role assignment |
| `OTP_TEST_EMAIL_SUFFIX` | `@integration.way2news.test` | `@integration.nexvaani.test` | Test-mode bypass suffix |
| `RATE_LIMIT_REDIS_PREFIX` | `way2news:ratelimit` | `nexvaani:ratelimit` | Redis key prefix for IP rate limiting |
| `KAFKA_TOPIC_PREFIX` | `way2news` | `nexvaani` | Prefix for Kafka topics |
| `KAFKA_CLIENT_ID` | `way2news` | `nexvaani` | Kafka client ID |
| `POSTGRES_DB` | `way2news` | `nexvaani` | Default database name |
| `OTP_EMAIL_FROM` | `noreply@way2news.example` | `noreply@nexvaani.example` | Fallback from address (prod must set this) |

## Production Startup Validation

The following are checked at startup (fail-fast if missing in production):
- `JWT_SECRET`
- `POSTGRES_*` connection variables
- `OTP_EMAIL_PROVIDER` + corresponding credentials
- `OTP_HMAC_SECRET` (user-service)
- `REDIS_HOST` (user-service, required for OTP rate limiting)
- `FIREBASE_CREDENTIALS_PATH` (notification-service, when FCM enabled)

See `.env.example` for the full list with descriptions.
