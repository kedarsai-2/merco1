# Implementation Report — Feature-Completion Pass

> Last updated: 2026-08-02 (Phase 1 differentiation pass)

---

## Summary

Three implementation passes have been completed. Pass 1 (2026-07-31) fixed four HIGH/MEDIUM gaps in the reader Flutter app. Pass 2 (2026-08-01) completed the three remaining PARTIAL features and fixed two repository toolchain failures (ESLint, TypeScript). Pass 3 (2026-08-02) shipped NexVaani Differentiation Phase 1 end-to-end (Trust Card, Why This Story, Local Impact) plus hyperlocal and parity vertical foundations. Commit: `035be16`.

---

## Pass 1 Fixes (2026-07-31)

### Gap 1 (FIXED) — Article Reactions Never Persisted

**Severity:** HIGH

Added `likeArticle`/`unlikeArticle` to `ContentRepository` interface and all three implementations. `FeedNotifier.toggleReaction` now uses async optimistic update with rollback on failure. Regression tests: `feed_notifier_test.dart` (4 tests).

### Gap 2 (FIXED) — Multiple Missing Repository Methods

**Severity:** HIGH

Added 12 missing methods to `ContentRepository` interface (`getReplies`, `postReply`, `editComment`, `deleteComment`, `reportComment`, `reportArticle`, `getRelatedArticles`, `getMutedSources`, `muteSource`, `unmuteSource`, `markAllNotificationsRead`, `getUnreadNotificationsCount`).

### Gap 3 (FIXED) — Notification Optimistic Read State

**Severity:** MEDIUM

`NotificationsNotifier.markRead/markAllRead` now apply optimistic updates with rollback on failure. Regression tests: `notifications_notifier_test.dart`.

### Gap 4 (FIXED) — Feed Personalization Not Forwarded

**Severity:** MEDIUM

`ApiContentRepository.getFeed` now passes `languages`, `interests`, `district` query params to backend.

---

## Pass 2 Fixes (2026-08-01)

### PARTIAL-1 → COMPLETE: "Not Interested / Hide Story"

**What was missing (from Pass 1 audit):**
- `StoryActionSheet` did not expose a Hide tile
- `ContentRepository` had no `hideArticle`/`unhideArticle` methods
- feed-service did not filter `hidden_articles` from feed results

**What was implemented (Pass 2 confirmed already done in repo):**

The reader app and backend were already fully implemented before this pass started. This pass verified end-to-end correctness and confirmed the following evidence:

**Flutter (`apps/flutter_user/`):**
- `content_repository.dart` — `hideArticle(String)` + `unhideArticle(String)` in abstract interface
- `api_content_repository.dart` — `POST /users/me/hidden-articles/:id` + `DELETE /users/me/hidden-articles/:id`
- `local_content_repository.dart` / `fallback_content_repository.dart` — offline no-ops
- `content_providers.dart` — `FeedNotifier.hideStory`: optimistic remove, backend persist, rollback on failure. `FeedNotifier.unhideStory`: re-insert at original index with race-condition guard
- `page_turn_feed.dart` — `_hideStory(article, index)` calls `notifier.hideStory`, then shows `AppSnackbar` with Undo; `_announce()` for screen readers
- `story_action_sheet.dart` — "Not interested" tile with `AppIcons.notInterested` icon, localized title/subtitle/semantics label, `onHide` callback
- All 9 ARB locales: `feedNotInterestedAction`, `feedNotInterestedSubtitle`, `a11yNotInterested`, `feedStoryHidden`
- Tests: `feed_notifier_test.dart` — hide persists, rollback on failure, unhide restores, race-condition guard (article already in feed)

**Backend:**
- `user-service` — `HiddenArticlesController` + `HiddenArticlesService` + `hidden_articles` migration 008 (already existed)
- `feed-service/feed.repository.ts` — all feed queries: `NOT EXISTS (SELECT 1 FROM hidden_articles h WHERE h.user_id=$uid AND h.article_id=a.id)` when `userId` present (personalized, category, local, state, trending, breaking, video feeds)
- Architecture: `hidden_articles` table is in the shared PostgreSQL database, same physical instance as feed-service queries. No cross-service HTTP hop required.
- Idempotent: `ON CONFLICT DO NOTHING` on hide; 204 on DELETE regardless

### PARTIAL-2 → COMPLETE: `isLiked` Not Reflected on Feed Reload

**What was missing (from Pass 1 audit):**
- `articles.repository.ts` did not join `article_reactions` → `isLiked` always `false` after reload

