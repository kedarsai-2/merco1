# Way2News Backend — Feature Matrix

> Updated: 2026-08-02 (Phase 1 differentiation pass)
> Backend: `services/` (7 NestJS micro-services)

Legend: ✅ IMPLEMENTED · ⚠️ PARTIAL · ❌ MISSING

---

## auth-service

| Feature | Status | Controller | Service | Route | HTTP | DB | Auth guard | Test |
|---|---|---|---|---|---|---|---|---|
| OTP send | ✅ | `auth.controller.ts` | `auth.service.ts` | `/auth/otp/send` | POST | `otp_codes` | public | jest suite |
| OTP verify + JWT issue | ✅ | `auth.controller.ts` | `auth.service.ts` | `/auth/otp/verify` | POST | `users`, `user_sessions` | public | jest suite |
| Token refresh | ✅ | `auth.controller.ts` | `auth.service.ts` | `/auth/refresh` | POST | `user_sessions` | refresh token | jest suite |
| Logout | ✅ | `auth.controller.ts` | `auth.service.ts` | `/auth/logout` | POST | `user_sessions` | access token | jest suite |
| Health check | ✅ | `health.controller.ts` | — | `/health` | GET | — | public | — |

---

## user-service

| Feature | Status | Controller | Service | Route | HTTP | DB | Auth guard | Test |
|---|---|---|---|---|---|---|---|---|
| Get profile | ✅ | `users.controller.ts` | `users.service.ts` | `/users/me` | GET | `users` | auth | jest suite |
| Update profile | ✅ | `users.controller.ts` | `users.service.ts` | `/users/me` | PATCH | `users` | auth | jest suite |
| Update preferences (suppressed categories) | ✅ | `users.controller.ts` | `users.service.ts` | `/users/me/preferences` | PATCH | `users.suppressed_category_slugs` | auth | jest suite |
| Register device token | ✅ | `device-tokens.controller.ts` | `device-tokens.service.ts` | `/users/me/device-tokens` | POST | `user_push_tokens` | auth | jest suite |
| Bookmarks list | ✅ | `bookmarks.controller.ts` | `bookmarks.service.ts` | `/users/me/bookmarks` | GET | `user_bookmarks` | auth (owner) | jest suite |
| Bookmark add | ✅ | `bookmarks.controller.ts` | `bookmarks.service.ts` | `/users/me/bookmarks/:id` | POST | `user_bookmarks` | auth (owner) | jest suite |
| Bookmark remove | ✅ | `bookmarks.controller.ts` | `bookmarks.service.ts` | `/users/me/bookmarks/:id` | DELETE | `user_bookmarks` | auth (owner) | jest suite |
| Hidden articles add | ✅ | `hidden-articles.controller.ts` | `hidden-articles.service.ts` | `/users/me/hidden-articles` | POST | `hidden_articles` | auth (owner) | jest suite |
| Hidden articles list | ✅ | `hidden-articles.controller.ts` | `hidden-articles.service.ts` | `/users/me/hidden-articles` | GET | `hidden_articles` | auth (owner) | jest suite |
| Hidden articles remove | ✅ | `hidden-articles.controller.ts` | `hidden-articles.service.ts` | `/users/me/hidden-articles/:id` | DELETE | `hidden_articles` | auth (owner) | — |
| OTP controller | ✅ | `otp.controller.ts` | `otp.service.ts` | `/otp/send` | POST | `otp_codes` | public | jest suite |
| Health check | ✅ | `health.controller.ts` | — | `/health` | GET | — | public | — |

---

## content-service

