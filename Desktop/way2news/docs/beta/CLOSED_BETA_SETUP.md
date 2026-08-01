# Closed-Beta Environment Setup

Document: beta/CLOSED_BETA_SETUP.md  
Commit baseline: b223f50 (RC1)  
Date: 2026-08-01

---

## Overview

This document describes the steps required to bring up a production-like beta environment for closed-beta distribution. All steps are operator actions — no additional code changes are required from this baseline.

---

## 1. Infrastructure Requirements

### Compute
- Minimum: 2 vCPU / 4 GB RAM per service group (backend can co-locate for beta)
- Recommended: managed container platform (AWS ECS, GCP Cloud Run, or Kubernetes)
- All 7 backend services must be reachable via HTTPS

### Database
- PostgreSQL 16+ with PostGIS and pgcrypto extensions
- Minimum: 2 vCPU / 8 GB RAM, 50 GB SSD (RDS db.t3.medium or equivalent)
- Run all 26 migration files before starting services (see Section 4)
- Enable automated backups (daily, 7-day retention minimum)

### Redis
- Required for session-aware rate limiting and caching
- Minimum: Redis 7.0+, 1 GB (ElastiCache cache.t3.micro or equivalent)

### Object Storage
- For media uploads: S3-compatible bucket with presigned URL support
- Set `MEDIA_STORAGE_BUCKET` and `MEDIA_STORAGE_ENDPOINT` in content-service

### Kafka (optional for beta)
- Kafka is disabled by default (`KAFKA_ENABLED=false`)
- Do not enable for closed-beta unless analytics streaming is required
- Analytics events will be lost (not queued) when Kafka is disabled — acceptable for beta

---

## 2. Domain and TLS

