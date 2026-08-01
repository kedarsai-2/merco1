# Beta Release Decision

Document: beta/BETA_RELEASE_DECISION.md  
Commit tested: b223f50 (RC1)  
Date: 2026-08-01  
Decision author: automated beta-prep pass

---

## Summary

| Decision | Status |
|----------|--------|
| **CLOSED-BETA: GO** | **NO-GO** |
| **PRODUCTION: GO** | **NO-GO** |

---

## Inputs

| Input | Value |
|-------|-------|
| Commit tested | b223f50 |
| Automated checks | ALL PASS (364 flutter_user tests, 38 flutter_reporter tests, 252 backend tests, 0 lint/type errors) |
| Real-device journeys tested | 0 of 18 |
| Production-signed artifacts | NONE |
| Firebase configured | NO |
| SMTP configured | NO |
| Beta environment deployed | NO |

---

## Decision Reasoning

### CLOSED-BETA: NO-GO

The following hard blockers prevent closed-beta distribution:

**1. Debug signing (BLOCKER)**
No production-signed APK or AAB exists for either app. `flutter_user` `key.properties` previously contained Android debug keystore credentials. These credentials have been replaced with placeholder values and the `flutter_reporter` build now fails clearly without a `key.properties`. A production upload keystore must be generated and `key.properties` files must be provisioned before any release build can complete.

Per the decision rules: *CLOSED-BETA cannot be GO with debug signing.*

**2. Zero validated installations (BLOCKER)**
No real-device installation has been tested. No journey result has been inferred from code inspection or automated tests. All 18 journeys are NOT_TESTED.

Per the decision rules: *CLOSED-BETA cannot be GO with an unvalidated installation.*

**3. Unresolved BLOCKER issues (BLOCKER)**
- KB-001: No production signing (above)
- KB-002: Brand/package ID decision pending
- KB-003: Firebase not configured — push notifications non-functional

**4. Firebase not configured**
FCM push delivery and Crashlytics are completely disabled. Journey 9 (push receipt), Journey 10 (notification deep links), and Journey 18 (Crashlytics) cannot pass.

**5. SMTP not configured**
OTP email delivery is disabled. Journey 2 (OTP login) cannot be fully validated.

---

### PRODUCTION: NO-GO

Production cannot be GO while:

- All 18 journeys remain NOT_TESTED
- Required infrastructure (Firebase, SMTP, signing, beta backend) is not provisioned
- Brand identity decision is pending (affects package IDs, app labels, domain names)
- Per-email OTP resend rate limiting is not implemented (KH-002)

---

## Required Actions Before Re-Evaluation

### Must complete for CLOSED-BETA: GO

In priority order:

1. **[OPERATOR]** Generate production upload keystores for both apps
2. **[OPERATOR]** Provision `key.properties` for both apps and rebuild signed APKs
3. **[OPERATOR]** Create Firebase project and register both apps
4. **[OPERATOR]** Configure SMTP provider and verify OTP email delivery
5. **[OPERATOR]** Deploy beta backend with isolated database and seeded test data
6. **[OPERATOR]** Host privacy policy and terms of service at stable URLs
7. **[QA]** Execute all 18 journeys on physical devices (minimum 2 device slots)
8. **[ENGINEER]** Fix any BLOCKER or HIGH defects found during device testing
9. **[QA]** Re-execute affected journeys after fixes
10. **[DECISION]** Update this document with actual journey results and re-evaluate

### Must complete for PRODUCTION: GO

In addition to all closed-beta requirements:

1. **[DECISION]** Brand identity finalized (app name, package IDs, domains, support email)
2. **[ENGINEER]** Brand identity implemented across all affected files
3. **[ENGINEER]** Per-email OTP resend cooldown implemented (KH-002)
4. **[OPERATOR]** Production infrastructure provisioned (managed DB, Redis, load balancer, monitoring)
5. **[QA]** Full 18-journey matrix completed on all 3 device slots (low/mid/flagship)
6. **[QA]** Accessibility audit completed (TalkBack, font scale 200%, WCAG AA contrast)
7. **[OPERATOR]** Monitoring and alerting configured (Prometheus, Grafana, PagerDuty)
8. **[OPERATOR]** Disaster recovery and backup verified

---

## Remaining External Actions

All items from `RC1_EXTERNAL_ACTIONS.md` remain outstanding. Key items:

| Action | Priority |
|--------|----------|
| Firebase project setup and app registration | HIGH |
| Android release keystore generation | HIGH |
| SMTP / email provider configuration | HIGH |
| Production PostgreSQL provisioning | HIGH |
| Production secret rotation (JWT_SECRET, etc.) | HIGH |
| Domain and TLS provisioning | HIGH |
| Play Console developer account and app listing | HIGH |
| Privacy policy and ToS hosting | HIGH |
| Monitoring and alerting configuration | MEDIUM |
| Kafka provisioning (analytics) | MEDIUM |

---

## Automated Test Evidence

The following automated checks PASS on commit b223f50:

| Check | Result |
|-------|--------|
| `flutter analyze` — flutter_user | 0 issues |
| `flutter analyze` — flutter_reporter | 0 issues |
| `flutter test` — flutter_user | 364 passed |
| `flutter test` — flutter_reporter | 38 passed |
| `npm run lint` (ESLint — backend) | 0 violations |
| `npm run typecheck` (TypeScript) | 0 errors |
| `npm test` (backend) | 252 passed, 1 skipped (Kafka — intentional) |
| `npx tsc -b` (admin-dashboard) | 0 errors |
| `npm run build` (admin-dashboard) | success |
| `npm run build` (editor-cms) | success |
| Docker image builds (all 7 services) | success |
| Docker Compose config validation | valid |
| Backend health endpoints (all 7) | HTTP 200 |
| `dart format` | no changes needed |

**Automated tests verify code correctness, not feature correctness. Passing automated tests does not substitute for real-device journey validation.**

---

## Sign-off

| Role | Name | Date | Signature |
|------|------|------|-----------|
| Engineering lead | | | |
| QA lead | | | |
| Product owner | | | |

*All three sign-offs required before moving to CLOSED-BETA: GO.*