| Feature | Status | Controller | Service | Route | HTTP | DB | Auth guard | Test |
|---|---|---|---|---|---|---|---|---|
| List articles (with isLiked for auth user) | ✅ | `articles.controller.ts` | `articles.service.ts` | `/articles` | GET | `articles` LEFT JOIN `article_reactions` | public (optional auth) | jest suite |
| Get article by ID (with isLiked) | ✅ | `articles.controller.ts` | `articles.service.ts` | `/articles/:id` | GET | `articles` LEFT JOIN `article_reactions` | public (optional auth) | jest suite |
| Get article with trust + impact embed | ✅ | `articles.controller.ts` | `articles.service.ts` | `/articles/:id?includeTrust=&includeImpact=` | GET | trust + local_impacts tables | public | `trust.authorization.spec.ts` |
| Get article trust card | ✅ | `articles.controller.ts` | `articles.service.ts` | `/articles/:id/trust` | GET | `publishers`, `article_source_links` | public | `trust.authorization.spec.ts` |
| Update verification state | ✅ | `articles.controller.ts` | `articles.service.ts` | `/articles/:id/verification` | PATCH | `articles`, `article_verification_audit` | editor/admin | `trust.authorization.spec.ts` |
| Add/delete source links | ✅ | `articles.controller.ts` | `articles.service.ts` | `/articles/:id/source-links` | POST/DELETE | `article_source_links` | reporter-owner/editor/admin | `trust.authorization.spec.ts` |
| Local impacts CRUD | ✅ | `local-impacts.controller.ts` | `local-impacts.service.ts` | `/articles/:id/impacts` | GET/POST/PATCH/DELETE | `local_impacts`, `local_impact_locations` | editor/admin write; public read | `local-impacts.authorization.spec.ts` |
| Publishers CRUD | ✅ | `publishers.controller.ts` | `publishers.service.ts` | `/publishers` | GET/POST/PATCH | `publishers` | admin write; public read | — |
| Mandals / localities list | ✅ | `mandals.controller.ts`, `localities.controller.ts` | respective services | `/mandals`, `/localities` | GET | `mandals`, `localities` | public | jest suite |
| Jobs list | ✅ | `jobs.controller.ts` | `jobs.service.ts` | `/jobs` | GET | `jobs` | public | jest suite |
| Magazines list | ✅ | `magazines.controller.ts` | `magazines.service.ts` | `/magazines` | GET | `magazines`, `magazine_editions` | public | jest suite |
| Cricket scores | ✅ | `cricket.controller.ts` | `cricket.service.ts` | `/cricket/matches` | GET | — (mock provider) | public | jest suite |
| Create article (reporter/editor) | ✅ | `articles.controller.ts` | `articles.service.ts` | `/articles` | POST | `articles` | reporter/editor/admin | jest suite |
| Update article | ✅ | `articles.controller.ts` | `articles.service.ts` | `/articles/:id` | PATCH | `articles` | auth (owner/editor/admin) | jest suite |
| Submit for review | ✅ | `articles.controller.ts` | `articles.service.ts` | `/articles/:id/submit` | PATCH | `articles` | reporter | jest suite |
| Approve (with schedule) | ✅ | `articles.controller.ts` | `articles.service.ts` | `/articles/:id/approve` | PATCH | `articles` | editor/admin | jest suite |
| Reject with feedback | ✅ | `articles.controller.ts` | `articles.service.ts` | `/articles/:id/reject` | PATCH | `articles` | editor/admin | jest suite |
| Schedule publish | ✅ | `scheduler.service.ts` | scheduler | — (cron job) | — | `articles` (scheduled_at) | internal | jest suite |
| Publish corrections | ✅ | `articles.controller.ts` | `articles.service.ts` | `/articles/:id/corrections` | PATCH | `articles.corrections` | editor/admin | — |
| Article reactions (like) | ✅ | `reactions.controller.ts` | `reactions.service.ts` | `/articles/:id/reactions` | POST | `article_reactions` | user/editor/admin | jest suite |
| Article unreact | ✅ | `reactions.controller.ts` | `reactions.service.ts` | `/articles/:id/reactions` | DELETE | `article_reactions` | user/editor/admin | jest suite |
| Related articles (with isLiked) | ✅ | `articles.controller.ts` | `articles.service.ts` | `/articles/:id/related` | GET | `articles` LEFT JOIN `article_reactions` | optional auth | — |
| Article reports | ✅ | `articles.controller.ts` | `articles.service.ts` | `/articles/:id/reports` | POST | `article_reports` | auth required | — |
| Article views | ✅ | `articles.controller.ts` | `articles.service.ts` | `/articles/:id/views` | POST | `article_views` | optional auth | jest suite |
| Article shares | ✅ | `shares.controller.ts` | shares service | `/articles/:id/shares` | POST | `article_shares` | optional auth | — |
| Categories list | ✅ | `categories.controller.ts` | `categories.service.ts` | `/categories` | GET | `categories` | public | jest suite |
| Comments list | ✅ | `comments.controller.ts` | `comments.service.ts` | `/articles/:id/comments` | GET | `comments` | public | jest suite |
| Post comment | ✅ | `comments.controller.ts` | `comments.service.ts` | `/articles/:id/comments` | POST | `comments` | auth required | jest suite |
| Edit comment | ✅ | `comments.controller.ts` | `comments.service.ts` | `/articles/:id/comments/:id` | PATCH | `comments` | auth (owner) | jest suite |
| Delete comment | ✅ | `comments.controller.ts` | `comments.service.ts` | `/articles/:id/comments/:id` | DELETE | `comments` | auth (owner/admin) | jest suite |
| Comment reactions | ✅ | `comments.controller.ts` | `comments.service.ts` | `/articles/:id/comments/:id/reactions` | POST | `comment_reactions` | auth required | jest suite |
| Comment reports | ✅ | `comments.controller.ts` | `comments.service.ts` | `/articles/:id/comments/:id/reports` | POST | `comment_reports` | auth required | — |
| Comment replies | ✅ | `comments.controller.ts` | `comments.service.ts` | `/articles/:id/comments/:id/replies` | GET/POST | `comments` (parent_id) | auth for POST | jest suite |
| Districts list | ✅ | `districts.controller.ts` | — | `/districts` | GET | `districts` | public | — |
| States list | ✅ | `regions/states.controller.ts` | `regions.service.ts` | `/states` | GET | `states` | public | — |
| Polls get | ✅ | `polls.controller.ts` | `polls.service.ts` | `/polls/:id` | GET | `polls` | public | jest suite |
| Poll vote | ✅ | `polls.controller.ts` | `polls.service.ts` | `/polls/:id/votes` | POST | `poll_votes` | auth required | jest suite |
| Poll duplicate vote prevention | ✅ | `polls.service.ts` | — | `409 ConflictException` | — | `poll_votes.UNIQUE(user_id,poll_id)` | auth required | jest suite |
| Search full-text | ✅ | `search.controller.ts` | `search.service.ts` | `/search?q=` | GET | `articles` (FTS) | public | jest suite |
| Search suggestions | ✅ | `search.controller.ts` | `search.service.ts` | `/search/suggestions?q=` | GET | — | public | — |
| Search trending | ✅ | `search.controller.ts` | `search.service.ts` | `/search/trending` | GET | — | public | — |
| Assignments (editor→reporter) | ✅ | `assignments.controller.ts` | `assignments.service.ts` | `/assignments` | GET/POST/PATCH | `assignments` | editor/admin | jest suite |
| Media upload | ✅ | `media.controller.ts` | `media.service.ts` | `/media/upload` | POST | `media_assets` | auth required | jest suite |
| Health check | ✅ | `health.controller.ts` | — | `/health` | GET | — | public | — |

