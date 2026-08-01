# Device Test Matrix

Document: beta/DEVICE_TEST_MATRIX.md  
Commit baseline: b223f50 (RC1)  
Date: 2026-08-01

---

## Target Device Matrix

| Slot | Category | Example model | Android API | Screen | Status |
|------|----------|---------------|-------------|--------|--------|
| A | Low-end | Redmi 10A / Samsung Galaxy A03s | API 29–31 | ~6.5" HD+ | NOT TESTED |
| B | Mid-range | Redmi Note 12 / Samsung Galaxy A34 | API 33 | ~6.4" FHD+ | NOT TESTED |
| C | Flagship / recent | Pixel 8 / Samsung Galaxy S23 | API 34–35 | ~6.2" FHD+ | NOT TESTED |
| D | iPhone (if iOS supported) | iPhone 14 / 15 | iOS 16+ | 6.1" | NOT TESTED — iOS build not validated in RC1 |

---

## Configuration Matrix

| Configuration | Must test |
|---------------|-----------|
| Light mode | Yes |
| Dark mode | Yes |
| Text scale 100% | Yes |
| Text scale 150% | Yes |
| Text scale 200% | Yes |
| English | Yes |
| Hindi | Yes |
| Telugu | Yes |
| Kannada | Yes |
| Malayalam | Yes |
| Marathi | Yes |
| Tamil | Yes |
| Gujarati | Yes |
| Bengali | Yes |
| Wi-Fi | Yes |
| Mobile data (4G) | Yes |
| Slow connection (throttle to 2G/3G) | Yes |
| Offline (airplane mode) | Yes |
| Reconnect (toggle airplane mode on/off mid-use) | Yes |
| Notifications allowed | Yes |
| Notifications denied | Yes |
| Fresh install | Yes |
| Upgrade from previous version | Not applicable (no prior Play Store release) |
| Guest (not logged in) | Yes |
| Signed in | Yes |
| Logout and login again | Yes |
| Token expiry (force-expire session) | Yes |

---

## Journey Coverage Required

18 end-to-end journeys must be PASS before CLOSED-BETA: GO.

| # | Journey | Required devices |
|---|---------|-----------------|
| 1 | Fresh install and complete onboarding | A, B |
| 2 | OTP login, session restoration, refresh, logout, login again | A, B |
| 3 | Personalized, local, state, category, trending, breaking, video feeds | B, C |
| 4 | Vertical page flipping, both directions, automatic pagination | B, C |
| 5 | Article detail, media, sharing, reactions, related stories, reporting | B |
| 6 | Bookmark, offline reading, restart offline, reconnect, unsave | A, B |
| 7 | Search, suggestions, filters, recent searches, pagination | B |
| 8 | Comments, replies, edit, delete, reactions, reports, moderation | B |
| 9 | Push receipt in foreground, background, terminated states | B, C |
| 10 | Notification unread count, mark read, mark all read, deep links | B |
| 11 | Poll voting, duplicate prevention, restart, result restoration | B |
| 12 | "Not interested," undo, refresh, restart, persistent exclusion | B |
| 13 | Language, district, interest changes and resulting feed updates | B |
| 14 | Reporter draft, taxonomy selection, autosave, submission, restart | B |
| 15 | Editor review, correction request, approval, scheduling, publishing | Web browser |
| 16 | Published story visibility and notification delivery to reader | B, C |
| 17 | 401, 403, 404, 429, 500, timeout, unavailable media, empty-feed states | B |
| 18 | Crashlytics test event visible in Firebase Console | B |

---

## Pre-Test Prerequisites

Before any real-device test session:

1. Backend deployed and reachable at beta endpoint
2. SMTP configured and OTP delivery verified
3. Firebase configured and `google-services.json` present in build
4. Reader app built with `FIREBASE_ENABLED=true`, signed (production or known debug key)
5. Reporter app built and installed on same device or separate device
6. At least one test editor account seeded in the beta database
7. At least one test reporter account seeded
8. At least one article pre-published for feed display
9. Beta database isolated from any developer or production data

---

## Failure Recording Template

For each failure encountered during device testing:

```
Journey:      [journey number and name]
Device:       [model, Android version]
Build number: [versionCode.versionName, e.g. 1.1.0.0]
Steps:
  1. [step 1]
  2. [step 2]
Expected:     [what should happen]
Actual:       [what happened]
Logs:         [logcat excerpt or link]
Screenshot:   [filename or reference]
Severity:     [BLOCKER / HIGH / MEDIUM / LOW]
Owner:        [engineer name or TBD]
```

All BLOCKER and HIGH failures must be fixed, regression-tested, and rebuilt before CLOSED-BETA: GO.
