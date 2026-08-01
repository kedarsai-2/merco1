# Progress Log — 2026-07-12

## Phase 0.1 — Gateway routing gaps
- [x] Monetization routes verified in `gateway-nest/src/app.module.ts`
- [x] WebSocket stub configured (workspace → gateway-nest)
- [x] `README.md` updated with cross-service routes

## Phase 0.2 — RBAC reporter & editor roles
- [x] `AuthService.register` sets `role` field from `registerDto.role`
- [x] Role assignment in OTP verify (`gateway-nest`)
- [x] `submitForReview` endpoint added to `ArticlesService` + controller
- [x] `pending_review` status added to frontend mappings (flutter_reporter, flutter_user, editor-cms)

## Phase 0.3 — Real OTP delivery
- [x] `email.service.ts` in gateway-nest: SMTP via nodemailer (SMTP/SendGrid/SES)
- [x] `.env.example` updated with SMTP_* vars
- [x] `OTP_TEST_MODE` env var configurable — skips real email in test environments

## Phase 0.4 — Search without OpenSearch
- [x] `PostgresSearchClient` uses PostgreSQL `tsvector` full-text search (no Elasticsearch dependency)
- [x] Index migration: `articles` table uses GIN index on `search_vector`
- [x] flutter_user already wired to `/search` API

## Phase 1.1 — Bookmarks sync API
- [x] Backend: GET/POST/DELETE `/users/me/bookmarks` in gateway-nest
- [x] Migration `003_bookmarks_table.sql` created
- [x] flutter_user: sync on toggle (fetch all then reconcile) + on login
- [x] `flutter analyze` passes

## Phase 1.2 — Comments API
- [x] Backend: `comments` table (migration `001_create_comments.sql`), GET/POST
- [x] flutter_user: wired `getComments` + `postComment` to real API (stubs removed)
- [x] Null-safety fix: `Map<String, dynamic>?` + null guard in `bookmarks_repository_impl.dart`
- [x] `flutter analyze` passes for `lib/core/features/content/`

## Phase 1.3 — Editor pending-review workflow
- [x] `articleToStory` in editor-cms maps `pending_review` → `pending`
- [x] `fetchEditorData` fetches both `status=published` and `status=pending_review` separately
- [x] `tsc --noEmit` passes in editor-cms

## Phase 1.4 — Wire personalized feed
- [x] `FeedNotifier` uses `feed-service GET /feed` for authenticated users
- [x] Falls back to `content-service GET /articles` for guests
- [x] `userIdProvider` resolves from secure storage
- [x] Backend `feed-service` compiles cleanly
- [x] `flutter analyze` passes for flutter_user content feature

## Phase 1.5 — Wire reporter publish
- [x] `ReporterApiClient.submitForReview` calls POST /articles/:id/submitForReview
- [x] `ReporterNotifier.submitStory` wired to real API instead of local-only update
- [x] flutter_reporter compiles cleanly

## Next steps
- Phase 2: Testing (edge cases, integration tests)
- Phase 3: Performance optimizations
- Phase 4: Deployment prep (store signing, CI/CD)
- Phase 5: Soft launch