---

## feed-service

| Feature | Status | Controller | Service | Route | HTTP | DB | Auth guard | Test |
|---|---|---|---|---|---|---|---|---|
| Personalized feed | ✅ | `feed.controller.ts` | `feed.service.ts` | `/feed` | GET | `articles`, `feed_reads` | guest-safe (optional auth) | jest suite |
| Feed reason per article | ✅ | `feed.repository.ts` | `feed-reason.util.ts` | `/feed` | GET | *(computed)* | guest-safe | `feed-reason.spec.ts` |
| Suppressed interests filter | ✅ | `feed.repository.ts` | `feed.service.ts` | `/feed?suppressedInterests=` | GET | categories slug filter | guest-safe | jest suite |
| `verificationState` on feed cards | ✅ | `feed.repository.ts` | feed.service.ts | `/feed` | GET | `articles.verification_state` (015) | guest-safe | `feed.repository.spec.ts` |
| Hyperlocal feed filters | ✅ | `feed.controller.ts` | `feed.service.ts` | `/feed?mandalId=&localityId=` | GET | `articles.mandal_id`, `articles.locality_id` | guest-safe | jest suite |
| Breaking news | ✅ | `feed.controller.ts` | `feed.service.ts` | `/feed/breaking` | GET | `articles` | public (optional auth) | jest suite |
| Trending | ✅ | `feed.controller.ts` | `feed.service.ts` | `/feed/trending` | GET | `articles` | public (optional auth) | jest suite |
| Cursor pagination | ✅ | `feed.controller.ts` | — | `?cursor=` | GET | — | — | jest suite |
| Hidden articles excluded (all feed endpoints) | ✅ | `feed.repository.ts` | feed.service.ts | all feed endpoints | — | NOT EXISTS subquery on `hidden_articles` when userId present | auth (optional) | jest suite |
| `isLiked` per-user reaction state | ✅ | `feed.repository.ts` | feed.service.ts | all feed endpoints | — | LEFT JOIN `article_reactions` when userId present | auth (optional) | jest suite |
| userId from JWT — never from query param | ✅ | `feed.controller.ts` | feed.service.ts | all feed endpoints | — | `@OptionalAuth()` + `req.user?.sub` | — | jest suite (covers this case) |
| Health check | ✅ | `health.controller.ts` | — | `/health` | GET | — | public | — |

