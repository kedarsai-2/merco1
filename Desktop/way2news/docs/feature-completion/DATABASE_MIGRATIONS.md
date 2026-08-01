# Database Migrations Inventory

> Updated: 2026-08-01 (second verification pass)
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

All 8 migrations exercised by the backend jest suite via in-memory SQLite migration harness.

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

> **Architecture note:** The `article_reactions` table is in content-service's migration set but is also LEFT JOINed by feed-service queries for the `isLiked` field. Same shared-database pattern as above.

---

## feed-service (`services/feed-service/migrations/`)

| # | File | Tables | Status |
|---|---|---|---|
| 001 | `001_create_feed_schema.sql` | `feed_cache`, `feed_preferences` | ✅ Applied |
| 002 | `002_create_feed_reads.sql` | `feed_reads` | ✅ Applied |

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

---

## monetization-service (`services/monetization-service/migrations/`)

| # | File | Tables | Status |
|---|---|---|---|
| 001 | `001_create_monetization_schema.sql` | `advertisements`, `ad_impressions` | ✅ Applied |

---

## Migration Validation Notes

- All migrations use `CREATE TABLE IF NOT EXISTS` / `CREATE INDEX IF NOT EXISTS` — safe for both fresh and upgraded schemas.
- The backend jest suite exercises migrations against an in-memory SQLite database for each service.
- No pending or failing migrations detected.
- `article_reactions` maintains `likes_count` on `articles` application-side via `ReactionsRepository`. This is by design (consistent with the codebase's raw-SQL style) but means `likes_count` can drift from direct DB writes.
- No new migrations were added in Pass 2. The `hidden_articles` table (migration 008) and `article_reactions` table (migration 007) were already present and are the backing store for the now-complete hide-story and isLiked features.