**Evidence (confirmed already implemented):**
- `feed.repository.ts` — `LEFT JOIN article_reactions ar ON ar.article_id=a.id AND ar.user_id=$uid`; `(ar.id IS NOT NULL) AS "isLiked"` — present in `getFeed`, `getTrending`, `getBreaking`
- `articles.repository.ts` — same LEFT JOIN in `findById`, `findMany`, `findRelated`; controller reads `req.user?.sub` (guest returns `false`)
- `feed.controller.ts` — uses `@OptionalAuth()` decorator; passes `req.user?.sub` to service for all three endpoints
- No N+1: single query, single LEFT JOIN

### PARTIAL-3 → COMPLETE: flutter_reporter Hardcoded Taxonomy IDs

**What was missing (from Pass 1 audit):**
- `reporter_api_client.dart:10-28` contained hardcoded UUID maps (by the time of Pass 2, these were already removed)
- No dynamic loading from API

**Evidence (confirmed already implemented + bug fixed):**
- `taxonomy_repository.dart` — `TaxonomyRepository.fetchCategories()`, `fetchDistricts(stateName:)`, `fetchStates()` against real backend endpoints
- `reporter_providers.dart` — `TaxonomyNotifier` with cache-seed-then-API pattern; offline, error, retry states
- `storage_providers.dart` — `PreferencesStorage.cacheCategories/Districts/States`; `getCachedCategories/Districts/States`
- `models.dart` — `TaxonomyCategory.fromJson/toJson`, `TaxonomyDistrict.fromJson/toJson`, `GeoState.fromJson/toJson`; JSON round-trip helpers for SharedPreferences caching
- **Bug fixed (Pass 2):** `TaxonomyNotifier.load()` offline path used `state.isEmpty` (which returns `false` while `isLoading=true`) to decide whether to set an error. Fixed to check `state.categories.isNotEmpty || state.districts.isNotEmpty || state.states.isNotEmpty` instead.
- 38 flutter_reporter tests pass covering all required scenarios

### PHASE 4 — Toolchain Fixes

#### ESLint Not Installed at Root

**Root cause:** `package.json` had `"lint": "eslint services/**/src/**/*.ts"` but ESLint was not listed in devDependencies and was not installed at root. The command failed with `eslint: command not found`.

**Fix:**
1. Added to root `devDependencies`: `eslint@^9.27.0`, `@eslint/js@^9.27.0`, `typescript-eslint@^8.32.1`
2. Created `eslint.config.js` (ESLint v9 flat config format) with TypeScript support, scoped to `services/**/src/**/*.ts`
3. Ran `npm install` to install packages

**23 genuine lint violations fixed (not suppressed):**
- All 6 `request-id.interceptor.ts` files: removed unused `tap` import from `rxjs/operators`
- All 6 `migration.service.ts` files: replaced `const crypto = require('crypto')` inside function with top-level `import { createHash } from 'crypto'`
- `analytics-service/kafka-event.consumer.ts`: removed unused `Inject`
- `content-service/articles.service.ts`: removed unused `ForbiddenException`
- `content-service/confirm-upload.dto.ts`: removed unused `IsString`
- `content-service/search.repository.ts`: removed unused `Logger`
- `notification-service/notifications.service.ts`: removed unused `BadRequestException`
- `user-service/app.module.ts`: removed unused `OnModuleInit`
- `user-service/otp.repository.ts`: removed unused `Logger` and `compare` (bcryptjs)
- `user-service/otp.service.ts`: removed unused `isNewUser` variable and assignments
- `user-service/users.service.ts`: removed unused `CreateUserDto` and `UpdateUserDto` imports

`npm run lint` now exits 0.

#### `npm run typecheck` Exit 1 (admin-dashboard / editor-cms JSX errors)

**Root cause:** `tsconfig.base.json` had no `include` field, so TypeScript picked up all `.ts`/`.tsx` files in the project, including `apps/admin-dashboard/src/**` and `apps/editor-cms/src/**`. These files use JSX and bundler-mode TypeScript settings incompatible with `tsconfig.base.json`.

**Fix:** Added to `tsconfig.base.json`:
```json
"include": ["services/**/*.ts"],
"exclude": ["**/node_modules/**", "**/dist/**"]
```

`npm run typecheck` now exits 0. The `apps/` directories each have their own `tsconfig.json` files and are not affected.

---

## Files Changed (Pass 2)

### Configuration
- `tsconfig.base.json` — added `include`/`exclude`
- `package.json` — added eslint, @eslint/js, typescript-eslint devDependencies
- `eslint.config.js` — new file (ESLint v9 flat config)

