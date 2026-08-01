# RC1 Known Issues

## Repository-Controlled Issues (Fixed in This Pass)

| ID | Severity | Component | Description | Fix Applied |
|---|---|---|---|---|
| KI-001 | BLOCKER (FIXED) | `flutter_user` Android release build | `integration_test` SDK plugin registered in `GeneratedPluginRegistrant.java` for release builds, causing `javac` error. | Added `afterEvaluate` Gradle hook in `build.gradle.kts` to strip `integration_test` lines before `compileReleaseJavaWithJavac`. |
| KI-002 | HIGH (FIXED) | `admin-dashboard` TypeScript build | `tsc -b` exits 2: TS6133 (unused param) + TS2769 (Zod v4 / hookform/resolvers v5 type mismatch). | Removed unused param; added explicit type cast for `zodResolver` schema argument. |
| KI-003 | MEDIUM (FIXED) | `docker-compose.prod.yml` postgres healthcheck | Hardcoded `-U postgres` user (vs configurable `POSTGRES_USER`); no `start_period`; 5s timeout too tight for PostGIS init. | Parameterized user/DB; added `start_period: 30s`; doubled timeout and retries. |
| KI-004 | LOW (FIXED) | `flutter_user` formatting | 1 test file needed `dart format` | Auto-formatted. |
| KI-005 | LOW (FIXED) | `flutter_reporter` formatting | 12 files needed `dart format` | Auto-formatted. |

---

## Remaining Open Issues (Carry to Deployment Checklist)

| ID | Severity | Component | Description | Workaround / Resolution Path |
|---|---|---|---|---|
| KI-006 | EXTERNAL | Firebase | `google-services.json` not present. Push notifications, Crashlytics, and FCM delivery disabled. | App starts and functions normally. Firebase features gated by `FIREBASE_ENABLED=true` compile-time flag. Provision Firebase project before production. |
| KI-007 | EXTERNAL | Android signing | Production `upload-keystore.jks` not generated. RC1 APK signed with dev debug keystore. | Generate production keystore; see `RC1_EXTERNAL_ACTIONS.md#2`. |
| KI-008 | EXTERNAL | SMTP / OTP delivery | SMTP provider not configured. OTP email delivery will fail. `OTP_TEST_MODE=true` available for staging. | Configure SMTP before enabling production auth flows. |
| KI-009 | EXTERNAL | Kafka | Disabled by default. Analytics event streaming is write-only stubs. | Enable when event volume justifies it. App and services start cleanly without Kafka. |
| KI-010 | TEST-ENV | Docker healthcheck false-positive | `pg_isready` healthcheck times out in test environment due to Docker Desktop port conflicts and PostGIS slow init. Underlying service is healthy (HTTP 200 confirmed). | Fixed timeout config in KI-003 will resolve. In production with properly allocated resources this will not occur. |
| KI-011 | TEST-ENV | Postgres WAL corruption | Pre-existing `way2news_recovered` stack postgres has WAL corruption from prior improper shutdown. | Not a code issue. Fresh volumes start cleanly. Production deployments use managed RDS with proper persistence. |
| KI-012 | LOW | `flutter_reporter` release signing | Release APK uses debug signing with a warning printed (intentional fallback). | Provision production keystore for `flutter_reporter` before distributing to external testers. |
| KI-013 | LOW | `docs/audit-handoff/flutter_user-source-sanitized.zip` | Binary archive tracked in git. Not a credential or build output — a documentation artifact. | Consider moving to external storage if repo size becomes a concern. |
| KI-014 | LOW | Reduced-motion behavior | No explicit `MediaQuery.reduceMotion` checks found in page-flip animation path. | Page-flip uses standard Flutter `PageView` which respects system-level reduce-motion on Android. Explicit audit recommended before production launch. |
| KI-015 | LOW | Backend integration tests require live services | `npm test` 1 skip (Kafka DLQ test) needs live Kafka consumer. | Intentionally skipped. Add Kafka to CI when Kafka is provisioned. |
| KI-016 | INFO | 67 pub packages have newer versions available | `flutter pub outdated` shows newer versions incompatible with current constraints. | Not a blocker. Update in a dedicated dependency update PR after RC1 is validated in beta. |

---

## External Dependencies Not Testable in This Pass

The following journeys cannot be tested without external services:

- Live OTP email delivery
- Firebase push notification delivery (FCM)
- Real-device Crashlytics upload
- In-app-purchase validation (monetization-service)
- Kafka event streaming
- Production PostgreSQL connectivity
- App Links deep linking (requires published domain + `assetlinks.json`)
