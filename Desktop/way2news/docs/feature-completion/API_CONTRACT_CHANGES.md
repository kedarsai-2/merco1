# API Contract Changes — Feature-Completion Pass

> Updated: 2026-08-02 (three passes combined)

---

## Pass 1 Changes (2026-07-31): Flutter → Backend New Parameters

### `GET /feed` — personalization query params

| Parameter | Type | Description |
|---|---|---|
| `languages` | `string` (comma-separated) | e.g. `te,en` — filters feed to articles in those languages |
| `interests` | `string` (comma-separated) | e.g. `politics,sports` — filters feed by topic interests |
| `district` | `string` | e.g. `Guntur` — filters feed to district-local stories |

**Flutter change:** `api_content_repository.dart` → `getFeed` now passes these when non-null/non-empty.  
**Backend change:** none — feed-service already accepted these params.

---

## Pass 1 Changes (2026-07-31): New Methods on ContentRepository Interface

| Method | Endpoint | Notes |
|---|---|---|
| `likeArticle(id)` | `POST /articles/:id/reactions` | Idempotent server-side |
| `unlikeArticle(id)` | `DELETE /articles/:id/reactions` | Idempotent server-side |
| `getReplies(articleId, commentId)` | `GET /articles/:id/comments/:id/replies` | Cursor-paged |
| `postReply(articleId, parentId, body)` | `POST /articles/:id/comments/:id/replies` | |
| `editComment(articleId, commentId, body)` | `PATCH /articles/:id/comments/:id` | Owner-only |
| `deleteComment(articleId, commentId)` | `DELETE /articles/:id/comments/:id` | Owner/admin |
| `reportComment(articleId, commentId, reason)` | `POST /articles/:id/comments/:id/reports` | |
| `reportArticle(articleId, reason)` | `POST /articles/:id/reports` | |
| `getRelatedArticles(articleId)` | `GET /articles/:id/related` | |
| `getMutedSources()` | `GET /users/me/muted-sources` | |
| `muteSource(sourceId)` | `POST /users/me/muted-sources/:id` | |
| `unmuteSource(sourceId)` | `DELETE /users/me/muted-sources/:id` | |
| `markAllNotificationsRead()` | `POST /notifications/read-all` | Returns count updated |
| `getUnreadNotificationsCount()` | `GET /notifications/unread-count` | |

---

## Pass 2 Changes (2026-08-01): Hide Story + isLiked

### New ContentRepository methods (hide/unhide)

| Method | Endpoint | Notes |
|---|---|---|
| `hideArticle(String articleId)` | `POST /users/me/hidden-articles/:id` | Idempotent — ON CONFLICT DO NOTHING server-side |
| `unhideArticle(String articleId)` | `DELETE /users/me/hidden-articles/:id` | Idempotent — 204 regardless |

### Feed response shape change: `isLiked` field

All feed and article-detail endpoints now return the authenticated user's actual reaction state:

```json
{
  "id": "...",
  "title": "...",
  "isLiked": true
}
```

- **Authenticated users:** `isLiked` reflects whether `article_reactions` has a row for `(userId, articleId)`.
- **Guest requests:** `isLiked` is always `false`.
- **Implementation:** Backend controllers read `req.user?.sub` (from JWT) and pass it down to the repository, which performs a `LEFT JOIN article_reactions`. No public query parameter is trusted for userId.

### API Constants Added to flutter_user

File: `apps/flutter_user/lib/core/constants/api_constants.dart`

```dart
static String articleReactions(String id) => '/articles/$id/reactions';
static String commentReplies(String articleId, String commentId)
    => '/articles/$articleId/comments/$commentId/replies';
static String commentById(String articleId, String commentId)
    => '/articles/$articleId/comments/$commentId';
static String commentReactionById(String articleId, String commentId)
    => '/articles/$articleId/comments/$commentId/reactions';
static String commentReportById(String articleId, String commentId)
    => '/articles/$articleId/comments/$commentId/reports';
static String articleReports(String id) => '/articles/$id/reports';
static String relatedArticles(String id) => '/articles/$id/related';
static const String mutedSources = '/users/me/muted-sources';
static String mutedSourceById(String id) => '/users/me/muted-sources/$id';
static const String hiddenArticles = '/users/me/hidden-articles';
static String hiddenArticleById(String id) => '/users/me/hidden-articles/$id';
static const String notificationsReadAll = '/notifications/read-all';
static const String notificationsUnreadCount = '/notifications/unread-count';
```

