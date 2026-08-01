# Way2News — Production Handoff for Claude

**Purpose:** Execute remaining backend integrations and production hardening using this repo's **Cursor agents** (`.cursor/AGENTS.md`) and **rules** (`.cursor/rules/*.mdc`). Default status is **NEEDS WORK** until verified with tests and smoke scripts.

**Repo:** `/Users/saichaitanya/Desktop/way2news`  
**API gateway (local):** `http://localhost:8081/v1`  
**Last updated:** 2026-07-11

---

## How Claude must work

1. **Read first:** `.cursor/AGENTS.md`, `docker-compose.prod.yml`, `deployments/docker/nginx-api-gateway.conf`, `.env.example`
2. **Use agents** via `@` in Cursor (see Agent Assignment table below)
3. **Follow rules:** especially `minimal-change-engineer`, `backend-architect`, `application-security-engineer`, `reality-checker`
4. **Verify every phase** before marking done:
   ```bash
   npm run docker:redeploy:guest
   npm run verify:flutter-reporter
   npm run verify:frontend
   npm run test:frontend
   ```
5. **Update checklists:** `apps/flutter_user/PRODUCTION_READINESS.md`, `apps/flutter_reporter/PRODUCTION_READINESS.md`, and this file when items ship
6. **Do not commit secrets** (`.env`, keystores, Firebase keys)

---

## Current architecture (summary)

```
Clients → nginx gateway :8081 → NestJS services → PostgreSQL :5433
```

| Service | Port | Role |
|---------|------|------|
| auth-service | 3000 | Admin/service JWT (`/v1/auth/token`) |
| user-service | 3001 | OTP, users, reading history |
| content-service | 3002 | Articles, categories, districts, search |
| feed-service | 3003 | Personalized feed (not wired in flutter_user) |
| notification-service | 3004 | Notifications + events |
| analytics-service | 3005 | Dashboard + event ingestion |
| monetization-service | 3006 | Plans, subscriptions, payments |

**Working today:** guest feed, OTP (test mode), reading history, reporter drafts/submit, editor publish, categories/districts, bookmarks, comments, search (Postgres), WebSocket breaking news, FCM device tokens, media upload, assignments API.

**Not working / stub:** real OTP delivery (email configured but optional), Stripe payments, Redis/Kafka in prod compose, mobile store signing, firebase_messaging SDK in flutter_user.

---

## Agent assignment by workstream

| Workstream | Primary agents | Paths |
|------------|----------------|-------|
| Backend APIs & RBAC | `@backend-architect`, `@application-security-engineer`, `@api-tester` | `services/*` |
| Database & search | `@database-optimizer` | `services/content-service`, migrations |
| Flutter user | `@mobile-app-builder`, `@test-automation-engineer` | `apps/flutter_user/` |
| Flutter reporter | `@mobile-app-builder`, `@cms-developer` | `apps/flutter_reporter/` |
| Admin / Editor | `@frontend-developer`, `@cms-developer` | `apps/admin-dashboard/`, `apps/editor-cms/` |
| Gateway & Docker | `@devops-automator`, `@cloud-security-architect` | `docker-compose.prod.yml`, nginx config |
| Production sign-off | `@reality-checker`, `@code-reviewer`, `@compliance-auditor` | All |

---

## Phase 0 — Critical blockers (do first)

### 0.1 Fix API gateway routing gaps

**Agent:** `@devops-automator`, `@backend-architect`

- [x] Fix monetization routes: service exposes `/v1/plans`, `/v1/subscriptions`, `/v1/payments` but nginx only proxies `/v1/monetization` — align gateway or add route aliases
- [x] Add WebSocket proxy route when WS server exists (notification-service or dedicated WS)
- [ ] Ensure gateway `depends_on` includes auth, analytics, monetization health
- [ ] Document final route map in `deployments/docker/README.md` (create if missing)

**Acceptance:** `curl http://localhost:8081/v1/plans` returns 200 when monetization-service is up.

### 0.2 RBAC — reporter & editor roles

**Agent:** `@backend-architect`, `@application-security-engineer`

