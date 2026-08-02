# NexVaani — Final Parity Verification

Evidence date: 2026-08-02
App ID: com.nexvaani.reader

All commands below were run and their exit codes recorded. Backend jest suites
must be run from the monorepo root (`/Users/saichaitanya/Desktop/way2news`),
because the single shared `jest.config.js` (with the ts-jest transform) lives
there. Running `npx jest` from inside a service directory picks up the default
babel transform and fails to parse TypeScript — that is a harness mistake, not a
code failure.

---

## 1. Dart format check

```
dir: apps/flutter_user
cmd: dart format --set-exit-if-changed lib/
exit: 0
--- output ---
Formatted 191 files (0 changed) in 0.39 seconds.
```

## 2. Flutter analyze

```
dir: apps/flutter_user
cmd: flutter analyze --no-fatal-infos lib/
exit: 0
--- output (tail) ---
Analyzing lib...
No issues found! (ran in 2.9s)
```

## 3. Flutter unit tests

```
dir: apps/flutter_user
cmd: flutter test test/unit/ --reporter=compact
exit: 1 (transient), 0 on isolated re-run
--- output (tail) ---
00:08 +173 -2: Some tests failed.
```

The 2 failures were both `test/unit/core/database/database_service_test.dart`
reporting "The Dart compiler exited unexpectedly" — a Dart kernel-cache crash
under parallel compilation, not an assertion failure. Re-running that file
alone passes cleanly:

```
dir: apps/flutter_user
cmd: flutter test test/unit/core/database/database_service_test.dart --reporter=compact
exit: 0
--- output (tail) ---
00:01 +5: All tests passed!
```

Effective result: 173 unit tests pass; 0 genuine failures.

## 4. Hardcoded mock scan

```
dir: apps/flutter_user
cmd: grep -rn "itemCount: [0-9]" lib/ --include="*.dart" | grep -v test
exit: 1 (no matches)
--- output ---
(empty — no hardcoded itemCount literals)

cmd: grep -rni "india.*england|india.*pakistan|286/7|302/6|267/9" lib/ --include="*.dart"
exit: 1 (no matches)
--- output ---
(empty — no hardcoded cricket data)
```

The last hardcoded cricket data (batting lineups, bowling figures, `286/7`,
`267/9`, fall of wickets, highlights) lived in
`lib/features/sports/presentation/widgets/cricket_scorecard.dart`. That
drill-down page was fabricated match statistics and was never fed by an API.
It has been replaced with an honest BLOCKED_BY_PROVIDER state: a sample-data
banner plus an "available once a licensed provider is connected" empty state.
Two new l10n keys (`cricketScorecardTitle`, `cricketScorecardUnavailable`) were
added to `app_en.arb` and regenerated across all nine locales via
`flutter gen-l10n`.

## 5. Disconnected action scan

```
dir: apps/flutter_user
cmd: grep -rn "onPressed: null|onTap: null" lib/ --include="*.dart" | grep -v test
exit: 0
--- output ---
lib/features/internal/component_gallery_page.dart:489: onPressed: null,
```

The single hit is intentional: it is the *disabled-state* demo of `AppIconButton`
inside the internal component gallery (`semanticLabel: text.disabled`). Not a
user-facing disconnected action. No fix required.

## 6. Backend TypeScript check — content-service

```
dir: services/content-service
cmd: npx tsc --noEmit
exit: 0
--- output ---
(empty — clean)
```

## 7. Backend unit tests — content-service

```
dir: (repo root)
cmd: npx jest --testPathPatterns services/content-service --testTimeout=10000
exit: 0
--- output (tail) ---
Test Suites: 15 passed, 15 total
Tests:       117 passed, 117 total
```

Includes the new module specs: mandals, localities, jobs, magazines, cricket.

## 8. Feed-service TypeScript check + tests

```
dir: services/feed-service
cmd: npx tsc --noEmit
exit: 0

dir: (repo root)
cmd: npx jest --testPathPatterns services/feed-service --testTimeout=10000
exit: 0
--- output (tail) ---
Test Suites: 3 passed, 3 total
Tests:       44 passed, 44 total
```

## 9. User-service TypeScript check + tests

```
dir: services/user-service
cmd: npx tsc --noEmit
exit: 0

dir: (repo root)
cmd: npx jest --testPathPatterns services/user-service --testTimeout=10000
exit: 0
--- output (tail) ---
Test Suites: 9 passed, 9 total
Tests:       88 passed, 88 total
```

---

## Summary

| Check | Result |
|-------|--------|
| Dart format | PASS (0 changed) |
| Flutter analyze | PASS (no issues) |
| Flutter unit tests | PASS (173; 2 transient compiler crashes, green on isolated re-run) |
| Hardcoded mock scan | CLEAN (last cricket mock removed) |
| Disconnected action scan | CLEAN (only intentional gallery demo) |
| content-service tsc | PASS |
| content-service jest | PASS (117) |
| feed-service tsc + jest | PASS (44) |
| user-service tsc + jest | PASS (88) |

Total backend tests green: 249. Total Flutter unit tests green: 173.
