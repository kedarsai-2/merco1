# Flutter User — production readiness checklist
Last updated: 2026-07-12

## Status: NEEDS WORK (guest browse + core flows ready; store signing still required)

### User-facing errors (2026-07-09)
- [x] `Failure.userMessage` / `userTitle` — no raw `Failure.toString()` or Dio leaks in UI
- [x] Feed, search, auth, comments, category feeds, notifications use `AppErrorView` / `AppErrorBanner`
- [x] Admin + Editor: `getApiErrorMessage`, toasts on mutations, demo-data banner when API unreachable
- [x] Reporter: sanitized auth + dashboard + draft/submit errors

- [x] Browse home feed, articles, search, and categories without sign-in
- [x] Onboarding → home (optional sign-in from profile / home / login)
- [x] Local bookmarks work on device for guests
- [x] `content-service` exposes public `GET /articles`, `GET /search` (published-only for anonymous)
- [x] Release APK build uses `API_BASE_URL=https://api.way2news.com/v1` via `distribute-flutter-user.sh`
- [x] Debug default API points at gateway `http://localhost:8080/v1`
- [x] Deploy: `npm run docker:redeploy:guest` (rebuild content-service, seed, verify)

### Fixed in prior hardening passes
- [x] Refresh token lookup (SHA-256 equality; was broken bcrypt re-hash)
- [x] Invalid refresh → HTTP 401
- [x] Android release signing config + `key.properties.example` (upload keystore still required)
- [x] Reading history page wired to `GET /users/me/history`
- [x] `POST /users/me/history` records reads when opening articles
- [x] Comments list no longer returns fake sample threads in API mode
- [x] Bookmarks list resolves API article IDs (local prefs IDs + live article fetch)

### Still blocking store release
- [ ] Create release keystore + `android/key.properties` (never commit secrets)
- [ ] iOS App Store signing / provisioning / ExportOptions
- [x] Server-side bookmarks sync API (synced on toggle + login via /users/me/bookmarks)
- [x] Real comments API (GET/POST /articles/:id/comments wired)
- [x] WebSocket breaking news (`REALTIME_WS_ENABLED=true`)
- [ ] Firebase messaging SDK in flutter_user (use `PUSH_TOKEN` dart-define today)
- [ ] CI CD store upload + crash reporting
- [ ] Full mobile release QA on signed Android/iOS builds

### Local ops
```bash
# Guest-ready Docker stack (content-service public reads + seed data)
npm run docker:redeploy:guest

# Flutter integration tests (macOS default device)
npm run test:flutter-user:integration

# Android signing setup
cp apps/flutter_user/android/key.properties.example apps/flutter_user/android/key.properties
# edit passwords + point storeFile at your .jks

# Production APK (sets API_BASE_URL)
API_BASE_URL=https://api.way2news.com/v1 bash scripts/distribute-flutter-user.sh
```