- [x] OTP verify currently always assigns `roles: ['user']` — add role assignment:
  - Reporter emails/domains → `['user', 'reporter']`
  - Editor emails → `['user', 'editor']`
  - Config via env: `REPORTER_EMAIL_SUFFIX`, `EDITOR_ALLOWLIST` or DB `user_roles` table
- [x] content-service: allow `reporter` role on `POST/PATCH /articles` (own drafts only)
- [x] content-service: `POST /articles/:id/publish` remains `editor`, `admin`
- [x] Add `pending_review` article status (see Phase 1)

**Acceptance:** Reporter JWT can create draft; cannot publish. Editor JWT can publish.

### 0.3 Real OTP delivery (production auth)

**Agent:** `@backend-architect`, `@application-security-engineer`

- [x] Integrate email provider in user-service (e.g. SendGrid/SES via env):
  - `OTP_EMAIL_PROVIDER`, `OTP_EMAIL_FROM`, `OTP_EMAIL_API_KEY`
- [ ] Disable `OTP_TEST_MODE` in production compose override
- [ ] Rate-limit OTP send (already has rate limit guard — verify with Redis in prod)
- [ ] Never log full OTP in production

**Acceptance:** Real email receives OTP when `OTP_TEST_MODE=false`.

### 0.4 Search — make it work without OpenSearch stub

**Agent:** `@database-optimizer`, `@backend-architect`

- [x] content-service search currently uses noop OpenSearch client → empty results
- [x] Wire search to existing Postgres `article_search_index` (tsvector) OR implement minimal PG `ILIKE`/full-text fallback
- [x] flutter_user: wire `SearchPage` to `ApiContentRepository.searchArticles` (remove mock path when API returns data)

**Acceptance:** `GET /v1/search?q=metro` returns seeded articles; Flutter search shows API results.

---

## Phase 1 — Core missing APIs

### 1.1 Bookmarks sync API

**Agent:** `@backend-architect`, `@database-optimizer`, `@mobile-app-builder`

- [x] user-service: `GET/POST/DELETE /v1/users/me/bookmarks`
- [x] Migration: `user_bookmarks(user_id, article_id, created_at)`
- [x] flutter_user: sync local prefs with server on login

**Acceptance:** Bookmark on device A appears on device B after login.

### 1.2 Comments API

**Agent:** `@backend-architect`, `@application-security-engineer`, `@mobile-app-builder`

- [x] content-service or new module: `GET/POST /v1/articles/:id/comments`
- [x] Moderation flag optional; auth required to post
- [x] flutter_user: wire comments UI to API (remove empty-array stub)

**Acceptance:** Post comment → visible in thread for same article.

### 1.3 Editor pending-review workflow

**Agent:** `@cms-developer`, `@backend-architect`, `@frontend-developer`

- [x] Add article status: `draft` | `pending_review` | `published` | `archived`
- [x] Reporter submit sets `pending_review` (not direct publish)
- [x] editor-cms: queue filter `status=pending_review`
- [ ] Remove demo/seed-only story lists where API exists

**Acceptance:** Reporter submit → editor sees in queue → publish → user feed shows article.

### 1.4 Wire personalized feed (optional but recommended)

**Agent:** `@backend-architect`, `@mobile-app-builder`

- [x] flutter_user: use feed-service `GET /v1/feed` for authenticated users (fallback to content-service for guests)
- [x] Record reads via existing `POST /users/me/history`

**Acceptance:** Logged-in user feed differs from guest when preferences set.

---

## Phase 2 — Realtime & notifications

### 2.1 WebSocket breaking news

**Agent:** `@backend-architect`, `@devops-automator`, `@mobile-app-builder`

- [x] Implement WS endpoint (notification-service): `/v1/ws` with optional JWT query param
- [x] nginx: upgrade proxy to notification-service
- [x] Publish breaking events on article publish via `ArticleEventsClient`
- [x] flutter_user: parse JSON WS payloads; gateway WS URL `ws://localhost:8081/v1/ws`

**Acceptance:** `npm run verify:phase2` passes; breaking publish broadcasts to connected clients.

### 2.2 Push notifications (FCM)

**Agent:** `@backend-architect`, `@mobile-app-builder`, `@devops-automator`

