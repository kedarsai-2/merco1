# Phase 11 — Implementation Roadmap
## Way2News Platform — 26-Week Engineering Plan

---

## 1. Philosophy

**Build vertical slices, not horizontal layers.**

Instead of finishing the entire backend first, build a complete working feature (login → browse → read) end-to-end in each milestone. This surfaces integration bugs early, validates UI assumptions with real data, and keeps the team shipping value continuously.

---

## 2. Team Allocation

| Role | Count | Focus |
|---|---|---|
| Senior Flutter Engineer | 2 | User app, Reporter app |
| Staff Flutter Engineer | 1 | Architecture, CI/CD, performance |
| Backend Engineer | 2 | API, DB, integrations |
| Senior DevOps Engineer | 1 | Infra, CI/CD, monitoring |
| Frontend Engineer | 2 | Admin + Editor dashboards |
| Database Architect | 1 | Schema, migrations, performance |
| AI/ML Engineer | 1 | Ollama prompts, evaluation |
| Product Designer | 1 | Design system, prototyping |
| UX Researcher | 1 | User testing, accessibility |

---

## 3. Milestone Breakdown

### Milestone 0 — Foundation (Week 1-2)

**Goal**: Local dev environment + CI/CD ready

#### Deliverables

| Task | Owner | Details |
|---|---|---|
| Repository setup | DevOps | Git repo, branch strategy, CLAUDE.md |
| Docker Compose | DevOps | Postgres, Redis, OpenSearch, Ollama |
| NestJS scaffold | Backend | App, modules, config, logging |
| Flutter scaffold | Flutter | App, theme, router, shared widgets |
| Admin scaffold | Frontend | Vite, React, Tailwind, router |
| CI pipelines | DevOps | Lint, test, build per app |
| Shared types package | All | TypeScript types shared across backend/frontend |

#### Done When

- `docker-compose up` starts all services
- NestJS app boots on :3000 with /healthz returning 200
- Flutter app shows splash screen with theme applied
- Admin shows login page
- All CI pipelines green on main branch

---

### Milestone 1 — Authentication & User Foundation (Week 3-5)

**Goal**: Users can sign in via OTP and set preferences

#### Backend

```
Auth module:
  POST /auth/otp/send
  POST /auth/otp/verify
  POST /auth/refresh
  POST /auth/logout

Users module:
  GET /users/me
  PUT /users/me/preferences
  GET /users/me/history
```

| Component | Status |
|---|---|
| OTP generation + bcrypt hashing | 🔲 |
| JWT access (15m) + refresh (7d) tokens | 🔲 |
| Device session management | 🔲 |
| RBAC guards (user/reporter/editor/admin) | 🔲 |
| Rate limiter per IP | 🔲 |
| Audit log interceptor | 🔲 |

#### User Mobile

| Screen | Status |
|---|---|
| Onboarding (language, district, interests) | 🔲 |
| OTP login | 🔲 |
| Token refresh flow | 🔲 |
| Profile screen | 🔲 |
| Settings screen | 🔲 |

#### Infrastructure

- Seed data: states, districts, languages, categories
- SQLite migrations for OTPs, users, sessions

---

### Milestone 2 — Articles & Feed (Week 6-9)

**Goal**: Editor publishes articles; user reads infinite feed

#### Backend

```
Articles module:
  POST /articles (reporter)
  GET /articles/:id
  GET /feed
  PUT /articles/:id (reporter)
  POST /articles/:id/views

Categories module:
  GET /categories
  GET /districts

Search module:
  GET /search
  GET /search/suggestions
```

| Component | Status |
|---|---|
| Article state machine (draft → pending → published) | 🔲 |
| OpenSearch article index + sync trigger | 🔲 |
| Feed endpoint with cursor pagination | 🔲 |
| Feed personalization (category + district) | 🔲 |
| Image upload → Cloudflare R2 | 🔲 |
| Article FTS trigger → OpenSearch | 🔲 |

#### User Mobile

| Feature | Status |
|---|---|
| Home feed with infinite scroll | 🔲 |
| Skeleton loading | 🔲 |
| Pull-to-refresh | 🔲 |
| Article detail page | 🔲 |
| Breaking news banner | 🔲 |
| Category tabs (sticky) | 🔲 |
| Offline cache of articles | 🔲 |
| Share to native apps | 🔲 |

#### Backoffice (Admin)

| Feature | Status |
|---|---|
| Article submission list | 🔲 |
| Approve/Reject buttons | 🔲 |
| Basic article preview | 🔲 |

---

### Milestone 3 — AI Integration (Week 10-12)

