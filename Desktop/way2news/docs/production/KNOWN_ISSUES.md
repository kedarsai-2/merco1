# NexVaani — Known Issues

Supersedes `docs/beta/KNOWN_ISSUES.md` (RC1/beta-prep observations). All prior issues carried forward unless explicitly resolved.

---

## BLOCKER

| ID | App/Service | Description | Status |
|---|---|---|---|
| KB-001 | Both Flutter apps | No production keystore exists. Release AABs cannot be built. | BLOCKED_BY_OPERATOR |
| KB-002 | Both Flutter apps | Firebase not registered for com.nexvaani.*. Push notifications and Crashlytics non-functional. | BLOCKED_BY_OPERATOR |
| KB-003 | user-service | SMTP not configured. OTP delivery in production unverified. | BLOCKED_BY_OPERATOR |
| KB-004 | Backend | Beta environment not deployed. | BLOCKED_BY_OPERATOR |
| KB-005 | Both Flutter apps | Zero physical-device journeys completed. | BLOCKED_BY_OPERATOR |
| KB-006 | Both Flutter apps | Legal URLs (Privacy, ToS, Support) not hosted. | BLOCKED_BY_OPERATOR |

## HIGH

| ID | App/Service | Description | Status |
|---|---|---|---|
| KH-001 | flutter_reporter | 12 analyzer warnings/infos in editor widgets (pre-existing before this pass). No errors. | OPEN — low-risk warnings |
| KH-002 | user-service | `OTP_HMAC_SECRET` not set in production. Must be provisioned before beta. | BLOCKED_BY_OPERATOR |
| KH-007 | nexvaani.in | Domain ownership not confirmed. All external URLs must remain env-configured placeholders. | BLOCKED_BY_OPERATOR |

## RESOLVED IN THIS PASS

| ID | Description | Resolution |
|---|---|---|
| KB-002 (partial) | Old `com.way2news.*` identifiers in all production-path files. | Replaced with `com.nexvaani.reader` / `com.nexvaani.reporter` throughout. |
| OTP-001 | No per-recipient OTP resend cooldown or max-sends limit. | Added `OtpRateLimiterService` with Redis-backed atomic controls. |
| OTP-002 | Raw email stored in rate-limit Redis keys. | HMAC-SHA256 hash used for all Redis keys. |
| OTP-003 | Email not normalized before OTP creation/verification. | `toLowerCase().trim()` applied at the start of `sendOtp` and `verifyOtp`. |
| REPORTER-001 | flutter_reporter analyze: `AppSpacing`/`AppRadius`/`AppTextStyles`/`AppColors.onSurfaceOf` undefined; duplicate `maxLines` argument. | Added `design_system.dart` with tokens; fixed duplicate arg; added missing AppColors tokens. |

## NOTES

- `docs/release/` and `docs/beta/` files contain historical RC1 results and must not be rewritten.
- All journey results in `docs/beta/REAL_DEVICE_RESULTS.md` remain NOT_TESTED.
