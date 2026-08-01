# NexVaani — Rollback and Recovery

---

## Decision Criteria

Roll back when any of the following are observed in production:

- Health endpoint returns non-200 for > 2 minutes.
- Error rate on any service > 5% for > 5 minutes (watch Grafana: `observability/grafana/`).
- OTP delivery failure rate > 10% (Prometheus: `otp_send_failure_total`).
- Data integrity error (Postgres constraint violation in logs).
- Critical security incident (compromised secret, mass account takeover attempt).

---

## Backend Rollback

### Fast rollback — Docker image tag revert

```bash
# Stop current containers
docker compose -f docker-compose.prod.yml down

# Edit docker-compose.prod.yml: revert image tags to previous version
# Then redeploy
docker compose -f docker-compose.prod.yml --env-file /deploy/.env.prod up -d

# Verify health
curl -f https://beta-api.nexvaani.in/health/live
```

### Database migration rollback

If the deployment included a schema migration:

```bash
# Check migration history
cd services/<service-name>
npm run migrate:status

# Roll back last migration
npm run migrate:undo
```

Always snapshot the database before a migration:

```bash
pg_dump -Fc nexvaani > nexvaani_backup_$(date +%Y%m%d_%H%M%S).dump
```

### Redis state

OTP rate-limit keys expire automatically (max TTL = OTP_SEND_WINDOW_SECONDS, default 3600 s). No manual flush required for rollback. If a Redis key corruption is suspected:

```bash
redis-cli -h <host> SCAN 0 MATCH "nexvaani:otp:*" COUNT 1000
# Flush only otp-namespace keys if needed:
redis-cli -h <host> --scan --pattern "nexvaani:otp:*" | xargs redis-cli -h <host> DEL
```

---

## Android Rollback

Google Play: use the staged rollout halt + rollback feature in Play Console.

- Reader: `com.nexvaani.reader` — halt rollout; previous release remains live.
- Reporter: `com.nexvaani.reporter` — same procedure.

For beta (Firebase App Distribution): distribute the previous APK to the same tester group.

---

## iOS Rollback

App Store Connect: if an update was submitted, use "Remove from sale" then re-enable the previous version. For TestFlight, stop distributing the new build and re-invite testers to the previous build.

---

## Secret Rotation (security incident)

If `JWT_SECRET` or `OTP_HMAC_SECRET` is compromised:

1. Generate new secret (at least 32 bytes):
   ```bash
   openssl rand -hex 32
   ```
2. Update the secret in vault and re-deploy all affected services simultaneously.
3. For JWT_SECRET: all existing tokens are immediately invalidated. Users must re-authenticate.
4. For OTP_HMAC_SECRET: existing OTP rate-limit counters in Redis are effectively reset (old keys no longer map to the same hash). This briefly allows additional OTP sends; monitor for abuse.

---

## Incident Log Template

```
Date:
Incident description:
Services affected:
Severity:
Detection time:
Response start:
Rollback completed:
Root cause (post-mortem):
Preventive action:
```

Record all incidents here or in an external incident tracker.
