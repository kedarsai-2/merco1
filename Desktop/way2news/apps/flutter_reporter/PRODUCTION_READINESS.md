# Flutter Reporter — production readiness checklist
Last updated: 2026-07-12

## Status: NEEDS WORK (core reporter flows ready; store signing still required)

### Verified (2026-07-12)
- [x] `flutter analyze` — no issues
- [x] `flutter test` — 11 unit/widget tests pass
- [x] User-safe auth + dashboard + draft/submit error copy (no raw Dio leaks)
- [x] Debug API points at gateway `http://localhost:8081/v1` (aligned with Docker)
- [x] Release APK uses `API_BASE_URL=https://api.way2news.com/v1` via `distribute-flutter-reporter.sh`
- [x] macOS sandbox includes `network.client` for local API calls
- [x] Android release signing template (`key.properties.example`)
- [x] Authenticated reporters can create/update/list own drafts via content-service
- [x] Submit for review syncs draft to server (editors publish from CMS)
- [x] API smoke test: `bash scripts/verify-flutter-reporter-api.sh`

### Reporter flows
- [x] Email + OTP login (`/auth/otp/send`, `/auth/otp/verify`)
- [x] Secure token storage + refresh on 401
- [x] Dashboard loads profile + stories from API when online
- [x] Offline fallback with cached/demo assignments in debug
- [x] Create/edit draft → sync to `POST/PATCH /articles`
- [x] Submit for review → POST /articles/:id/submitForReview + updates local state optimistically

### Still blocking store / field rollout
- [ ] Create release keystore + `android/key.properties` (never commit secrets)
- [ ] iOS App Store signing / provisioning
- [ ] `FIREBASE_ANDROID_APP_ID_REPORTER` for App Distribution
- [x] Backend `pending_review` workflow + editor queue (backend done; flutter_reporter submitForReview wired via ReporterApiClient.submitForReview)
- [x] Assignments API (`GET/PATCH /assignments`, loaded on dashboard)
- [x] Media upload via presign API (`POST /media/presign` → PUT → confirm)
- [ ] CI CD + crash reporting on reporter builds

### Local ops
```bash
# Start stack (if not running)
docker compose -f docker-compose.prod.yml up -d

# Reporter API smoke test (OTP test email + code 123456)
# Uses Docker network if host :8081 is blocked (e.g. Cursor proxy conflict)
npm run verify:flutter-reporter

# Flutter tests
cd apps/flutter_reporter && flutter analyze && flutter test

# Run against local gateway
cd apps/flutter_reporter && flutter run -d macos

# Production APK
API_BASE_URL=https://api.way2news.com/v1 npm run distribute:flutter-reporter
```

### Test credentials (Docker OTP_TEST_MODE)
| Field | Value |
|-------|-------|
| Email | `reporter@integration.way2news.test` |
| OTP | `123456` |