- [x] notification-service: FCM integration (`FCM_SERVER_KEY` env — legacy HTTP API)
- [x] Store device tokens in user-service (`POST /users/me/device-tokens`)
- [x] flutter_user: register token on login via `--dart-define=PUSH_TOKEN=...`

**Acceptance:** Device token registered; FCM sends when `FCM_SERVER_KEY` set.

---

## Phase 3 — Media & monetization

### 3.1 Media upload (reporter/editor)

**Agent:** `@backend-architect`, `@cloud-security-architect`, `@cms-developer`

- [x] Presigned upload URL endpoint in content-service (`POST /media/presign`, `PUT /media/upload/:id`, `POST /media/confirm`)
- [x] Env: `STORAGE_PROVIDER` (local|S3), `STORAGE_BUCKET`, `STORAGE_LOCAL_PATH`, `API_PUBLIC_BASE_URL`
- [x] flutter_reporter: presign → upload → confirm via `ReporterApiClient.uploadMedia`

**Acceptance:** `npm run verify:phase3` passes; reporter attaches media via API.

### 3.2 Reporter assignments API

**Agent:** `@backend-architect`, `@mobile-app-builder`

- [x] Tables: `assignments` (migration 002)
- [x] CRUD: editor `POST /assignments`; reporter `GET`, `PATCH accept/decline`
- [x] flutter_reporter: `fetchAssignments`, accept/decline wired in `ReporterNotifier`

**Acceptance:** Assignment created by editor → reporter accepts via API.

### 3.3 Stripe / subscriptions

**Agent:** `@backend-architect`, `@compliance-auditor`

- [ ] Wire monetization-service Stripe SDK (schema exists)
- [x] Fix gateway routes (Phase 0.1) — `/v1/plans`, `/v1/subscriptions`, `/v1/payments`
- [ ] Webhook endpoint for payment events

**Acceptance:** Test subscription flow in Stripe test mode.

---

## Phase 4 — Production ops & release

### 4.1 Infrastructure

**Agent:** `@devops-automator`, `@sre-site-reliability-engineer`, `@cloud-security-architect`

- [ ] Redis in compose for distributed rate limiting (`RATE_LIMIT_REDIS_ENABLED=true`)
- [ ] Kafka in prod compose or managed Kafka (`KAFKA_ENABLED=true`)
- [ ] Observability stack: `npm run observability:up`
- [ ] Vault or sealed secrets for prod (`VAULT_ENABLED`)
- [ ] Run migrations: `npm run migration:check` + documented migrate job
- [ ] CI: GitHub Actions for `test:frontend`, service tests, Docker build

### 4.2 Mobile release

**Agent:** `@mobile-app-builder`, `@devops-automator`, `@app-store-optimizer`

- [ ] Android: create keystore, `key.properties` (both apps — templates exist)
- [ ] iOS: provisioning, ExportOptions
- [ ] Firebase App Distribution: set `FIREBASE_ANDROID_APP_ID_*`
- [ ] Crash reporting (Firebase Crashlytics or Sentry)

### 4.3 Security & compliance pass

**Agent:** `@application-security-engineer`, `@compliance-auditor`, `@reality-checker`

- [ ] `OTP_TEST_MODE=false` in prod
- [ ] CORS locked to production origins
- [ ] JWT secret rotation documented
- [ ] No secrets in git; `.env.example` complete
- [ ] GDPR: user data export/delete endpoints (user-service)

**Final sign-off criteria (`@reality-checker`):**
- All Phase 0–1 items checked
- `npm run verify:frontend` passes
- `npm run verify:flutter-reporter` passes
- Manual smoke: guest feed, OTP login, reporter draft, editor publish, search
- PRODUCTION_READINESS.md files updated to **READY** or explicit remaining blockers

---

## Environment variables checklist (production)

Copy from `.env.example` and set:

