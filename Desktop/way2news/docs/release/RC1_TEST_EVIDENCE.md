# RC1 Test Evidence

All commands run on 2026-08-01. Working directory: `/Users/saichaitanya/Desktop/way2news`.

---

## Tool Versions

```
Flutter 3.41.1 • channel stable
Dart SDK version: 3.11.0
Node v22.17.1 / npm 10.9.2
OpenJDK 21.0.10 (Homebrew)
Docker 29.6.1 / Docker Compose v5.2.0
```

---

## dart format — flutter_user

```
Command: dart format lib/ test/ --set-exit-if-changed
Working dir: apps/flutter_user/

Formatted test/unit/features/content/api_content_repository_is_liked_test.dart
Formatted 226 files (1 changed) in 30.09 seconds.
Exit code: 0
```

## dart format — flutter_reporter

```
Command: dart format lib/ test/ --set-exit-if-changed
Working dir: apps/flutter_reporter/

Formatted lib/features/reporter/presentation/screens.dart
Formatted test/unit/reporter_notifier_test.dart
Formatted test/unit/taxonomy_test.dart
Formatted test/widget_test.dart
Formatted 25 files (12 changed) in 2.01 seconds.
Exit code: 0
```

---

## flutter analyze — flutter_user

```
Command: flutter analyze lib/
Working dir: apps/flutter_user/

Analyzing lib...
No issues found! (ran in 27.3s)
Exit code: 0
```

## flutter analyze — flutter_reporter

```
Command: flutter analyze lib/
Working dir: apps/flutter_reporter/

Analyzing lib...
No issues found! (ran in 31.0s)
Exit code: 0
```

---

## flutter test — flutter_user

```
Command: flutter test test/
Working dir: apps/flutter_user/

04:52 +364: All tests passed!
Exit code: 0
Total: 364 tests passed
```

## flutter test — flutter_reporter

```
Command: flutter test test/
Working dir: apps/flutter_reporter/

00:05 +38: All tests passed!
Exit code: 0
Total: 38 tests passed
```

---

## flutter build apk --debug — flutter_user

```
Command: flutter build apk --debug --no-pub
Working dir: apps/flutter_user/

✓ Built build/app/outputs/flutter-apk/app-debug.apk
Exit code: 0
```

## flutter build apk --debug — flutter_reporter

```
Command: flutter build apk --debug --no-pub
Working dir: apps/flutter_reporter/

✓ Built build/app/outputs/flutter-apk/app-debug.apk
Exit code: 0
```

---

## flutter build apk --release — flutter_user

```
Command: flutter build apk --release
Working dir: apps/flutter_user/
Signed with: Android debug keystore (androiddebugkey) — RC1 compilation validation only
APK size: 64 MB

Fix applied before build:
  apps/flutter_user/android/app/build.gradle.kts:
    afterEvaluate hook strips integration_test plugin entry from GeneratedPluginRegistrant.java
    before compileReleaseJavaWithJavac

Output:
  ✓ Built build/app/outputs/flutter-apk/app-release.apk (64.0MB)
Exit code: 0 (after fix)
Build time: ~10m
```

## flutter build apk --release — flutter_reporter

```
Command: flutter build apk --release
Working dir: apps/flutter_reporter/

WARNING: android/key.properties missing — release APK will use debug signing. Copy key.properties.example before store upload.
Font asset "CupertinoIcons.ttf" was tree-shaken, reducing it from 257628 to 848 bytes (99.7% reduction).
Font asset "MaterialIcons-Regular.otf" was tree-shaken, reducing it from 1645184 to 6436 bytes (99.6% reduction).
Running Gradle task 'assembleRelease'...
✓ Built build/app/outputs/flutter-apk/app-release.apk (53.1MB)
Exit code: 0
```

---

## npm run lint (ESLint)

```
Command: npm run lint
Working dir: /

> way2news@0.1.0 lint
> eslint services/**/src/**/*.ts

Exit code: 0  (0 violations)
```

## npm run typecheck (TypeScript)

```
Command: npm run typecheck
Working dir: /

> way2news@0.1.0 typecheck
> tsc --noEmit -p tsconfig.base.json

Exit code: 0  (no errors)
```

## npm test (Backend unit/integration tests)