---

## notification-service

| Feature | Status | Controller | Service | Route | HTTP | DB | Auth guard | Test |
|---|---|---|---|---|---|---|---|---|
| List notifications | ✅ | `notifications.controller.ts` | `notifications.service.ts` | `/notifications` | GET | `notifications` | auth required | jest suite |
| Mark single read | ✅ | `notifications.controller.ts` | `notifications.service.ts` | `/notifications/:id/read` | PATCH | `notifications` | auth (owner) | jest suite |
| Mark all read | ✅ | `notifications.controller.ts` | `notifications.service.ts` | `/notifications/read-all` | POST | `notifications` | auth required | jest suite |
| Unread count | ✅ | `notifications.controller.ts` | `notifications.service.ts` | `/notifications/unread-count` | GET | `notifications` | auth required | jest suite |
| Push via FCM | ✅ | Kafka consumer | `fcm.service.ts` | — (event-driven) | — | — | internal | jest suite |
| Real-time (WebSocket) | ✅ | — | `realtime.service.ts` | WS | — | — | auth required | jest suite |
| Deduplication | ✅ | migration `003_notification_deduplication.sql` | — | — | — | `notifications.UNIQUE` | — | — |
| Health check | ✅ | `health.controller.ts` | — | `/health` | GET | — | public | — |

---

## analytics-service

| Feature | Status | Controller | Service | Route | HTTP | DB | Auth guard | Test |
|---|---|---|---|---|---|---|---|---|
| Event ingestion | ✅ | `analytics.controller.ts` | `analytics.service.ts` | `/analytics/events` | POST | `events`, `article_events` | internal/admin | jest suite |
| Differentiation event ingest | ✅ | `analytics.controller.ts` | `analytics.service.ts` | `/events/differentiation` | POST | `differentiation_events` | user/editor/admin | `differentiation-events.spec.ts` |
| Read history | ✅ | — | analytics.service.ts | feed-service `feed_reads` | — | `feed_reads` | auth required | jest suite |
| Health check | ✅ | `health.controller.ts` | — | `/health` | GET | — | public | — |

---

## monetization-service

| Feature | Status | Controller | Service | Route | HTTP | DB | Auth guard | Test |
|---|---|---|---|---|---|---|---|---|
| Ad serving | ✅ | `monetization.controller.ts` | `monetization.service.ts` | `/ads` | GET | `advertisements` | public | jest suite |
| Health check | ✅ | `health.controller.ts` | — | `/health` | GET | — | public | — |