### Services — lint fixes (genuine violations, not suppressions)
- `services/analytics-service/src/common/interceptors/request-id.interceptor.ts`
- `services/analytics-service/src/modules/database/migration.service.ts`
- `services/analytics-service/src/modules/events/kafka-event.consumer.ts`
- `services/content-service/src/common/interceptors/request-id.interceptor.ts`
- `services/content-service/src/modules/articles/articles.service.ts`
- `services/content-service/src/modules/database/migration.service.ts`
- `services/content-service/src/modules/media/dto/confirm-upload.dto.ts`
- `services/content-service/src/modules/search/search.repository.ts`
- `services/feed-service/src/common/interceptors/request-id.interceptor.ts`
- `services/feed-service/src/modules/database/migration.service.ts`
- `services/monetization-service/src/common/interceptors/request-id.interceptor.ts`
- `services/monetization-service/src/modules/database/migration.service.ts`
- `services/notification-service/src/common/interceptors/request-id.interceptor.ts`
- `services/notification-service/src/modules/database/migration.service.ts`
- `services/notification-service/src/modules/notifications/notifications.service.ts`
- `services/user-service/src/app.module.ts`
- `services/user-service/src/common/interceptors/request-id.interceptor.ts`
- `services/user-service/src/modules/database/migration.service.ts`
- `services/user-service/src/modules/otp/otp.repository.ts`
- `services/user-service/src/modules/otp/otp.service.ts`
- `services/user-service/src/modules/users/users.service.ts`

### flutter_reporter — bug fix
- `apps/flutter_reporter/lib/core/features/reporter/presentation/reporter_providers.dart` — offline error logic fix in `TaxonomyNotifier.load()`

### flutter_user — dart format (auto-formatted, no logic changes)
- `apps/flutter_user/lib/l10n/app_localizations_kn.dart`
- `apps/flutter_user/lib/l10n/app_localizations_ml.dart`
- `apps/flutter_user/lib/shared/widgets/feed/page_turn_feed.dart`
- `apps/flutter_user/lib/shared/widgets/feed/story_action_sheet.dart`

### Documentation
- `docs/feature-completion/FINAL_FEATURE_VERIFICATION.md`
- `docs/feature-completion/IMPLEMENTATION_REPORT.md`
- `docs/feature-completion/USER_APP_FEATURE_MATRIX.md`
- `docs/feature-completion/BACKEND_FEATURE_MATRIX.md`
- `docs/feature-completion/API_CONTRACT_CHANGES.md`
- `docs/feature-completion/DATABASE_MIGRATIONS.md`

---

## Pass 3 — NexVaani Differentiation Phase 1 (2026-08-02)

Commit `035be16` — 173 files, +15,058 lines.

### Three reader-facing differentiators (end-to-end)

| Differentiator | Backend | Flutter UI | Tests |
|---|---|---|---|
| **Trust Card** | migrations 014–015, publishers, source links, verification audit | `trust_card_sheet.dart`, `trust_indicator.dart` | `trust.authorization.spec.ts`, `phase1_trust_indicator_test.dart` |
| **Why This Story** | `feedReason` on `GET /feed`, `suppressedInterests` filter | `why_this_story_sheet.dart` wired into `story_action_sheet.dart` | `feed-reason.spec.ts`, `phase1_why_this_story_test.dart` |
| **Local Impact** | migration 016, `local-impacts` module | `local_impact_section.dart` on story detail | `local-impacts.authorization.spec.ts`, `phase1_local_impact_test.dart` |

### Key Flutter wire-ups completed after interrupted agent run
- `getFeed` switched from `GET /articles` → `GET /feed` (feed-service)
- `suppressedInterests`, `mandalId`, `localityId` forwarded from prefs
- Feed refresh after "Show fewer" via `feedProvider.notifier.refresh()`
- `suppressedCategorySlugs` synced via `PATCH /users/me/preferences`
- Differentiation analytics via `POST /events/differentiation`

### Infrastructure
- nginx `/v1/events` proxy → analytics-service
- `docs/differentiation/PHASE1_ARCHITECTURE.md` + `DATA_RETENTION_POLICY.md`

### Also shipped (parity / hyperlocal foundations)
- Mandals/localities taxonomy (009–010), jobs (011), magazines (012), horoscope (013)
- Flutter screens: buzz, jobs, magazines, horoscope, mandal/locality onboarding
- Cricket scores module (mock provider)

### Apply migrations before running against live DB
content 009–016, user 009–010, analytics 003 (see `DATABASE_MIGRATIONS.md`).
