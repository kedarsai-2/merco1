# Way2News — Flutter User App & Backend Services Reference

**Last updated:** 2026-07-20  
**Scope:** Complete inventory of `apps/flutter_user` and NestJS microservices behind the API gateway.  
**Status note:** Default production posture is **NEEDS WORK** until store signing and release QA are complete. This document describes what exists in code today.

---

## Table of contents

1. [System overview](#1-system-overview)
2. [Flutter User — architecture](#2-flutter-user--architecture)
3. [Flutter User — UX & design system](#3-flutter-user--ux--design-system)
4. [Flutter User — navigation & screens](#4-flutter-user--navigation--screens)
5. [Flutter User — features](#5-flutter-user--features)
6. [Flutter User — state, auth, data](#6-flutter-user--state-auth-data)
7. [Flutter User — offline, i18n, theme](#7-flutter-user--offline-i18n-theme)
8. [Flutter User — networking & realtime](#8-flutter-user--networking--realtime)
9. [Flutter User — tests](#9-flutter-user--tests)
10. [Backend — topology](#10-backend--topology)
11. [Backend — services & APIs](#11-backend--services--apis)
12. [Backend — auth, data, events](#12-backend--auth-data-events)
13. [Client ↔ API mapping](#13-client--api-mapping)
14. [Gaps & unwired code](#14-gaps--unwired-code)
15. [Local run cheat sheet](#15-local-run-cheat-sheet)

---

## 1. System overview

```
┌─────────────────┐  ┌──────────────────┐  ┌─────────────────┐  ┌────────────────┐
│  flutter_user   │  │ flutter_reporter │  │ admin-dashboard │  │   editor-cms   │
│  (reader app)   │  │                  │  │   Vite :5173    │  │   Vite :5174   │
└────────┬────────┘  └────────┬─────────┘  └────────┬────────┘  └───────┬────────┘
         │                    │                     │                   │
         └────────────────────┴──────────┬──────────┴───────────────────┘
                                         ▼
                              nginx api-gateway :8081
                                         │
         ┌───────────┬───────────┬───────┼───────┬────────────┬────────────┐
         ▼           ▼           ▼       ▼       ▼            ▼            ▼
      auth:3000  user:3001  content:3002 feed:3003 notify:3004 analytics monetization
         │           │           │       │       │            │            │
         └───────────┴───────────┴───────┴───────┴────────────┴────────────┘
                                         ▼
                              PostgreSQL + PostGIS :5433
```

| Layer | Tech |
|-------|------|
| Reader client | Flutter 3.x, Riverpod, go_router |
| Reporter / Admin / Editor | Separate apps (out of deep scope here) |
| API | NestJS 7 microservices + nginx gateway |
| DB | Shared `way2news` PostGIS database |

---

## 2. Flutter User — architecture

**Package:** `apps/flutter_user` · version `1.0.0+1` · SDK `>=3.1.0 <4.0.0`

**Entry:** `lib/main.dart` → `lib/app.dart` `bootstrapApp()`

```
bootstrapApp()
  → WidgetsFlutterBinding
  → sqflite FFI (desktop)
  → initHive()
  → SharedPreferences
  → runApp(ProviderScope → Way2NewsApp)
  → MaterialApp.router (theme + locale + go_router)
```

### Directory layout (`lib/`)

```
lib/
├── main.dart / app.dart
├── l10n/                          # ARB + generated localizations
├── core/
│   ├── caching/                   # Hive init
│   ├── constants/                 # ApiConstants, AppConstants
│   ├── database/                  # sqflite DatabaseService
│   ├── design_system/             # Tokens, components, icons, motion
│   ├── error/                     # Failures, user-facing messages
│   ├── features/
│   │   ├── auth/                  # Domain/data/presentation (OTP, tokens)
│   │   └── content/               # Feed, articles, bookmarks, search repos
│   ├── network/                   # Dio, interceptors, WS, connectivity
│   ├── notification/              # Breaking news, device tokens
│   ├── offline/                   # Offline sync / mode providers
│   ├── router/app_router.dart
│   ├── storage/                   # Secure + SharedPreferences
│   ├── theme/                     # Colors, text styles, ThemeData
│   └── utils/
├── features/                      # UI feature modules (screens)
└── shared/
    ├── models/
    └── widgets/                   # Feed, nav, feedback, article, comments
```

**~145 Dart files** under `lib/`.

### Architectural style

| Concern | Choice |
|---------|--------|
| State | **Riverpod** (`StateNotifierProvider`, `Provider`, families) |
| Navigation | **go_router** + `StatefulShellRoute.indexedStack` |
| HTTP | **Dio** + custom interceptors |
| Models | Freezed / json_serializable where generated |
| Local data | Hive + sqflite + SharedPreferences + FlutterSecureStorage |
| Errors | `Failure` → `userMessage` (no raw Dio leaks in UI) |

---

## 3. Flutter User — UX & design system

The reader UX is modeled on Way2News production: **immersive full-screen stories**, brand red / interactive blue / yellow badges, and a clean bottom nav.

### Brand & color (`lib/core/theme/app_colors.dart`)

| Token | Hex | Usage |
|-------|-----|--------|
| `brand` | `#E53935` | Primary brand red |
| `brandHover` | `#B71C1C` | Pressed brand |
| `brandBlue` | `#2196F3` | Selected nav, toggles, interactive controls |
| `highlightYellow` | `#FFC107` | Unread / alert badges |
| `danger` | `#FF1744` | Breaking-news banner |
| `error` | `#B3261E` | Destructive actions (distinct from brand) |
| Surfaces light | `#FAFAFA` / `#FFFFFF` | Background / raised |
| Surfaces dark | `#000000` / `#0A0A0A` | True-black dark mode |

Also: semantic success/warning/info, category color map via `categoryColor(slug)`.

### Typography (`app_text_styles.dart`)

| Family | Role |
|--------|------|
| **DM Sans** | UI / headlines / body |
| **JetBrains Mono** | Monospace / codes |

Styles: hero, feed headline, section headline, body L/M/S, caption, label, overline, badge, mono.  
`regionalBody` adds +1sp for Telugu/Kannada (`te` / `kn`).

> Note: `pubspec.yaml` does not declare a `fonts:` section; families are referenced in code (device/fallback fonts apply if assets are not bundled).

### Spacing, radius, touch, motion (`design_tokens.dart`)

| System | Values |
|--------|--------|
| **Spacing** | 2 → 96 (`xxs` … `colossal`); `pagePadding` = 16h / 20v |
| **Radius** | button 8, card 12, input 12, sheet/dialog 24 |
| **Touch** | min 44, button/input 48, bottom nav item 56 |
| **Elevation** | 0 → 16 |
| **Durations** | fast / base / slow (see `AppDurations`) |

### Design system components (`lib/core/design_system/components/`)

| Component | Purpose |
|-----------|---------|
| `AppButton` | Primary / secondary / text / destructive |
| `AppTextField` | Form inputs |
| `AppCard` | Elevated surfaces |
| `AppChip` | Filters / categories |
| `AppDialog` / `AppBottomSheet` | Modals |
| `AppImage` | Network/image wrapper |
| `AppSkeleton` | Shimmer loading |
| `AppSnackbar` | Toasts |
| `SliverScaffoldPage` | Scroll scaffolds |

**Icons:** `app_icons.dart` — semantic Material outlined/filled pairs.

**Motion:** `app_motion.dart` / `animations.dart` — respect `MediaQuery.disableAnimations`; fade-in, scale-tap, page transitions (`slideUp`, `fade`).

### Feedback patterns (`shared/widgets/feedback/`)

| Pattern | Widget |
|---------|--------|
| Empty | `AppEmptyState` (+ presets: bookmarks, search, notifications, feed, comments) |
| Error | `AppErrorView`, `AppNetworkErrorView`, `AppErrorBanner` |
| Loading | `AppLoadingView` (optional skeleton), `AppLoadingOverlay`, `AppRefreshIndicator` |

### Signature UX patterns

| Pattern | Behavior | Where |
|---------|----------|--------|
| **Immersive page-turn feed** | Vertical full-screen `PageView` of complete stories (no drill-down required) | `PageTurnFeed` + `FullStoryPage` |
| **Header auto-hide** | Tap handle → header shows ~3s then hides; expands image when collapsed | `HomePage` |
| **News / Saved tabs** | In-header switch between live feed and read-later | `HomePage` `_HomeAppBar` |
| **Breaking news banner** | Overlay on home; WS-driven when enabled | `BreakingNewsBanner` |
| **Trending banner** | Slide-in headline; auto-dismiss ~30s | `TrendingBanner` |
| **Bottom navigation** | 5 tabs; brand-blue selected; yellow unread on Alerts | `AppBottomNav` |
| **Guest-first** | Browse published feed without login; gated features prompt sign-in | Auth redirects + Profile/Alerts |
| **Guest share stub** | In-feed share may snackbar “link copied”; full `Share.share` lives on unrouted `StoryDetailPage` | Feed vs article detail |

### Bottom navigation destinations

| Index | Label | Route | Icons |
|-------|-------|-------|-------|
| 0 | Home | `/home` | `home_outlined` / `home_rounded` |
| 1 | Search | `/search` | `search_outlined` / `search_rounded` |
| 2 | Alerts | `/notifications` | `notifications_*` + yellow badge |
| 3 | Saved | `/bookmarks` | `bookmark_*` |
| 4 | Profile | `/profile` | `person_*` |

Selected indicator uses **brand blue**, not brand red.

---

## 4. Flutter User — navigation & screens

**Router:** `lib/core/router/app_router.dart` · `appRouterProvider`

### Redirect rules

1. Auth **uninitialized** → stay on `/` (splash) only  
2. Onboarding incomplete → force `/language`  
3. Unauthenticated: allow `/login`, `/otp`; guest may use `/home` and most shell routes  
4. Authenticated visiting `/`, `/language`, or `/login` → `/home`

Refresh listenable: auth state + preferences changes.

### Route table

| Path | Screen | Notes |
|------|--------|-------|
| `/` | `SplashPage` | Brand splash → language or home |
| `/language` | `LanguageSelectionPage` | Completes onboarding → `/home` (skips district/interests in current flow) |
| `/district` | `DistrictSelectionPage` | Present; not forced by current language page |
| `/interests` | `InterestsSelectionPage` | Present; optional step |
| `/notifications` | Dual registration | Onboarding permissions page **and** shell Alerts page share path name — shell branch is the in-app alerts list |
| `/login` | `LoginPage` | Email OTP + Continue as guest |
| `/otp` | `OtpPage` | Query/extra email; missing email → login |
| `/home` | `HomePage` | Shell; optional `?articleId=` |
| `/search` | `SearchPage` | Shell |
| `/bookmarks` | `BookmarksPage` | Shell |
| `/profile` | `ProfilePage` | Shell |
| `/article/:id` | Redirects into `HomePage(initialArticleId)` | Deep link into page-turn |
| `/category/:id` | `CategoryFeedPage` | Category listing |
| `/comments/:articleId` | `CommentsPage` | Thread UI |
| `/history` | `ReadingHistoryPage` | Auth preferred |
| `/settings` | `SettingsPage` | Toggles + clear cache |
| `/appearance` | `AppearancePage` | System / Light / Dark |
| `/language-settings` | `LanguageSettingsPage` | Locale picker |
| `/privacy` | `PrivacyPage` | Static policy copy |
| `/about` | `AboutPage` | Version / about |

**Shell:** `ScaffoldWithNav` + indexed stack (keeps tab state).

---

## 5. Flutter User — features

### Wired (reachable via router / shell)

| Feature | Pages / widgets | UX summary |
|---------|-----------------|------------|
| **Splash** | `splash_page.dart` | Fade/scale brand intro |
| **Onboarding** | language, district, interests, notification permissions | Language is the required gate |
| **Auth** | login, otp | Email → 6-digit OTP; guest bypass |
| **Home / Feed** | home, page-turn, full story, news card | Immersive vertical stories |
| **Category** | category_feed_page | Filtered feed |
| **Search** | search + input/filters/history/results/trending | Debounced query + filters |
| **Bookmarks** | bookmarks_page + home Saved tab | Local + API sync when authed |
| **Alerts** | notifications_page | Guest CTA to sign in; list when authed |
| **Profile** | profile, reading history | Guest vs signed-in header/stats |
| **Settings** | settings, appearance, language, privacy, about | Dark mode, toggles, cache |
| **Comments** | comments_page + comment widgets | Empty “start conversation” CTA |

### Present on disk but **not** routed (dead / future UI)

| Module | Path | Notes |
|--------|------|-------|
| Story detail | `features/article/pages/story_detail_page.dart` | Uses `share_plus`; deep links use home feed instead |
| Ads | `features/ads/` | Banner / interstitial / native widgets |
| Gamification | `features/gamification/` | Streaks, points, achievements, leaderboard |
| Polls | `features/polls/` | Poll card / page |
| Sports | `features/sports/` | Cricket scores / scorecard |

---

## 6. Flutter User — state, auth, data

### Key Riverpod providers

| Provider | Responsibility |
|----------|----------------|
| `authStateProvider` | Bootstrap, OTP, logout, onboarding prefs write |
| `feedProvider` / `FeedNotifier` | Load / refresh / loadMore / category / prefetch |
| `searchProvider` | Query + results |
| `bookmarkedIdsProvider` | Toggle bookmark set |
| `bookmarksListProvider` | Saved article list |
| `commentsProvider(articleId)` | Load / post comments |
| `notificationsProvider` | Alert list |
| `articleDetailProvider` | Detail + like/bookmark |
| `themeModeProvider` | Light / dark / system |
| `breakingNewsServiceProvider` | WS queue |
| `offlineModeProvider` / sync managers | Offline behavior |
| `dioProvider` | HTTP client |
| `tokenStorageProvider` | Access/refresh tokens |

### Auth flow

```
LoginPage (email)
  → POST /v1/auth/otp/send
  → OtpPage
  → POST /v1/auth/otp/verify
  → save tokens (secure storage)
  → GET /v1/users/me
  → optional device token register
  → /home
```

| Mode | Behavior |
|------|----------|
| **Guest** | No token; public published articles feed |
| **Authenticated** | Personalized `/v1/feed?userId=` + bookmarks/history/comments |
| **Token refresh** | Dio 401 → `POST /v1/auth/refresh` (queued) |
| **Logout** | Best-effort API logout + clear local tokens |
| **Integration tests** | `INTEGRATION_TEST_MODE` → in-memory token store |

### Content data path

```
UI → FeedNotifier / SearchNotifier
   → ContentRepository
      → FallbackContentRepository(ApiContentRepository, LocalContentRepository)
```

Guest: content-service public articles.  
Auth: feed-service personalized feed.

---

## 7. Flutter User — offline, i18n, theme

### Offline & storage

| Store | Use |
|-------|-----|
| **Hive** | `auth_box`, `articles_box`, `cache_box`, `preferences_box`; TTL cache reads |
| **sqflite** (`way2news.db`) | articles, bookmarks, search_history, reading_history |
| **SharedPreferences** | theme, language, onboarding, interests, UI toggles |
| **FlutterSecureStorage** | JWT access/refresh (memory store in IT mode only) |
| **connectivity_plus** | Online/offline streams |

Cache TTLs (`AppConstants`): articles 30m, feed 10m, region 24h.

### Localization

| Item | Detail |
|------|--------|
| Declared locales | en, hi, ta, te, bn, mr, kn, ml (`AppL10n`) |
| ARB files present | **en, hi, te** only |
| Wiring | `MaterialApp.router` locale from preferences |
| Generate | `flutter: generate: true` |

Incomplete locales fall back via Flutter’s localization delegates (English base).

### Theme

| Mode | Builder |
|------|---------|
| Light | `buildLightTheme()` |
| Dark | `buildDarkTheme()` (true black; dark brand `#FF5C5C`) |
| User control | Appearance page `SegmentedButton<ThemeMode>` |

---

## 8. Flutter User — networking & realtime

### API base URL (`ApiConstants`)

| Mode | URL |
|------|-----|
| `--dart-define=API_BASE_URL=...` | Override |
| Debug default | `http://localhost:8081/v1` |
| Production default | `https://api.way2news.com/v1` |
| Staging const | `https://staging-api.way2news.com/v1` |

### Dio stack

- Timeouts: 30s  
- Interceptors: Auth bearer, refresh-on-401, retry (max 3), PrettyDioLogger (debug)

### Realtime & push

| Feature | Gate | Behavior |
|---------|------|----------|
| Breaking news WS | `REALTIME_WS_ENABLED=true` | Connect with JWT; `breaking_news` events; queue ≤10; 30s auto-dismiss |
| Device tokens | `PUSH_TOKEN` dart-define | `POST /users/me/device-tokens` |
| In-app notifications | REST | `notificationsProvider` |

---

## 9. Flutter User — tests

| Layer | Location |
|-------|----------|
| Unit | `test/unit/` (auth, feed, content, error, network) |
| Widget | `test/widget/` |
| Golden | `test/golden/` |
| Provider | `test/providers/` |
| Integration (device) | `integration_test/` + groups (auth, API contracts, feed, profile) |
| Playwright e2e | `e2e/flutter-user.spec.ts` |

**Known green baselines (as of prior hardening):**

- `npm run test:flutter-user:integration` → 37/37 (macOS)  
- Backend `TEARDOWN=Y npm run test:integration` → 91/91  

---

## 10. Backend — topology

**Compose:** `docker-compose.prod.yml`  
**Gateway config:** `deployments/docker/nginx-api-gateway.conf`

| Service | Host port | Role |
|---------|-----------|------|
| postgres (PostGIS 16) | 5433 → 5432 | Shared DB `way2news` |
| auth-service | 3000 | Admin / service JWT issuer |
| user-service | 3001 | OTP, users, bookmarks, history, device tokens |
| content-service | 3002 | Articles, search, comments, media, assignments |
| feed-service | 3003 | Personalized feed + read marks |
| notification-service | 3004 | Notifications + WebSocket |
| analytics-service | 3005 | Dashboard + event ingest |
| monetization-service | 3006 | Plans, subscriptions, payments |
| api-gateway (nginx) | **8081** → 8080 | Path-based reverse proxy |

**Not in prod compose:** Redis, Kafka (optional via env / `docker-compose.kafka-test.yml`).

### Gateway path map

| Path | Upstream |
|------|----------|
| `GET /v1/health` | Static `ok` |
| `/v1/auth/token` | auth-service |
| `/v1/auth/*` | user-service (OTP, refresh, logout) |
| `/v1/users/*` | user-service |
| `/v1/articles`, `/categories`, `/districts`, `/search`, `/media`, `/assignments` | content-service |
| `/v1/feed` | feed-service |
| `/v1/notifications`, `/v1/ws` | notification-service |
| `/v1/analytics` | analytics-service |
| `/v1/plans`, `/subscriptions`, `/payments` | monetization-service |

CORS (`CORS_ORIGIN` in compose): includes Vite ports **5173–5175**, Flutter web **5050**, and other local origins. Credentials enabled on Nest apps.

---

## 11. Backend — services & APIs

### auth-service (:3000)

- `POST /v1/auth/token` — `password` → `admin`; `client_credentials` → `service`; `refresh_token`
- `POST /v1/auth/introspect`
- `GET /v1/.well-known/jwks.json`
- No Postgres (in-memory refresh for service tokens)

### user-service (:3001)

| Area | Endpoints |
|------|-----------|
| OTP | `POST /v1/auth/otp/send`, `/verify`, `/refresh`, `/logout` |
| Profile | `GET|PATCH /v1/users/me`, preferences |
| History | `GET|POST /v1/users/me/history` |
| Bookmarks | `GET|POST /v1/users/me/bookmarks`, `DELETE .../:articleId` |
| Push | device-tokens register/unregister |
| Health | `GET /health` (no `v1` prefix) |

**OTP test mode:** emails `*@integration.way2news.test` + `OTP_TEST_MODE` → fixed code `123456` (default).

### content-service (:3002)

| Area | Endpoints |
|------|-----------|
| Articles | CRUD-ish; public list/detail (published for anon); publish; submit-review |
| Comments | `GET|POST /v1/articles/:id/comments` |
| Search | `/v1/search`, `/suggestions` |
| Taxonomy | `/v1/categories`, `/v1/districts` (hardcoded lists) |
| Media | presign / upload / confirm |
| Assignments | reporter assignment workflow |

Publish can notify notification-service via internal HTTP event.

### feed-service (:3003)

- `GET /v1/feed?userId=&limit=`
- `POST /v1/feed/read`

### notification-service (:3004)

- `GET|POST /v1/notifications`
- `POST /v1/events/article-published` (internal secret)
- WebSocket `/v1/ws?token=`

### analytics-service (:3005)

- Dashboard (roles `analyst|admin`)
- Service event ingest endpoints
- Optional Kafka consumer when `KAFKA_ENABLED=true`

### monetization-service (:3006)

- `GET /v1/plans`
- Subscriptions create/list/cancel
- Payments (service/admin)

---

## 12. Backend — auth, data, events

### JWT model

| Issuer | Audience / claims |
|--------|-------------------|
| user-service OTP | `sub` = user UUID, `roles[]`, HS256, ~15m access |
| auth-service | admin / service grants |

Validated with shared `JWT_SECRET`, issuer `way2news-auth`, audience `way2news-api`.

### Role assignment (OTP)

| Rule | Roles |
|------|-------|
| `EDITOR_EMAIL_ALLOWLIST` | `user`, `editor` |
| `REPORTER_EMAIL_SUFFIX` | `user`, `reporter` |
| Default | `user` |

RBAC via `@Roles` + guards on content publish, feed, etc.

### Database

Single PostGIS DB; per-service SQL under `services/*/migrations/`.  
Prod compose typically sets `*_AUTO_MIGRATE=false`.

| Service | Notable tables |
|---------|----------------|
| user | users, sessions, otps, bookmarks, push tokens, article_reads |
| content | articles, comments, media, assignments |
| feed | user_feeds, feed_preferences, feed_reads |
| notification | notifications, preferences |
| analytics | metrics / events tables |
| monetization | plans, subscriptions, payments |

### Events

| Path | Prod status |
|------|-------------|
| HTTP internal article-published | Used |
| Kafka publishers/consumers | Optional / off by default |
| Redis rate limits | Optional; in-memory fallback |
| WebSocket breaking news | Available via gateway `/v1/ws` |

### Integration tests

`tests/integration/` — OTP auth, articles/RBAC, comments, bookmarks, feed (Jest + Docker).

---

## 13. Client ↔ API mapping

| Flutter capability | Primary APIs |
|--------------------|--------------|
| Guest feed | `GET /v1/articles?status=published` |
| Auth feed | `GET /v1/feed?userId=` |
| Categories | `GET /v1/categories` |
| Search | `GET /v1/search?q=` |
| OTP login | `POST /v1/auth/otp/send`, `/verify` |
| Session | `POST /v1/auth/refresh`, `/logout` |
| Me / history | `/v1/users/me`, `/users/me/history` |
| Bookmarks | `/v1/users/me/bookmarks` |
| Comments | `/v1/articles/:id/comments` |
| Notifications | `/v1/notifications` |
| Breaking news | WS `/v1/ws` (when enabled) |
| Device tokens | `/v1/users/me/device-tokens` |

---

## 14. Gaps & unwired code

Documented honestly for planning (not a claim of production readiness):

| Area | Gap |
|------|-----|
| Store release | Android/iOS signing keys & store upload not in repo |
| Firebase Messaging SDK | Optional `PUSH_TOKEN` dart-define instead of full FCM SDK |
| OTP in real prod | Email provider env; `OTP_TEST_MODE` must be off in true production |
| L10n | 8 locales declared; only 3 ARB files |
| Fonts | Design fonts named but not declared in `pubspec` assets |
| Unrouted features | Ads, gamification, polls, sports, story detail page |
| Share | Full `share_plus` on unrouted detail; feed uses lighter copy UX |
| Onboarding | Language completes onboarding and jumps home (district/interests optional) |
| `@way2news/shared` | Library exists; services mostly use copied `common/` code |
| Kafka / Redis | Code present; not in default prod compose |
| Host port conflicts | Local tools (e.g. Cursor) may bind `127.0.0.1:8081` and shadow Docker gateway |

---

## 15. Local run cheat sheet

```bash
# Backend stack
docker compose -f docker-compose.prod.yml up -d
# Gateway: http://localhost:8081/v1/health

# Seed demo articles
bash scripts/seed-flutter-user-e2e.sh

# Flutter user — macOS
cd apps/flutter_user
flutter run -d macos --dart-define=API_BASE_URL=http://localhost:8081/v1

# Flutter user — web (CORS includes :5050)
flutter run -d web-server --web-hostname 127.0.0.1 --web-port 5050 \
  --dart-define=API_BASE_URL=http://localhost:8081/v1

# Integration suites
TEARDOWN=Y npm run test:integration
npm run test:flutter-user:integration
```

**Test OTP:** `*@integration.way2news.test` / code `123456` (when test mode enabled).

---

## Related docs

| Doc | Purpose |
|-----|---------|
| `docs/PRODUCTION_HANDOFF.md` | Hardening checklist & agent assignment |
| `docs/CLAUDE_PRODUCTION_BRIEF.md` | Production-ready execution brief |
| `apps/flutter_user/PRODUCTION_READINESS.md` | User app release checklist |
| `docs/Phase11_Implementation_Roadmap.md` | Multi-week delivery plan |
| `deployments/docker/README.md` | Gateway / Docker notes |

---

*Generated from repository source as of 2026-07-20. Prefer verifying live endpoints and tests before treating any item as production-certified.*
