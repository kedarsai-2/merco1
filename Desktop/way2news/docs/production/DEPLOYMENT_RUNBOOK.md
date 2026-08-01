# NexVaani — Deployment Runbook

**Status:** BLOCKED_BY_OPERATOR  
Infrastructure provisioning (OA-4 through OA-7 in `OPERATOR_ACTIONS.md`) must complete before any deployment step can be executed.

This runbook covers first-time beta deployment and subsequent production promotion.

---

## 0. Pre-flight Checklist

Run this before every deployment:

```bash
# From repository root
bash scripts/check-brand-regression.sh      # must exit 0
npm test                                     # must be ≥ 259/260
cd apps/flutter_user && flutter analyze lib/ # must be 0 errors
cd apps/flutter_reporter && flutter analyze lib/ # must be 0 errors
```

Confirm all items in `docs/production/SECURITY_CHECKLIST.md` with status PASS or BLOCKED_BY_OPERATOR are in the expected state.

---

## 1. Backend Services

### 1a. Environment

Create `/deploy/.env.prod` from `.env.example`. Required vars (non-exhaustive):

```
NODE_ENV=production
JWT_SECRET=<vault>
POSTGRES_HOST=<host>
POSTGRES_PORT=5432
POSTGRES_DB=nexvaani
POSTGRES_USER=<user>
POSTGRES_PASSWORD=<vault>
REDIS_HOST=<host>
REDIS_PORT=6379
OTP_HMAC_SECRET=<vault — 32 bytes hex>
OTP_EMAIL_PROVIDER=smtp
OTP_EMAIL_HOST=<smtp host>
OTP_EMAIL_FROM=noreply@nexvaani.in
OTP_EMAIL_AUTH_PASS=<vault>
KAFKA_BROKERS=<broker:9092>
KAFKA_TOPIC_PREFIX=nexvaani
JWT_ISSUER=nexvaani-auth
JWT_AUDIENCE=nexvaani-api
```

### 1b. First-time database migration

```bash
cd services/user-service && npm run migrate
cd services/content-service && npm run migrate
# repeat for each service with migrations
```

### 1c. Start services

```bash
docker compose -f docker-compose.prod.yml --env-file /deploy/.env.prod up -d
```

### 1d. Health checks

```bash
curl -f https://beta-api.nexvaani.in/health/live
curl -f https://beta-api.nexvaani.in/health/ready
```

Both must return HTTP 200 before proceeding.

---

## 2. Android Apps

### 2a. Build release AAB (Reader)

```bash
cd apps/flutter_user
flutter build appbundle --release \
  --dart-define=API_BASE_URL=https://beta-api.nexvaani.in/v1 \
  --dart-define=ENVIRONMENT=beta
```

Output: `build/app/outputs/bundle/release/app-release.aab`

Signing: configure `android/key.properties` with reader keystore (see OA-1 in `OPERATOR_ACTIONS.md`).

### 2b. Build release AAB (Reporter)

```bash
cd apps/flutter_reporter
flutter build appbundle --release \
  --dart-define=API_BASE_URL=https://beta-api.nexvaani.in/v1 \
  --dart-define=ENVIRONMENT=beta
```

### 2c. Verify application ID

```bash
aapt dump badging build/app/outputs/bundle/release/app-release.aab \
  | grep package:
# Expected: package: name='com.nexvaani.reader'
```

### 2d. Record artifacts

Update `docs/production/RELEASE_ARTIFACTS.md` with filenames, versionName/Code, file size, SHA-256, and signing certificate fingerprint.

---

## 3. iOS Apps (operator Xcode required)

```bash
cd apps/flutter_user
flutter build ipa --release \
  --dart-define=API_BASE_URL=https://beta-api.nexvaani.in/v1 \
  --dart-define=ENVIRONMENT=beta
```

Archive, export, and distribute via Xcode Organizer or `xcodebuild -exportArchive`.

Bundle IDs: `com.nexvaani.reader` (user), `com.nexvaani.reporter` (reporter).

---

## 4. Web Admin / CMS

```bash
cd apps/admin-dashboard
npm run build
# Deploy dist/ to hosting (nginx, Vercel, S3 + CloudFront, etc.)

cd apps/editor-cms
npm run build
# Deploy dist/ to hosting
```

Set `VITE_API_BASE_URL` to point to beta backend.

---

## 5. Post-deployment Smoke Test

After backend is up and APKs are installed on a test device:

1. Register a new account via OTP — verify email arrives.
2. Read an article in a non-English language.
3. Submit a story from the reporter app — verify it appears in editor CMS.
4. Trigger a push notification from the admin panel — verify receipt on device.
5. Check Crashlytics in Firebase Console — no unexpected crashes.

---

## 6. Rollback

See `docs/production/ROLLBACK_AND_RECOVERY.md` for rollback procedures.