**Goal**: AI assists reporters and enhances articles

#### Backend

```
AI module:
  POST /ai/grammar
  POST /ai/summary
  POST /ai/tags
  POST /ai/categories
```

| Component | Status |
|---|---|
| Ollama client (HTTP, streaming optional) | 🔲 |
| Grammar check prompt + response parsing | 🔲 |
| Summary generation (≤80 words) | 🔲 |
| Tag extraction (5-10 keywords) | 🔲 |
| Category suggestion with confidence | 🔲 |
| AI result caching (Redis, keyed by article hash) | 🔲 |
| AI-assisted moderation (toxicity score) | 🔲 |

#### Reporter Mobile

| Feature | Status |
|---|---|
| Article creation editor | 🔲 |
| Photo/video upload | 🔲 |
| AI grammar panel (inline suggestions) | 🔲 |
| AI summary display | 🔲 |
| AI tags display | 🔲 |
| Auto-categorization | 🔲 |
| Offline draft support | 🔲 |

#### Admin

| Feature | Status |
|---|---|
| AI quality score in review queue | 🔲 |
| Grammar issues highlighted | 🔲 |

---

### Milestone 4 — Engagement Features (Week 13-15)

**Goal**: Users interact with content

#### Backend

```
Comments module:
  POST /articles/:id/comments
  GET /articles/:id/comments

Bookmarks module:
  POST /articles/:id/bookmarks
  GET /bookmarks
  DELETE /bookmarks/:id

Likes module:
  POST /articles/:id/likes
  DELETE /articles/:id/likes
```

| Component | Status |
|---|---|
| Nested comments (1 level) | 🔲 |
| AI comment moderation (toxicity) | 🔲 |
| Comment threading | 🔲 |
| Bookmark management | 🔲 |
| Like/unlike with optimistic update | 🔲 |
| View tracking (time spent, scroll depth) | 🔲 |

#### User Mobile

| Feature | Status |
|---|---|
| Article detail — comments section | 🔲 |
| Add comment | 🔲 |
| Bookmark article | 🔲 |
| Bookmarks tab | 🔲 |
| Like/share article | 🔲 |
| Native share sheet | 🔲 |
| TTS (on-device) | 🔲 |
| Article translation (AI) | 🔲 |

---

### Milestone 5 — Notifications (Week 16-18)

**Goal**: Real-time notifications delivered reliably

#### Backend

```
Notifications module:
  POST /notifications/subscribe
  GET /notifications
  POST /notifications/:id/read

BullMQ workers:
  notification.processor.ts
```

| Component | Status |
|---|---|
| Notification entity + delivery log | 🔲 |
| Topic subscription system | 🔲 |
| Breaking news broadcast | 🔲 |
| Scheduled notifications (cron) | 🔲 |
| BullMQ queue + retry logic | 🔲 |
| FCM provider (Android) | 🔲 |
| APNs provider (iOS) | 🔲 |
| Read status tracking | 🔲 |
| Notification analytics | 🔲 |

#### User Mobile

| Feature | Status |
|---|---|
| Push notification permission flow | 🔲 |
| Topic subscription UI | 🔲 |
| Notification centre (in-app) | 🔲 |
| Deep link from notification → article | 🔲 |

---

### Milestone 6 — Editor Features (Week 19-21)

**Goal**: Full editorial workflow

#### Backend

| Component | Status |
|---|---|
| Schedule publishing (BullMQ delayed job) | 🔲 |
| Priority publishing | 🔲 |
| Bulk approve/reject | 🔲 |
| Trending override API | 🔲 |
| Image crop processing | 🔲 |

#### Admin Dashboard

| Feature | Status |
|---|---|
| Review queue with filters | 🔲 |
| Article detail with AI panel | 🔲 |
| Approve/schedule/reject actions | 🔲 |
| Image cropper | 🔲 |
| Request changes with comment | 🔲 |
| Analytics dashboard (charts) | 🔲 |
| User management (CRUD) | 🔲 |
| Reporter management (CRUD) | 🔲 |

---

### Milestone 7 — Analytics & Recommendations (Week 22-23)

**Goal**: Data-driven insights

#### Backend

| Component | Status |
|---|---|
| Daily article metrics materialised view | 🔲 |
| Reporter performance view | 🔲 |
| Event schema + ingestion pipeline | 🔲 |
| Realtime counters (Redis) | 🔲 |
| Recommendation engine | 🔲 |
| Recommendation endpoint | 🔲 |

#### Admin

| Feature | Status |
|---|---|
| Daily metrics dashboard | 🔲 |
| Reporter performance table | 🔲 |
| Content analytics (views, engagement) | 🔲 |
| User engagement trends | 🔲 |

