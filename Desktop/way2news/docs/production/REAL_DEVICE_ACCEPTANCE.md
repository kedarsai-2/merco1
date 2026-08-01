# NexVaani — Real Device Acceptance

**Status:** NOT_TESTED  
All 18 journeys defined in `docs/beta/DEVICE_TEST_MATRIX.md` require physical device execution by the operator.

No journey result has been inferred from automated tests, emulator runs, or code review.

---

## Prerequisites (all BLOCKED_BY_OPERATOR)

1. Signed beta APK for `com.nexvaani.reader` installed on physical Android device.
2. Signed beta APK for `com.nexvaani.reporter` installed on physical Android device.
3. Backend beta environment deployed and reachable (see OA-5 in `OPERATOR_ACTIONS.md`).
4. Firebase configured for both package IDs (OA-2).
5. SMTP configured and OTP delivery verified (OA-3).
6. OTP_HMAC_SECRET set in production environment (OA-4).

---

## Test Devices

Record the device(s) used for acceptance testing:

| Slot | Make / Model | Android Version | RAM | Result |
|---|---|---|---|---|
| D-01 | — | — | — | — |
| D-02 | — | — | — | — |
| D-03 | — | — | — | — |

---

## Journey Results

Fill in after execution. Results: **PASS** / **FAIL** / **BLOCKED** / **N/A**

| ID | Journey | D-01 | D-02 | D-03 | Notes |
|---|---|---|---|---|---|
| J-01 | Fresh install, language selection | — | — | — | |
| J-02 | OTP registration (email) | — | — | — | |
| J-03 | OTP login (email) | — | — | — | |
| J-04 | Feed loads in selected language | — | — | — | |
| J-05 | Article opens, page-flip gesture | — | — | — | |
| J-06 | Offline: cached feed visible without network | — | — | — | |
| J-07 | Push notification received and tapped | — | — | — | |
| J-08 | Poll vote recorded and result displayed | — | — | — | |
| J-09 | Personalization: follow/unfollow category | — | — | — | |
| J-10 | Settings: change language | — | — | — | |
| J-11 | Settings: change theme (light/dark) | — | — | — | |
| J-12 | Privacy Policy and Terms links open correctly | — | — | — | |
| J-13 | Account deletion flow completes | — | — | — | |
| J-14 | Reporter: login with reporter credentials | — | — | — | |
| J-15 | Reporter: submit story with photo | — | — | — | |
| J-16 | Reporter: story appears in editor CMS | — | — | — | |
| J-17 | Editor CMS: publish story; appears in reader feed | — | — | — | |
| J-18 | OTP resend blocked after cooldown (rate limit UI) | — | — | — | |

---

## Defects Found

| ID | Journey | Severity | Description | Status |
|---|---|---|---|---|
| — | — | — | — | — |

---

## Sign-Off

| Field | Value |
|---|---|
| Tested by | — |
| Test date | — |
| Build (versionName / versionCode) | — |
| APK SHA-256 | — |
| Decision | NOT_TESTED |

Update this table and change Decision to **PASS** (all 18 PASS) or **NO-GO** (any BLOCKER/HIGH defect open) before seeking PRODUCTION GO.