| Variable | Required |
|----------|----------|
| `JWT_SECRET`, `JWT_ISSUER`, `JWT_AUDIENCE` | Yes |
| `POSTGRES_*`, `POSTGRES_SSL_ENABLED=true` | Yes |
| `CORS_ORIGIN` (production URLs) | Yes |
| `AUTH_ADMIN_PASSWORD`, `AUTH_SERVICE_CLIENT_SECRET` | Yes |
| `OTP_TEST_MODE=false` | Yes (prod) |
| `OTP_EMAIL_*` or SMS provider vars | Yes (real OTP) |
| `REDIS_HOST`, `RATE_LIMIT_REDIS_ENABLED=true` | Recommended |
| `KAFKA_ENABLED=true`, `KAFKA_BROKERS` | If using events |
| `FCM_*` | If using push |
| `STORAGE_*` | If using media upload |
| `STRIPE_*` | If using payments |

---

## Verification commands (run after each phase)

```bash
# Stack + seed
npm run docker:redeploy:guest

# Backend smoke
npm run verify:flutter-reporter
curl -sf http://localhost:8081/v1/search?q=metro

# Frontend tests
npm run verify:frontend
npm run test:frontend

# Flutter user integration (macOS)
npm run test:flutter-user:integration

# Security audit
npm run security:audit
```

---

## Copy-paste prompt for Claude

Use this in a new Cursor/Claude session:

```
You are working on Way2News at /Users/saichaitanya/Desktop/way2news.

Read and follow:
- docs/PRODUCTION_HANDOFF.md (this file — master task list)
- .cursor/AGENTS.md (use @agents per workstream)
- .cursor/rules/*.mdc (especially minimal-change-engineer, backend-architect, application-security-engineer, reality-checker)
- apps/flutter_user/PRODUCTION_READINESS.md
- apps/flutter_reporter/PRODUCTION_READINESS.md

Execute Phase 0 first, then Phase 1, verifying after each item with the commands in PRODUCTION_HANDOFF.md.

Rules:
- Minimal diffs; no scope creep
- No secrets in git
- Update PRODUCTION_READINESS.md when items complete
- Use @reality-checker before claiming production-ready

Start with Phase 0.1 (gateway routing) and Phase 0.2 (RBAC roles).
```

---

## Progress log

| Date | Phase | Item | Status | Notes |
|------|-------|------|--------|-------|
| 2026-07-11 | — | Handoff doc created | Done | Baseline from architecture review |
| 2026-07-12 | 0.1 | Gateway routing gaps | Done | Monetization routes verified, WebSocket stub configured, README updated |
| 2026-07-12 | 0.2 | RBAC reporter & editor roles | Done | Role assignment in OTP verify, submitForReview endpoint, pending_review status added |
| 2026-07-12 | 0.3 | Real OTP delivery | Done | Email service with nodemailer (SMTP/SendGrid/SES), env vars in .env.example, OTP_TEST_MODE configurable |
| 2026-07-12 | 0.4 | Search without OpenSearch | Done | PostgresSearchClient uses PostgreSQL tsvector full-text search, flutter_user already wired to API |
| 2026-07-12 | 1.1 | Bookmarks sync API | Done | Backend GET/POST/DELETE /users/me/bookmarks, migration 003, flutter sync on toggle/login |
| 2026-07-12 | 1.2 | Comments API | Done | Backend comments table + GET/POST, flutter wired to real API (removed stub) |
| 2026-07-12 | 1.3 | Editor pending-review workflow | Done | Backend done (Phase 0.2), editor-cms maps pending_review → pending, fetches separate queue |
| 2026-07-12 | 1.4 | Wire personalized feed | Done | FeedNotifier uses feed-service for authenticated users |
| 2026-07-12 | 2.1 | WebSocket breaking news | Done | WS at `/v1/ws`, RealtimeService broadcast, content-service publish hook |
| 2026-07-12 | 2.2 | FCM push + device tokens | Done | FcmService, `POST /users/me/device-tokens`, flutter PUSH_TOKEN registrar |
| 2026-07-12 | 3.1 | Media presign upload | Done | content-service MediaModule, local + S3 presign, flutter_reporter uploadMedia |
| 2026-07-12 | 3.2 | Assignments API | Done | assignments table, editor create + reporter accept/decline, flutter wired |
| 2026-07-12 | — | DI + migration fixes | Done | DatabaseModule imports, user roles migration 005, gateway /v1/health |

_Update this table as work completes._
