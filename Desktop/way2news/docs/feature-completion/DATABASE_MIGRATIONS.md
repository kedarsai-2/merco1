# Database Migrations Inventory

> Updated: 2026-08-02 (Phase 1 differentiation pass)
> All migration files are plain SQL applied by each service's `MigrationService`.

---

## auth-service
_No dedicated migration directory found — auth uses user-service's schema for `users` and `user_sessions`._

---

## user-service (`services/user-service/migrations/`)

| # | File | Tables | Status |
|---|---|---|---|
| 001 | `001_create_users_schema.sql` | `users`, `user_sessions` | ✅ Applied |
| 002 | `002_align_user_sessions_schema.sql` | `user_sessions` (column alignment) | ✅ Applied |
| 003 | `003_create_user_bookmarks.sql` | `user_bookmarks` | ✅ Applied |
| 004 | `004_create_user_push_tokens.sql` | `user_push_tokens` | ✅ Applied |
| 005 | `005_add_user_roles.sql` | `users.roles` | ✅ Applied |
| 006 | `006_add_bookmark_unique_constraint.sql` | `user_bookmarks.UNIQUE(user_id,article_id)` | ✅ Applied |
| 007 | `007_add_location_to_users.sql` | `users.district`, `users.state` | ✅ Applied |
| 008 | `008_create_hidden_articles.sql` | `hidden_articles` | ✅ Applied |
| 009 | `009_add_mandal_locality_to_users.sql` | `users.mandal_id`, `users.locality_id` | 🆕 Phase 1 — apply before hyperlocal feed |
| 010 | `010_add_suppressed_categories.sql` | `users.suppressed_category_slugs JSONB` | 🆕 Phase 1 — "Show fewer like this" |

All 8 pre-Phase-1 migrations exercised by the backend jest suite via in-memory SQLite migration harness. Migrations 009–010 ship with Phase 1 differentiation (commit `035be16`).

> **Architecture note:** The `hidden_articles` table is in user-service's migration set but is queried by the feed-service via a shared PostgreSQL database. This is consistent with the existing pattern (feed-service already joins `regions` and `categories` from content-service via the same shared database). No cross-service HTTP hop is required for the hidden-articles exclusion filter.

---

## content-service (`services/content-service/migrations/`)

| # | File | Tables | Status |
|---|---|---|---|
| 001a | `001_create_articles_schema.sql` | `articles`, `categories`, `article_views`, `article_shares` | ✅ Applied |
| 001b | `001_create_comments.sql` | `comments`, `comment_reactions`, `comment_reports` | ✅ Applied |
| 002a | `002_add_comment_user_index.sql` | `idx_comments_user_id` | ✅ Applied |
| 002b | `002_create_assignments.sql` | `assignments` | ✅ Applied |
| 003 | `003_extend_media_assets.sql` | `media_assets` (extended columns) | ✅ Applied |
| 004 | `004_add_media_indexes.sql` | Indexes on `media_assets` | ✅ Applied |
| 005 | `005_create_polls.sql` | `polls`, `poll_options`, `poll_votes` | ✅ Applied |
| 006 | `006_add_feed_pagination_indexes.sql` | Composite indexes for cursor pagination | ✅ Applied |
| 007 | `007_create_article_reactions.sql` | `article_reactions.UNIQUE(user_id,article_id)` | ✅ Applied |
| 008 | `008_publishing_workflow.sql` | `articles.status`, `article_audits` | ✅ Applied |
| 009 | `009_create_mandals_localities.sql` | `mandals`, `localities` | 🆕 Hyperlocal taxonomy |
| 010 | `010_add_hyperlocal_to_articles.sql` | `articles.mandal_id`, `articles.locality_id` | 🆕 Hyperlocal |
| 011 | `011_create_jobs.sql` | `jobs` | 🆕 Parity vertical |
| 012 | `012_create_magazines.sql` | `magazines`, `magazine_editions` | 🆕 Parity vertical |
| 013 | `013_add_zodiac_sign_to_articles.sql` | `articles.zodiac_sign` | 🆕 Horoscope filter |
| 014 | `014_create_publishers.sql` | `publishers` | 🆕 Phase 1 Trust Card |
| 015 | `015_add_trust_fields_to_articles.sql` | `verification_state`, `article_source_links`, `article_verification_audit` | 🆕 Phase 1 Trust Card |
| 016 | `016_create_local_impacts.sql` | `local_impacts`, `local_impact_locations` | 🆕 Phase 1 Local Impact |

> **Architecture note:** The `article_reactions` table is in content-service's migration set but is also LEFT JOINed by feed-service queries for the `isLiked` field. Same shared-database pattern as above.

> **Apply order (Phase 1):** 009 → 010 → 011 → 012 → 013 → 014 → 015 → 016 (ascending filename). Migration 015 must be applied before feed-service queries `verification_state`.

---

## feed-service (`services/feed-service/migrations/`)

| # | File | Tables | Status |
|---|---|---|---|
| 001 | `001_create_feed_schema.sql` | `feed_cache`, `feed_preferences` | ✅ Applied |
| 002 | `002_create_feed_reads.sql` | `feed_reads` | ✅ Applied |

_No new feed-service migrations in Phase 1 — `feedReason` and `verificationState` are computed/projected at query time from content-service columns._

---

## notification-service (`services/notification-service/migrations/`)

| # | File | Tables | Status |
|---|---|---|---|
| 001 | `001_create_notifications_schema.sql` | `notifications` | ✅ Applied |
| 002 | `002_fix_notifications_columns_and_add_read_state.sql` | `notifications.is_read` | ✅ Applied |
| 003 | `003_notification_deduplication.sql` | `notifications.UNIQUE(user_id,reference_id)` | ✅ Applied |

---

## analytics-service (`services/analytics-service/migrations/`)

| # | File | Tables | Status |
|---|---|---|---|
| 001 | `001_create_analytics_schema.sql` | `events` | ✅ Applied |
| 002 | `002_create_event_ingestion_tables.sql` | `article_events`, `user_events` | ✅ Applied |
| 003 | `003_create_differentiation_events.sql` | `differentiation_events` | 🆕 Phase 1 telemetry |

---

## monetization-service (`services/monetization-service/migrations/`)

| # | File | Tables | Status |
|---|---|---|---|
| 001 | `001_create_monetization_schema.sql` | `advertisements`, `ad_impressions` | ✅ Applied |

---

## Migration Validation Notes

- All migrations use `CREATE TABLE IF NOT EXISTS` / `CREATE INDEX IF NOT EXISTS` / `ADD COLUMN IF NOT EXISTS` — safe for both fresh and upgraded schemas.
- The backend jest suite exercises migrations against an in-memory SQLite database for each service.
- **Phase 1 cross-service apply order (recommended):** content 009–016, user 009–010, analytics 003. Services are logically independent but share one physical DB in dev.
- `article_reactions` maintains `likes_count` on `articles` application-side via `ReactionsRepository`. This is by design (consistent with the codebase's raw-SQL style) but means `likes_count` can drift from direct DB writes.
- Feed-service SQL references `articles.verification_state` (migration 015). Running feed queries against a DB that has not applied 015 will fail.