- Provision an API domain: `api.<your-domain>` (e.g. `api.beta.example.com`)
- Issue a TLS certificate (Let's Encrypt via Certbot, or cloud load balancer)
- Configure HTTPS with TLS 1.2+ (TLS 1.3 preferred)
- Configure CORS: set `CORS_ORIGIN=https://<your-web-app-domain>` in all services
- App Links (deep links from push notifications): host `/.well-known/assetlinks.json` at your app domain

### `assetlinks.json` template
```json
[{
  "relation": ["delegate_permission/common.handle_all_urls"],
  "target": {
    "namespace": "android_app",
    "package_name": "com.way2news.flutter_user",
    "sha256_cert_fingerprints": ["<SHA256_OF_YOUR_UPLOAD_KEYSTORE>"]
  }
}]
```
Get the fingerprint: `keytool -printcert -jarfile app-release.apk | grep SHA256`

---

## 3. Environment Configuration

Copy `deployments/env/.env.prod` as a starting point. Set all `${...}` substitutions and `REPLACE_*` placeholders. Critical values:

| Variable | Service | Value |
|----------|---------|-------|
| `JWT_SECRET` | All | `openssl rand -hex 64` |
| `POSTGRES_PASSWORD` | All | Strong random password |
| `REDIS_PASSWORD` | All | Strong random password |
| `SMTP_*` / `OTP_EMAIL_*` | user-service | SMTP provider credentials |
| `FIREBASE_SERVICE_ACCOUNT_KEY` | notification-service | Base64 Firebase SA JSON |
| `CORS_ORIGIN` | All | `https://<your-web-app-domain>` |
| `JWT_ISSUER` | All | `https://auth.<your-domain>` |
| `JWT_AUDIENCE` | All | `https://api.<your-domain>` |
| `OTP_EMAIL_FROM` | user-service | `noreply@<your-domain>` |

Use a secrets manager (AWS Secrets Manager, HashiCorp Vault) for all credentials. Never store plaintext secrets in environment files that touch version control.

---

## 4. Database Migration

Run migrations in order before starting any service. Each service manages its own schema:

```bash
# Set these for the migration run:
export POSTGRES_HOST=<host>
export POSTGRES_PORT=5432
export POSTGRES_DB=<db-name>
export POSTGRES_USER=<admin-user>
export POSTGRES_PASSWORD=<admin-password>
export SKIP_MIGRATIONS=false
export AUTO_MIGRATE=true

# Start each service once to run migrations, then stop if desired
docker compose -f docker-compose.prod.yml up auth-service user-service content-service \
  feed-service notification-service analytics-service monetization-service --no-deps
```

After migrations complete, set `SKIP_MIGRATIONS=true` / `AUTO_MIGRATE=false` for normal operation.

Confirm 26 migration files applied:
```
analytics-service:     2 migrations
content-service:       8 migrations
feed-service:          2 migrations
monetization-service:  1 migration
notification-service:  3 migrations
user-service:          8 migrations (includes OTP, sessions, device tokens, bookmarks, hidden articles, users)
```

---

## 5. Beta Data Seeding

**Use isolated beta data only.** Do not use developer credentials or copy from any production environment.

### Seed accounts
```bash
# Create via admin API or directly via psql — example roles:
# - 1 super-admin (for console access)
# - 2 editors (for content workflow)
# - 2 reporters (to test reporter app)
# - 5 reader accounts (for tester distribution)
```

### Seed content
- Create at least 20 articles across 3+ categories to populate feeds
- Create at least 1 video article
- Create at least 1 poll
- Mark articles as `PUBLISHED` with real `published_at` timestamps
- Label all seed content clearly (e.g. in title: "[BETA TEST]") so testers can distinguish it from live news

### Never display seed content as real news
- Do not use real news headlines or copied news content in seed data
- Use clearly fictional or placeholder article content

---

## 6. Health Check Verification

Before distributing to testers, verify all services are healthy:

```bash
curl https://api.<your-domain>/v1/health   # auth-service
curl https://api.<your-domain>/v1/health   # user-service (port 3001 in internal routing)
# ... etc for all 7 services
```

All must return HTTP 200:
```json
{"service":"<service-name>","status":"ok","timestamp":"..."}
```

---

## 7. Legal Pages

The following URLs must be reachable before distributing to external testers:

| Page | Required URL | Status |
|------|-------------|--------|
| Privacy Policy | `https://<your-domain>/privacy` | PENDING — must be hosted |
| Terms of Service | `https://<your-domain>/terms` | PENDING — must be hosted |
| Support | `https://<your-domain>/support` or `mailto:support@<your-domain>` | PENDING |
| Account deletion | `https://<your-domain>/account/delete` or in-app flow | PENDING |

Google Play requires a privacy policy URL at app submission time.

---

## 8. Monitoring

Enable before opening to beta testers:

- Structured JSON logging from all services (already configured via `LoggingInterceptor`)
- Crashlytics initialized in the reader app (`CRASH_REPORTING_ENABLED=true`)
- Set `LOG_LEVEL=info` for beta (use `warn` only after stability is confirmed)
- Configure log aggregation (CloudWatch, GCP Logging, or ELK) to capture service logs
- Set up alerting for 5xx error spikes and health check failures

---

## 9. Scheduled Jobs

Verify these background jobs run correctly in the beta environment:

| Job | Service | Schedule |
|-----|---------|----------|
| OTP record cleanup (expired OTPs) | user-service | Every 10 minutes (or DB-level TTL) |
| Article scheduling (publish at scheduled time) | content-service | Every minute |
| Session expiry cleanup | user-service | Daily |
| Analytics aggregation | analytics-service | Hourly |

---

## 10. Rollback Preparation

See `BETA_ROLLBACK_PLAN.md` for the complete rollback procedure.

Before starting the beta:
- [ ] Database snapshot taken (labeled with beta start date)
- [ ] Current Docker image tags recorded
- [ ] Current Flutter APK versions archived
- [ ] Rollback procedure reviewed by the on-call engineer
