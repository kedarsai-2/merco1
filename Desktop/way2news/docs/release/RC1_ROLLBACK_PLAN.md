# RC1 Rollback Plan

## Android APK Rollback

### Play Store staged rollout
- Deploy to 10% of users first (Play Console → Release → Staged rollout)
- Monitor Crashlytics for crash-free rate for 24 hours before expanding
- If crash-free rate drops below 99%: pause rollout in Play Console immediately

### Emergency rollback
1. Play Console → Android vitals → Stop rollout (immediately halts new installs of this version)
2. Play Console → Releases → Promote previous stable release to 100%
3. The previous APK continues to function on devices that already installed RC1 (no forced downgrade possible)

### APK cache
Keep the last 3 signed APKs archived (CI artifact or secure storage).

---

## Backend Rollback

### Docker image versioning
Each service image is tagged with `SERVICE_VERSION` env var. Before deploying RC1:
```bash
# Tag current running images as "rollback"
docker tag way2news-auth-service:latest way2news-auth-service:rollback-pre-rc1
# Repeat for all 7 services
```

### Rollback procedure (per service)
```bash
# Update docker-compose.prod.yml to use rollback tag
# Or deploy the previous commit
git checkout <previous-stable-sha>
docker compose -f docker-compose.prod.yml up -d --build auth-service
```

### Database rollback
- RC1 adds migrations (see `services/*/migrations/`). Migrations are non-destructive (additive columns/tables only in RC1).
- To rollback: deploy previous code version. The extra columns/tables are ignored by older code.
- No destructive DDL (DROP TABLE, DROP COLUMN) is present in RC1 migrations.

---

## Readiness Checklist Before Rollback

Before triggering a rollback, confirm:
1. Is the issue reproducible on the current production version? If yes, rollback does not help.
2. Is there a database migration that cannot be reversed? (RC1: No — all additive)
3. Is user data at risk? Rollback only if it protects users more than continuing.

---

## Communication

- Internal: Notify engineering team via designated channel
- External: If >1% of users are affected, post a status update at `status.way2news.com` (to be provisioned)
- App store rating monitoring: Check for sudden rating drops within 48h of release
