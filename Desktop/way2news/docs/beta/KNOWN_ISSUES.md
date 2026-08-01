# Beta Known Issues

Generated: 2026-08-01  
Commit: b223f50 (RC1)

---

## Severity Definitions

| Level | Meaning |
|-------|---------|
| BLOCKER | Prevents closed-beta. Must be resolved before any external distribution. |
| HIGH | Must be resolved before production. May be carried through internal beta with documented workaround. |
| MEDIUM | Should be resolved before production. Does not block beta or production. |
| LOW | Cosmetic or deferred. Acceptable in production with documentation. |
| EXTERNAL | Requires operator action outside the repository. |

---

## BLOCKER Issues

| ID | Component | Description | Status |
|----|-----------|-------------|--------|
| KB-001 | Android signing — both apps | Neither `flutter_user` nor `flutter_reporter` has production release signing configured. `flutter_user` `key.properties` has been updated to placeholder values. `flutter_reporter` build now fails clearly on missing `key.properties`. No production-signed AAB or APK exists. | OPEN — requires operator to generate production keystore and provision `key.properties`. See `SIGNING_AND_BUILD_CHECKLIST.md`. |
| KB-002 | Brand identity — package IDs | Both apps use `com.way2news.flutter_user` and `com.way2news.flutter_reporter` as Android package IDs. These IDs are wired into AndroidManifest, Kotlin class paths, and Firebase registration. Cannot be changed without a brand decision and a full namespace migration. | BLOCKED PENDING BRAND DECISION. See Phase 1 brand audit below. |
| KB-003 | Firebase — no `google-services.json` | No `google-services.json` is present for either app. FCM push notifications and Crashlytics are entirely disabled. `FIREBASE_ENABLED` dart-define is `false` by default, so app launches cleanly but receives no push events. | OPEN — requires Firebase project and app registration. See `FIREBASE_CONFIGURATION_CHECKLIST.md`. |

---

## HIGH Issues

| ID | Component | Description | Status |
|----|-----------|-------------|--------|
| KH-001 | SMTP / OTP delivery | No SMTP provider is configured. All OTP email delivery will fail in any environment where `OTP_EMAIL_PROVIDER` is unset and `NODE_ENV=production`. `OTP_TEST_MODE=true` + test suffix bypasses email for staging. | OPEN — requires SMTP provider configuration before external auth can be tested. |
| KH-002 | OTP send rate limiting — per email | The `/auth/otp/send` endpoint is protected by the global IP-based rate limiter (100 req / 60 s default) but has no per-email resend cooldown. An attacker from different IPs could flood a target email address with OTP sends. | OPEN — add a per-email minimum interval check (e.g. 60 s) in `OtpService.sendOtp()` before creating a new OTP record. |
| KH-003 | Brand identity — app labels and l10n strings | `android:label="Way2News"` in `flutter_user` AndroidManifest. Pervasive "Way2News" in all 9 language l10n files (app name, about text, copyright, support email `support@way2news.com`, footer in OTP email template). Cannot be changed without brand decision. | BLOCKED PENDING BRAND DECISION. Document locations listed under Phase 1 below. |
| KH-004 | JWT defaults — hardcoded Way2News values | JWT issuer/audience default to `way2news-auth`/`way2news-api` when env vars are absent. Kafka topic prefix defaults to `way2news`. These are safe via env override but could leak brand in misconfigured deployments. | MEDIUM risk. Override with production values in beta env. Env var names: `JWT_ISSUER`, `JWT_AUDIENCE`, `KAFKA_TOPIC_PREFIX`. |

---

## MEDIUM Issues

| ID | Component | Description | Status |
|----|-----------|-------------|--------|
| KM-001 | Kafka — disabled | Analytics event streaming is `KAFKA_ENABLED=false`. All Kafka publish calls are no-ops. | Acceptable for closed-beta. Enable before production at scale. |
| KM-002 | Reduced-motion accessibility | No explicit `MediaQuery.reduceMotion` checks in page-flip animation path. `PageView` respects system-level reduce-motion on Android natively but this has not been audited on physical devices. | Acceptable for beta. Audit before production. |
| KM-003 | flutter_reporter — no Firebase integration | `flutter_reporter` has no Firebase dependencies, no FCM token registration, and no Crashlytics. Reporter app crashes are not captured remotely. | Acceptable for beta. Add Firebase to reporter app before production. |
| KM-004 | 67 outdated pub packages | `flutter pub outdated` shows 67 packages with newer incompatible versions. | Deferred. Address in a dedicated dependency update PR after beta validation. |

---

## LOW Issues

