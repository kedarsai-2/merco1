# NexVaani Differentiation — Phase 1 Architecture

Status: complete, ready to commit. Phase 1 differentiators are end-to-end (schema → services → gateway → Flutter UI → tests); remaining gaps closed (retention policy, Show Fewer feed refresh, nginx `/v1/events` proxy, personalization sync of suppressed categories, feed `verificationState` projection, local-impact smoke test).
Scope: three reader-facing differentiators — Trust Card, Why This Story, Local Impact — implemented end-to-end (schema → service → API → Flutter model → Flutter UI → tests), backend-connected, persistent, localized (9 locales), accessible, and offline-aware.

This document is the source of truth for what was found in the codebase, what was changed, and why.

---

## 1. What was found (existing reusable components)

### content-service (`services/content-service`)
- `modules/articles/` follows a clean controller → service → repository split.
  - Repository uses a shared `ARTICLE_PROJECTION` and a `VISIBILITY_GUARD` (`deleted_at IS NULL AND (published_at IS NULL OR published_at <= NOW())`).
  - `findByIdRaw` bypasses the visibility guard for editorial ops; `findById` respects it for readers.
  - Correction history already exists: `article_correction_history` table + `addCorrection` (transactional, snapshots old content) + `getCorrectionHistory`. `articles.correction_count` is already maintained.
  - Editorial audit already exists: `article_editorial_log` + `logEditorialAction`.
- Auth is role-based via `@Roles(...)` decorator + `AuthenticatedUser { sub, roles }`. Helper predicates `isEditor` / `isAdmin` live in the controller. `@Public()` marks anonymous-readable routes.
- Modules register in `app.module.ts` either as feature modules (`imports:`) or as flat controllers/providers. New self-contained features use the feature-module pattern (see `MandalsModule`).

### The `publisher_id` gap (confirmed)
- `articles.publisher_id` column exists (projected as `publisherId`) and is written on insert, but **no `publishers` table exists**. It was a dangling FK-less column. Phase 1 introduces the real `publishers` table (migration 014). Existing rows keep their `publisher_id` value; the new table is additive and does not backfill or constrain existing data (no FK added to avoid breaking historical rows with orphan publisher ids).

### feed-service (`services/feed-service`)
- `FeedRepository.getFeed` builds a `scored` CTE. Approved ranking signals (the ONLY ones we may surface as "why"):
  - `breaking` → +100, `featured` → +50, recency decay `100 - hours_since_published`.
  - Explicit `WHERE` filters: `region_id`, `mandal_id`, `locality_id`, `category_id`, `language_code`, `city` (district), `state_province`, interest `slug`.
  - `trending` and `breaking` are separate ranked endpoints.
- IMPORTANT gap: the `scored` CTE did **not** project `mandal_id` / `locality_id`, so feed-reason computation needed those added to the projection.

### user-service
- Preferences and hyperlocal location columns already exist (migrations 007, 009). `hidden_articles` (008) already powers "not interested". Suppressed categories are new (migration 010).

### Flutter (`apps/flutter_user`)
- `content_entities.dart` has `ArticleDetail` with `corrections` already parsed.
- `api_content_repository.dart` has `_detailFromJson` / `_previewFromJson`.
- `shared/widgets/article/` already exists (good home for the three new sheets/sections).
- `shared/widgets/feed/story_action_sheet.dart` has Bookmark + Not Interested — the insertion point for "Why this story?".
- 9 `.arb` locale files exist; l10n is generated via `flutter gen-l10n`.

---

## 2. Proposed schema changes (with rationale)

| Migration | Service | Purpose |
|---|---|---|
| `014_create_publishers.sql` | content | Real `publishers` table backing the dangling `publisher_id`. Additive, no FK backfill. |
| `015_add_trust_fields_to_articles.sql` | content | `verification_state`, developing/sponsored flags, `article_source_links`, `article_verification_audit`. All default to the safe UNVERIFIED / false state. |
| `016_create_local_impacts.sql` | content | `local_impacts` + `local_impact_locations` with enums, official contact fields, expiry. |
| `010_add_suppressed_categories.sql` | user | `suppressed_category_slugs JSONB` (append-only, capped at 20 app-side). |
| `003_create_differentiation_events.sql` | analytics | PII-free event stream for the three features. |

Rationale highlights:
- **Verification is never inferred.** `verification_state` defaults to `UNVERIFIED` and only changes through an authorized editor action that writes an audit row. A URL never implies VERIFIED.
- **Source links carry a scheme CHECK** (`^https?://`) at the DB layer so malformed URLs cannot be persisted even if a service check is bypassed.
- **Local impacts carry an explicit `expires_at`** so stale urgency self-heals; the read path filters expired rows.
- **Denormalized `location_label`** on impact locations gives offline resilience without a taxonomy join.

## 3. Proposed API changes

New endpoints (all detailed in the final report):
- content: `GET /articles/:id/trust` (public), `PATCH /articles/:id/verification` (editor/admin), `POST` + `DELETE /articles/:id/source-links` (reporter-owner/editor/admin), `GET/POST/PATCH/DELETE /articles/:id/impacts`, publishers CRUD (admin).
- `GET /articles/:id` gains optional `?includeTrust=true` and `?includeImpact=true` — Flutter fetches article + trust + impact in one round trip on detail load.
- feed: every `FeedArticle` now carries a non-null `feedReason`. `GetFeedQueryDto` gains `suppressedInterests`.
- user: `PATCH /users/me/preferences` accepts `suppressedCategorySlugs`.
- analytics: `POST /events/differentiation`.

Backward compatibility: every new response field is **optional/additive**. Old clients ignore unknown fields; the new Flutter parsers are null-safe and default to safe values (`trustData: null`, `verificationState: unverified`, `feedReason: GENERAL_FEED`, `localImpacts: null`).

## 4. Privacy risks and mitigations

| Risk | Mitigation |
|---|---|
| "Why this story" leaking user data / raw scores | `computeFeedReason` derives display params **only** from request filter params, never from stored user rows. Scores, weights, userIds are never returned. Unit tests assert this. |
| Analytics carrying PII | `differentiation_events` service-layer sanitizer rejects PII-ish keys (email/token/lat/lng/interest names/full text). Fire-and-forget, never blocks reading. |
| Verification spoofing | Only editor/admin can change `verification_state`; every change writes an immutable audit row (`changed_by`, from/to). |
| Malicious source/official URLs | DB CHECK + service validation restrict to `http(s)://`; phone restricted to digits/`+`/`-`/space. |
| Offline stale urgency | Offline Local Impact shows "last verified" (not fetch time) + a stale-urgency notice when a deadline is <24h. |

## 5. Backward-compatibility strategy
- Additive migrations only; no existing migration edited.
- All new columns are `NOT NULL DEFAULT <safe>` or nullable.
- New API fields are opt-in (`?includeTrust`, `?includeImpact`) or additive-and-defaulted (`feedReason`).
- Flutter parsing is null-safe with safe fallbacks; a response missing every new field renders exactly as before.

## 6. Migration order
Apply per service in ascending filename order. Cross-service ordering is independent (separate databases logically; shared physical DB in dev). Recommended: content 014 → 015 → 016, user 010, analytics 003. No migration depends on another service's migration.

## 7. Data retention
See `DATA_RETENTION_POLICY.md`. Summary: corrections + verification audit are permanent (append-only); source links live until article delete (CASCADE); local impacts archive 90 days after `expires_at`; analytics events anonymize (strip `user_id`) after 90 days; feed reasons are never persisted (computed per-response).
