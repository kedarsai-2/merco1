# Beta Rollback Plan

Document: beta/BETA_ROLLBACK_PLAN.md  
Commit baseline: b223f50 (RC1)  
Date: 2026-08-01

---

## Purpose

This document defines rollback procedures for three scenarios during closed-beta:
1. A critical bug discovered in the mobile apps
2. A backend service regression
3. A database migration failure

---

## 1. Mobile App Rollback

### Via Play Store Internal Testing Track

If a new APK/AAB was uploaded to the Play Store internal testing track:

1. Log in to [Google Play Console](https://play.google.com/console)
2. Select the app → Closed testing → Internal testing
3. Click **Edit release**
4. Revert to the previous release or deactivate the new release
5. Google Play will serve the previous version to testers within ~1 hour

### Via Direct APK Distribution (sideloading)

If APKs were distributed directly (e.g. via Firebase App Distribution or email):

1. Archive the problematic APK (do not delete — keep for debugging)
2. Re-distribute the previous signed APK to testers
3. Testers must manually uninstall and reinstall (downgrade requires uninstall)
   ```bash
   adb uninstall com.way2news.flutter_user
   adb install path/to/previous-release.apk
   ```

### Via Firebase App Distribution (if used)

1. Firebase Console → App Distribution → select the problematic release
2. Click **Disable release** to prevent further downloads
3. Testers who already downloaded must be re-invited to the previous release

---

## 2. Backend Service Rollback

### Docker Compose (single-server beta)

```bash
# Identify the previous working image tag
docker images | grep way2news

# Roll back a single service
docker compose -f docker-compose.prod.yml stop <service-name>
docker compose -f docker-compose.prod.yml rm -f <service-name>

# Update image tag in docker-compose.prod.yml to the previous version
# Then restart
docker compose -f docker-compose.prod.yml up -d <service-name>
```

### Kubernetes (if using k8s)

```bash
# Roll back to the previous deployment
kubectl rollout undo deployment/<service-name> -n way2news-beta

# Verify rollback
kubectl rollout status deployment/<service-name> -n way2news-beta
```

### Verify after rollback

```bash
curl https://api.<your-domain>/v1/health
```

All services must return `{"status":"ok"}`.

---

## 3. Database Migration Rollback

### Strategy

Migrations in this project are **forward-only** (no down migrations). The rollback strategy depends on the type of migration:

| Migration type | Rollback approach |
|----------------|------------------|
| Add column (nullable) | Column is backward-compatible; no rollback needed for additive changes |
| Add table | Drop table if empty; restore from snapshot if data exists |
| Rename column | Restore from pre-migration snapshot |
| Drop column / table | Restore from pre-migration snapshot |
| Data transformation | Restore from pre-migration snapshot |

### Pre-migration snapshot (must be taken before any migration run)

```bash
# PostgreSQL dump
pg_dump \
  -h <host> -U <user> -d <db-name> \
  -Fc -f "beta-pre-migration-$(date +%Y%m%d-%H%M%S).pgdump"

# Upload to S3 or equivalent immediately
aws s3 cp beta-pre-migration-*.pgdump s3://<your-backup-bucket>/beta-snapshots/
```

### Restore from snapshot

```bash
# Stop all services first
docker compose -f docker-compose.prod.yml down

# Restore
pg_restore \
  -h <host> -U <admin-user> -d <db-name> \
  --clean --if-exists \
  beta-pre-migration-<timestamp>.pgdump

# Restart services (they will skip migration since SKIP_MIGRATIONS=true)
docker compose -f docker-compose.prod.yml up -d
```

---

## 4. Escalation Contacts

Define these contacts before starting the closed beta:

| Role | Contact | When to escalate |
|------|---------|-----------------|
| On-call engineer | <fill in> | Any BLOCKER discovered during beta |
| Database admin | <fill in> | Migration failure or data loss |
| Product owner | <fill in> | Decision to halt or continue beta |
| Firebase support | https://firebase.google.com/support | FCM delivery failure at scale |

---

## 5. Rollback Decision Criteria

Initiate rollback if any of the following occur:

- More than 25% of testers report the same crash
- Authentication (OTP/JWT) is completely broken
- Content feeds are empty for all users (not a data issue)
- Any data loss or data corruption incident
- Security vulnerability confirmed (unauthorized data access, token leakage)
- Backend health check fails for more than 5 minutes

**Do not rollback for**: isolated device-specific crashes, UI glitches, or issues affecting fewer than 3 testers with known workarounds.

---

## 6. Communication Template

When a rollback is executed, notify beta testers:

```
Subject: [BETA UPDATE] App rollback in progress

We've identified an issue in the current beta build and are rolling back
to the previous version. No action is required on your part if you're using
the Play Store testing track. If you received an APK directly, we'll send
a replacement shortly.

Thank you for your patience.
```
