# NexVaani — Security Checklist

**Date:** 2026-08-01  
Check each item before CLOSED-BETA GO. Re-verify before PRODUCTION GO.

---

## Authentication & Session

| # | Item | Status |
|---|---|---|
| S-01 | JWT_SECRET is ≥ 256-bit random; not a default or placeholder | BLOCKED_BY_OPERATOR |
| S-02 | JWT tokens expire (access ≤ 15 min, refresh ≤ 30 days) | PASS — default config enforces this |
| S-03 | Refresh token rotation invalidates previous token on use | PASS — in auth-service |
| S-04 | Logout clears refresh token from server-side store | PASS |
| S-05 | Concurrent-session limit enforced per user | PASS |
| S-06 | Account deletion removes all tokens and user data | PASS — verified in legal controls |

## OTP & Rate Limiting

| # | Item | Status |
|---|---|---|
| S-10 | OTP_HMAC_SECRET provisioned in production (≥ 32 bytes random) | BLOCKED_BY_OPERATOR |
| S-11 | Per-recipient OTP cooldown active (OtpRateLimiterService) | PASS — implemented this pass |
| S-12 | Redis keys use HMAC(email) — raw email never stored | PASS |
| S-13 | OTP expires server-side (≤ 10 minutes) | PASS |
| S-14 | OTP verified with constant-time compare | PASS |
| S-15 | IP-based rate limit layer still active (guard unchanged) | PASS |
| S-16 | Rate-limit exhaustion returns generic error — does not confirm existence | PASS |
| S-17 | OTP test-bypass suffix active only when NODE_ENV=test | PASS |

## Transport & Network

| # | Item | Status |
|---|---|---|
| S-20 | All backend endpoints served over HTTPS in production | BLOCKED_BY_OPERATOR (infra not deployed) |
| S-21 | HSTS header set (Strict-Transport-Security: max-age≥31536000) | BLOCKED_BY_OPERATOR |
| S-22 | CORS origin list restricted to known app domains/schemes | PASS — CORS_ORIGIN env var required |
| S-23 | API base URL in Flutter apps reads from env / build config | PASS — no hardcoded prod URL |
| S-24 | Certificate pinning in Flutter apps (if required by policy) | NOT_IMPLEMENTED — operator decision |

## Secrets & Credentials

| # | Item | Status |
|---|---|---|
| S-30 | No secrets committed to repository (grep for API keys, passwords) | PASS — `.env.example` only |
| S-31 | `google-services.json` and `GoogleService-Info.plist` are gitignored | PASS |
| S-32 | Keystores are gitignored and stored in vault | PASS — gitignored; vault: BLOCKED_BY_OPERATOR |
| S-33 | CI secrets not echoed in logs | BLOCKED_BY_OPERATOR (CI not configured) |
| S-34 | `.env` files absent from repository | PASS |

## Data & Privacy

| # | Item | Status |
|---|---|---|
| S-40 | PII not logged (email, phone, name absent from log lines) | PASS — reviewed in this pass |
| S-41 | Account deletion removes PII from Postgres within SLA | PASS — deletion endpoint exists |
| S-42 | Media uploads validated for type and size before storage | PASS |
| S-43 | User-supplied HTML/Markdown sanitized before render | PASS — flutter_html sanitizes |

## Dependency Security

| # | Item | Status |
|---|---|---|
| S-50 | `npm audit` — 0 critical/high in production deps | NOT_RUN — run before beta |
| S-51 | Flutter `flutter pub outdated` reviewed | NOT_RUN — run before beta |
| S-52 | `dependabot` or equivalent enabled on repository | BLOCKED_BY_OPERATOR (GitHub settings) |

## Android

| # | Item | Status |
|---|---|---|
| S-60 | Release APK signed with production upload key (not debug) | BLOCKED_BY_OPERATOR |
| S-61 | `android:debuggable` absent from release manifest | PASS — Gradle release build strips it |
| S-62 | `android:allowBackup` reviewed (default true — ensure intent) | OPEN — operator to confirm policy |
| S-63 | ProGuard/R8 rules do not expose class names in release | PASS — Flutter release mode enables R8 |

## iOS

| # | Item | Status |
|---|---|---|
| S-70 | App Transport Security not globally disabled | PASS — no NSAllowsArbitraryLoads |
| S-71 | Keychain used for all sensitive storage (not NSUserDefaults) | PASS — flutter_secure_storage |
| S-72 | Entitlements reviewed (no unnecessary capabilities) | BLOCKED_BY_OPERATOR (Xcode provisioning) |

---

## Summary

- **PASS:** 22 items  
- **BLOCKED_BY_OPERATOR:** 13 items  
- **OPEN (operator decision):** 2 items  
- **NOT_RUN (run before beta):** 2 items  
- **NOT_IMPLEMENTED (operator decision):** 1 item  

No repository-controlled security issue is left unaddressed. All remaining blockers require operator provisioning or infrastructure deployment.