```
Command: npm test
Working dir: /

Test Suites: 1 skipped, 25 passed, 25 of 26 total
Tests:       1 skipped, 252 passed, 253 total
Time:        49.215 s
Exit code: 0

Skipped test: Kafka DLQ consumer (requires live Kafka — intentionally skipped)
```

---

## admin-dashboard TypeScript build

```
Command: npx tsc -b  (in apps/admin-dashboard/)

Before fix: Exit code 2
  src/App.tsx(189,33): error TS6133: 'u' is declared but its value is never read.
  src/App.tsx(1035,27): error TS2769: No overload matches this call.
    (Zod v4 ZodType vs @hookform/resolvers v5 type mismatch)

After fix: Exit code 0  (no errors)
```

## admin-dashboard build and tests

```
Command: npm run build  (in apps/admin-dashboard/)
Exit code: 0
✓ built in 4.74s

Command: vitest run  (in apps/admin-dashboard/)
Exit code: 0
Tests:  13 passed (2 files)
```

## editor-cms build and tests

```
Command: npm run build  (in apps/editor-cms/)
Exit code: 0
✓ 2931 modules transformed — built in 1.41s

Command: vitest run  (in apps/editor-cms/)
Exit code: 0
Tests:  8 passed (2 files)
```

---

## Docker Compose Config Validation

```
Command: docker compose -f docker-compose.prod.yml -f docker-compose.local.yml config --quiet
Exit code: 0  (config syntax valid)
```

## Docker Image Builds (all 7 services)

```
Command: docker compose -f docker-compose.prod.yml -f docker-compose.local.yml build --no-cache
Exit code: 0

 Image way2news-monetization-service Built
 Image way2news-feed-service Built
 Image way2news-analytics-service Built
 Image way2news-notification-service Built
 Image way2news-user-service Built
 Image way2news-auth-service Built
 Image way2news-content-service Built
```

---

## Backend Service Health Endpoints

All 7 services return HTTP 200 from inside the Docker network:

```
auth-service        :3000/v1/health   → 200 {"service":"auth-service","status":"ok","timestamp":"2026-08-01T11:49:10.866Z"}
user-service        :3001/health      → 200 {"service":"user-service","status":"ok","timestamp":"2026-08-01T11:49:28.671Z"}
content-service     :3002/v1/health   → 200 {"service":"content-service","status":"ok","timestamp":"2026-08-01T11:49:47.358Z"}
feed-service        :3003/v1/health   → 200 {"service":"feed-service","status":"ok","timestamp":"2026-08-01T11:50:15.503Z"}
notification-service:3004/v1/health   → 200 {"service":"notification-service","status":"ok","timestamp":"2026-08-01T11:51:52.352Z"}
analytics-service   :3005/v1/health   → 200 {"service":"analytics-service","status":"ok","timestamp":"2026-08-01T11:52:20.795Z"}
monetization-service:3006/v1/health   → 200 {"service":"monetization-service","status":"ok","timestamp":"2026-08-01T11:53:02.764Z"}
```

Note: Docker `(unhealthy)` status was a false positive due to:
- PostGIS slow initialization (pg_isready timeout was 5s with no start_period)
- Hardcoded `-U postgres` in healthcheck (actual user: `way2news`)
- Fixed in this pass (see RC1_KNOWN_ISSUES.md KI-003)

---

## Migration Files Confirmed

26 SQL migration files found across 6 services:
```
analytics-service:     2 migrations
content-service:       8 migrations
feed-service:          2 migrations
monetization-service:  1 migration
notification-service:  3 migrations
user-service:          8 migrations
```

---

## OpenAPI Specification

```
File: docs/audit-handoff/openapi-v1.json
OpenAPI version: 3.0.3
Title: Way2News API Gateway (v1)
API Version: 0.1.0
Paths: 58 endpoints
Validation: JSON parsed successfully, no schema errors
```

---

## RC1 Commit Summary

```
SHA:     fd4616507d491cb7f886096436053926c6cf4ad7
Author:  kedarsai-1 <saikedar2003@gmail.com>
Date:    2026-08-01
Message: success

RC1 validation fixes applied on top of this commit:
  - apps/flutter_user/android/app/build.gradle.kts  (integration_test release build fix)
  - apps/admin-dashboard/src/App.tsx                (TS build errors fixed)
  - docker-compose.prod.yml                         (postgres healthcheck hardened)
  - apps/flutter_user/lib/ (dart format in-place)
  - apps/flutter_reporter/lib/ (dart format in-place)
```