---

## No Breaking Backend Schema Changes

All API endpoint URLs, HTTP methods, and response shapes are backwards-compatible. The `isLiked` field was already present in the response type (`FeedArticle.isLiked`) — it now returns accurate values instead of always `false`.

---

## flutter_reporter Taxonomy API Contracts

The reporter app now calls three public endpoints on startup:

| Method | Endpoint | Response |
|---|---|---|
| GET | `/categories` | `[{ "id": "uuid", "name": "...", "slug": "...", "sortOrder": 0 }]` |
| GET | `/states` | `[{ "id": "uuid", "name": "..." }]` |
| GET | `/districts?state=Andhra Pradesh` | `[{ "id": "uuid", "name": "...", "state": "..." }]` |

These endpoints are `@Public()` in the content-service — no auth token required. The `state` query parameter filters districts by state name string.

Stable UUIDs (not display labels) are persisted in reporter drafts as `categoryId` and `locationId`. Display names are resolved from the loaded taxonomy at render time via `ReporterStory.withResolvedNames(categories:, districts:)`.

---

## Pass 3 Changes (2026-08-02): NexVaani Differentiation Phase 1

### Flutter feed source change: `GET /feed` (not `GET /articles`)

`ApiContentRepository.getFeed` now calls **feed-service** `GET /feed` so every article carries a non-null `feedReason` and `verificationState`. Category chips map to `feedType=category&categoryId=` when a resolvable category UUID is known.

### `GET /feed` — new query params

| Parameter | Type | Description |
|---|---|---|
| `suppressedInterests` | `string` (comma-separated) | Category slugs to exclude ("Show fewer like this") |
| `mandalId` | `uuid` | Hyperlocal mandal filter |
| `localityId` | `uuid` | Hyperlocal locality filter |
| `mandalName` | `string` | Display-only — passed through to `feedReason.displayParameters` |
| `localityName` | `string` | Display-only — passed through to `feedReason.displayParameters` |
| `feedType` | `string` | e.g. `category` when filtering by category chip |

### `GET /feed` — response shape addition: `feedReason`

Every `FeedArticle` now includes:

```json
{
  "feedReason": {
    "reasonCode": "SELECTED_DISTRICT",
    "displayParameters": { "districtName": "Guntur" },
    "availableActions": ["CHANGE_LOCATION", "SHOW_FEWER"]
  },
  "verificationState": "VERIFIED_SOURCE"
}
```

Never includes raw scores, weights, or user identifiers.

### `GET /articles/:id` — optional embeds

| Query param | Effect |
|---|---|
| `?includeTrust=true` | Embeds `trustData` object (publisher, source links, correction history, verification audit) |
| `?includeImpact=true` | Embeds `localImpacts[]` array (non-expired impacts only) |

### New content-service endpoints

| Method | Endpoint | Auth | Notes |
|---|---|---|---|
| GET | `/articles/:id/trust` | public | Standalone trust card payload |
| PATCH | `/articles/:id/verification` | editor/admin | Writes audit row |
| POST | `/articles/:id/source-links` | reporter-owner/editor/admin | |
| DELETE | `/articles/:id/source-links/:linkId` | reporter-owner/editor/admin | |
| GET/POST/PATCH/DELETE | `/articles/:id/impacts` | public read; editor write | Local Impact CRUD |
| GET/POST/PATCH | `/publishers` | admin write | Publisher identity backing Trust Card |

### New user-service endpoint

| Method | Endpoint | Body field | Notes |
|---|---|---|---|
| PATCH | `/users/me/preferences` | `suppressedCategorySlugs: string[]` | Synced from Flutter "Show fewer" |

### New analytics-service endpoint

| Method | Endpoint | Auth | Notes |
|---|---|---|---|
| POST | `/events/differentiation` | user/editor/admin | PII-sanitized; fire-and-forget from Flutter |

Gateway: nginx proxies `/v1/events` → analytics-service (includes `/v1/events/differentiation`).

### Flutter model additions

- `ArticlePreview.feedReason` — always present (`GENERAL_FEED` default)
- `ArticlePreview.verificationState` — defaults to `unverified`
- `ArticleDetail.trustData` — populated when `?includeTrust=true`
- `ArticleDetail.localImpacts` — populated when `?includeImpact=true`