| ID | Component | Description | Status |
|----|-----------|-------------|--------|
| KL-001 | `flutter_reporter` manifest label | `android:label="flutter_reporter"` in reporter AndroidManifest. This is the technical package name, not a user-facing brand. Will appear in device app list as "flutter_reporter". | BLOCKED PENDING BRAND DECISION for the correct label. |
| KL-002 | `flutter_reporter` pubspec description | `description: "Way2News Flutter Reporter App"` in pubspec.yaml. Internal only (not shown to end users). | Low priority. Update when brand is decided. |
| KL-003 | `flutter_user` pubspec description | `description: "Way2News Flutter User App"` in pubspec.yaml. Internal only. | Low priority. Update when brand is decided. |
| KL-004 | Binary archive in git | `docs/audit-handoff/flutter_user-source-sanitized.zip` is tracked in git (documentation artifact). | Consider moving to external storage if repo size becomes a concern. |
| KL-005 | Postgres WAL corruption (pre-existing local volume) | Pre-existing `way2news_recovered` local postgres has WAL corruption from improper shutdown. Not reproducible on fresh volumes or managed RDS. | Not a code issue. Fresh deployments are unaffected. |

---

## Phase 1 Brand Audit — Exact Locations Blocked Pending Brand Decision

All items below require a final brand name/domain approval before they can be changed. No changes have been made to these locations.

### Android Package IDs
- `apps/flutter_user/android/app/build.gradle.kts:29,43` — `com.way2news.flutter_user`
- `apps/flutter_user/android/app/src/main/kotlin/com/way2news/flutter_user/MainActivity.kt`
- `apps/flutter_reporter/android/app/build.gradle.kts:18,32` — `com.way2news.flutter_reporter`
- `apps/flutter_reporter/android/app/src/main/kotlin/com/way2news/flutter_reporter/MainActivity.kt`

### Android Application Labels
- `apps/flutter_user/android/app/src/main/AndroidManifest.xml:5` — `android:label="Way2News"`
- `apps/flutter_reporter/android/app/src/main/AndroidManifest.xml:3` — `android:label="flutter_reporter"`

### Flutter L10n Strings (all 9 languages)
- `apps/flutter_user/lib/l10n/app_en.arb` and generated files in `lib/l10n/` — `settingsTileAbout`, `loginEmailHelperText`, `externalLinkWarning`, `aboutBody`, `footerCopyright`, `settingsContactEmailValue`, `settingsLearnMore`, `settingsThemeSubtitle`, `settingsContactSupportEmail`
- All `app_localizations_*.dart` generated files contain "Way2News" strings (generated from ARB sources — fix in ARB, then regenerate)

### Backend Defaults (override via env — not hardcoded brand)
- `services/user-service/src/modules/otp/otp.service.ts:213` — JWT issuer/audience defaults `way2news-auth`/`way2news-api` (configurable via `JWT_ISSUER`/`JWT_AUDIENCE`)
- `services/user-service/src/modules/email/email.service.ts:91` — `OTP_EMAIL_FROM` defaults to `noreply@way2news.example` (configurable)
- `services/user-service/src/modules/email/email.service.ts:125-129` — OTP email HTML body contains "Way2News" app name and footer
- `services/user-service/src/common/guards/rate-limit.guard.ts:36` — Redis prefix defaults to `way2news:ratelimit` (configurable)
- `services/user-service/src/modules/otp/otp.service.ts:71` — `OTP_TEST_EMAIL_SUFFIX` defaults to `@integration.way2news.test`
- `services/user-service/src/modules/otp/otp.service.ts:27` — `REPORTER_EMAIL_SUFFIX` defaults to `@reporter.way2news`

### Deployment and Infrastructure
- `deployments/env/.env.prod` and `.env.staging` — domain values use `way2news.example` placeholders (these are placeholders, not live domains — operator must replace with actual domain)
- `.env.example` — same placeholder pattern

### Documentation (historical — do not alter)
- All files in `docs/` that reference Way2News historically are accurate records and must not be rewritten.

---

## Issues Fixed in This Beta Pass (compared to RC1 base)

| ID | Severity | Description | Fix |
|----|----------|-------------|-----|
| BF-001 | BLOCKER | `flutter_reporter` release build silently fell back to debug signing | Removed debug-signing fallback; build now throws `GradleException` when `key.properties` is missing for release builds (`apps/flutter_reporter/android/app/build.gradle.kts`) |
| BF-002 | BLOCKER | `flutter_user` `key.properties` pointed at Android debug keystore | Replaced with placeholder values; release build will fail at keystore lookup until production credentials are provisioned |
| BF-003 | HIGH | `flutter_reporter` android gitignore did not exclude `google-services.json`, `key.properties`, keystores | Added to `apps/flutter_reporter/.gitignore` |
| BF-004 | MEDIUM | No `key.properties.example` files to guide operator setup | Created for both apps: `apps/flutter_user/android/key.properties.example`, `apps/flutter_reporter/android/key.properties.example` |