---

### Milestone 8 — Polish & Production Readiness (Week 24-26)

**Goal**: Ship to app stores

| Area | Tasks |
|---|---|
| Performance | Image lazy loading, prefetch next page, skeleton morph animation |
| Offline | Full offline mode: saved articles, queued actions, sync on reconnect |
| Accessibility | Screen reader labels, font scaling, high contrast |
| Dark mode | System preference detection, manual toggle |
| Error handling | Network error retry, 401 refresh, offline banner |
| Security | JWT rotation, rate limiting, CORS, input validation, password hashing |
| Observability | Structured logging, health checks, APM traces, error tracking |
| Testing | Unit tests (80% coverage), E2E smoke tests |
| Launch assets | App icons, splash screens, store listings (English + regional) |
| CI/CD | Automated build + deploy to Firebase App Distribution |

---

## 4. Critical Path

```
Milestone 0 (Foundation)
  └── Milestone 1 (Auth) — no dependencies on later milestones
        └── Milestone 2 (Articles + Feed) — needs auth
              ├── Milestone 3 (AI) — needs articles
              ├── Milestone 4 (Engagement) — needs articles + auth
              ├── Milestone 5 (Notifications) — needs articles + auth
              └── Milestone 6 (Editor) — needs articles + auth
                    └── Milestone 7 (Analytics) — needs all data
                          └── Milestone 8 (Polish) — needs everything
```

**Bottleneck**: Milestone 2 (Articles + Feed) — everything downstream depends on it.

**Parallel track**: Admin dashboard UI can be built in parallel once API contracts are defined in Milestone 1.

---

## 5. Key Architectural Decisions — Summary

| Decision | Rationale |
|---|---|
| Modular monolith vs microservices | Lower operational cost, faster dev velocity, clean module boundaries for future extraction |
| Flutter for mobile | Single codebase, excellent performance, rapid iteration |
| NestJS for backend | Enterprise-grade structure, TypeScript, dependency injection, great testability |
| PostgreSQL | ACID guarantees for financial/audit data, JSONB for flexible schemas |
| Redis | Session cache, feed cache, BullMQ broker, realtime counters |
| OpenSearch | Full-text search, geo queries, faceted search — better than Postgres FTS |
| Ollama over OpenAI | No API costs, no data leaving infrastructure, offline-capable, regional language models |
| Cloudflare R2 | S3-compatible, zero egress fees, global CDN |
| BullMQ | Reliable job processing, retry, dead-letter queue, Redis-backed |
| JWT (custom) over Firebase | No vendor lock-in, full control over session lifecycle, RBAC |
| Cursor-based pagination for feed | Prevents skipped items on concurrent inserts |
| Event-driven inter-module | Decouples modules, enables async processing, audit trail |
| Materialised views for analytics | Pre-aggregated data, hourly refresh, fast dashboard queries |

---

## 6. Risk Register

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Ollama latency > 2s | Medium | High | Cache results, fallback to English model, show loading state |
| Feed latency > 500ms | Low | High | Redis cache, cursor pagination, prefetch |
| Push delivery rate < 80% | Medium | Medium | Retry logic, dead-letter queue, SMS fallback |
| Article volume spike (breaking news) | Medium | High | Rate limiting, queue buffering, CDN caching |
| Regional language model quality | Medium | High | Use multilingual  variant, human review gate |
| OpenSearch sync lag | Low | Medium | Trigger-based sync, < 1s latency, fallback to Postgres |

---

*End of Phase 11 — Project Complete*

---

## Document Index

1. [Phase 1 — Product Requirements Document](Phase1_Product_Requirements_Document.md)
2. [Phase 2 — Information Architecture](Phase2_Information_Architecture.md)
3. [Phase 3 — User Flows](Phase3_User_Flows.md)
4. [Phase 4 — UX Wireframes](Phase4_UX_Wireframes.md)
5. [Phase 5 — Design System](Phase5_Design_System.md)
6. [Phase 6 — Flutter Component Tree](Phase6_Flutter_Component_Tree.md)
7. [Phase 7 — Backend Architecture](Phase7_Backend_Architecture.md)
8. [Phase 8 — Database Design](Phase8_Database_Design.md)
9. [Phase 9 — REST APIs](Phase9_REST_APIs.md)
10. [Phase 10 — Folder Structure](Phase10_Folder_Structure.md)
11. [Phase 11 — Implementation Roadmap](Phase11_Implementation_Roadmap.md)

---

*Total documentation: ~600 pages equivalent across 11 phases*

*Generated: 2026-07-06*