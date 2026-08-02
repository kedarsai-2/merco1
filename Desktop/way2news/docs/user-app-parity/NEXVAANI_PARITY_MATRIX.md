# NexVaani Parity Matrix

Status of every one of the 32 Way2News reader capabilities in NexVaani, as of
2026-08-01. Reflects the state **after** the hyperlocal + content-vertical work
implemented in this session (see `FINAL_PARITY_VERIFICATION.md`).

Legend — Status: `IMPLEMENTED` | `PARTIAL` | `MISSING` | `NOT_APPLICABLE` | `BLOCKED_BY_PROVIDER`.
Severity: `BLOCKER` | `HIGH` | `MEDIUM` | `LOW` | `—`.

Paths are relative to repo root `/Users/saichaitanya/Desktop/way2news`.

---

## 1. Short summarized news cards — IMPLEMENTED
- UI entry point: Home feed (each page of the vertical reader).
- Flutter: `apps/flutter_user/lib/shared/widgets/feed/full_story_page.dart`, `.../feed/page_turn_feed.dart`, `apps/flutter_user/lib/shared/models/article_preview.dart`.
- Backend: `services/feed-service/src/modules/feed/feed.repository.ts` (returns title/excerpt/region/category).
- API: `GET /feed`, `GET /feed/trending`, `GET /feed/breaking`.
- DB: `articles`.
- Auth: public (guest) + JWT (personalized).
- Persistence: server-side.
- Offline: SQLite cache via `FallbackContentRepository`.
- Tests: `services/feed-service/src/modules/feed/feed.repository.spec.ts` (pass).
- Gap: none. Severity: —.

## 2. Vertical flip reading — IMPLEMENTED
- UI: Home feed.
- Flutter: `apps/flutter_user/lib/shared/widgets/feed/page_turn_feed.dart`, `.../page_turn_transformer.dart` (vertical `PageView`, custom physics).
- Backend: feed as above.
- API: `GET /feed`.
- DB: `articles`.
- Auth: public + JWT.
- Persistence: reading position now persisted (see item 30).
- Offline: cached feed.
- Tests: widget tests under `apps/flutter_user/test/`.
- Gap: none. Severity: —.

## 3. Language selection — IMPLEMENTED
- UI: Onboarding step 1 + Settings → Language.
- Flutter: `apps/flutter_user/lib/features/onboarding/pages/language_selection_page.dart`, `apps/flutter_user/lib/features/settings/pages/language_settings_page.dart`.
- Backend: language flows into feed filtering via `regions.language_code`.
- API: `GET /feed?languages=`.
- DB: `regions.language_code`; device pref in SharedPreferences.
- Auth: none for local pref; JWT for backend sync.
- Persistence: SharedPreferences + backend via `personalization_sync_service.dart`.
- Offline: pref is local, always available.
- Tests: onboarding widget tests.
- Gap: none. Severity: —.

## 4. State selection — PARTIAL
- UI: derived from district today; no standalone state picker in onboarding.
- Flutter: state stored in `PreferencesStorage.state` (defaults to "Andhra Pradesh" from district).
- Backend: `GET /feed?state=` matches `regions.state_province`; `GET /states` lists states.
- API: `GET /feed?state=`, `GET /states`.
- DB: `regions.state_province`.
- Auth: public.
- Persistence: SharedPreferences (`state` key).
- Offline: local pref.
- Tests: `feed.repository.spec.ts` covers `state` filter (pass).
- Gap: no dedicated multi-state onboarding step — state is inferred from the (AP-only) district list. Backend fully supports it.
- Severity: LOW. Action: add a state picker before district when a second state's regions are seeded.

## 5. District selection — IMPLEMENTED
- UI: Onboarding step 2 + Settings → District.
- Flutter: `apps/flutter_user/lib/features/onboarding/pages/district_selection_page.dart`, `apps/flutter_user/lib/features/settings/pages/district_settings_page.dart`.
- Backend: `GET /districts` (regions), feed `district` filter on `regions.city`.
- API: `GET /districts`, `GET /feed?district=`.
- DB: `regions`.
- Auth: public.
- Persistence: SharedPreferences + backend sync.
- Offline: local pref.
- Tests: onboarding widget tests; regions repo spec.
- Gap: onboarding district list is hardcoded (AP districts) rather than from `GET /districts`. Feed filtering works. Severity: LOW.

## 6. Mandal / taluk selection — IMPLEMENTED (this session)
- UI: Onboarding → Mandal step (after District) + Settings → Location.
- Flutter: `apps/flutter_user/lib/features/onboarding/pages/mandal_selection_page.dart`, provider `apps/flutter_user/lib/features/location/presentation/providers/hyperlocal_providers.dart`.
- Backend: `services/content-service/src/modules/mandals/*`.
- API: `GET /mandals?districtId=`.
- DB: `mandals` (FK → `regions.id` as district).
- Auth: public read; pref write via user-service JWT.
- Persistence: `mandalId` in SharedPreferences + `users.mandal_id`.
- Offline: mandal list cached in SharedPreferences.
- Tests: `services/content-service/src/modules/mandals/mandals.repository.spec.ts`.
- Gap: none functional. Requires operator to seed `mandals` rows. Severity: —.

## 7. Village / hyperlocal selection — IMPLEMENTED (this session)
- UI: Onboarding → Locality step (optional, skippable) + Settings → Location.
- Flutter: `apps/flutter_user/lib/features/onboarding/pages/locality_selection_page.dart`.
- Backend: `services/content-service/src/modules/localities/*`.
- API: `GET /localities?mandalId=`.
- DB: `localities` (FK → `mandals.id`).
- Auth: public read; pref write via JWT.
- Persistence: `localityId` in SharedPreferences + `users.locality_id`.
- Offline: cached.
- Tests: `services/content-service/src/modules/localities/localities.repository.spec.ts`.
- Gap: optional level; requires seeded data. Severity: —.

## 8. Personalized recommendations — IMPLEMENTED
- UI: Home ("All") feed for authenticated users.
- Flutter: `apps/flutter_user/lib/core/features/content/presentation/providers/content_providers.dart` (`_fetchPersonalizedFeed`).
- Backend: `services/feed-service/src/modules/feed/feed.service.ts`, `.../feed.repository.ts` (recency-decayed score + language/interest/location filters).
- API: `GET /feed` (JWT).
- DB: `articles`, `regions`, `categories`, `article_reactions`, `hidden_articles`.
- Auth: JWT.
- Persistence: server ranking; device prefs feed the filters.
- Offline: cached last feed.
- Tests: `feed.service.spec.ts`, `feed.repository.spec.ts` (pass).
- Gap: mandal/locality signals now added to filter chain this session. Severity: —.

## 9. Category feeds — IMPLEMENTED
- UI: category strip on Home + `/category/:id`.
- Flutter: `apps/flutter_user/lib/features/content/.../category_feed_page.dart` (router `/category/:id`).
- Backend: `GET /feed?feedType=category&categoryId=`, `GET /categories`.
- DB: `categories`, `articles`.
- Auth: public.
- Tests: repo spec covers category filter (pass).
- Gap: none. Severity: —.

## 10. Breaking-news feed + alerts — IMPLEMENTED
- UI: breaking band on Home + push notifications.
- Flutter: breaking headline in `FeedState`; notifications feature.
- Backend: `GET /feed/breaking`; notification-service push.
- DB: `articles.breaking`, notification tables.
- Auth: public feed; JWT inbox.
- Tests: repo spec (breaking), notification specs.
- Gap: none. Severity: —.

## 11. Trending stories — IMPLEMENTED
- API: `GET /feed/trending` (engagement-decayed score).
- Backend: `feed.repository.ts trendingScoreExpression`.
- DB: `articles` counts.
- Tests: repo spec (pass).
- Gap: none. Severity: —.

## 12. Local and state news — IMPLEMENTED
- API: `GET /feed?district=` / `?state=` / `?regionId=`; now also `?mandalId=` / `?localityId=`.
- Backend: feed repo region joins.
- DB: `regions`, `articles`, plus `articles.mandal_id`/`locality_id` (this session).
- Gap: none. Severity: —.

## 13. Video & viral-video feeds — IMPLEMENTED
- API: `GET /feed?feedType=video` (articles with a ready video asset).
- Backend: repo `feedType='video'` branch; `media_assets`.
- DB: `media_assets`.
- Tests: repo spec (video) (pass).
- Gap: none. Severity: —.

## 14. Search + search history — IMPLEMENTED
- UI: `/search`.
- Flutter: `apps/flutter_user/lib/features/search/*`.
- Backend: `services/content-service/src/modules/search/*` (Postgres FTS, suggestions).
- API: `GET /search`, suggestions endpoints.
- DB: `articles` FTS index; history stored locally.
- Auth: public.
- Gap: none. Severity: —.

## 15. Bookmarks — IMPLEMENTED
- UI: bookmark toggle + `/bookmarks`.
- Flutter: `apps/flutter_user/.../data/bookmarks_repository_impl.dart`.
- Backend: user-service saves (`article_saves`).
- API: user-service bookmark endpoints.
- DB: `article_saves` + SQLite offline mirror.
- Auth: JWT (guest uses local).
- Gap: none. Severity: —.

## 16. Offline reading — IMPLEMENTED
- Flutter: `LocalContentRepository`, `FallbackContentRepository`, SQLite `database_service.dart`.
- Persistence: saved + recently viewed cached.
- Offline: full read of cached bodies.
- Gap: none. Severity: —.

## 17. Sharing — IMPLEMENTED
- Flutter: `share_plus` in `page_turn_feed.dart`; share recorded via `POST /articles/:id/shares`.
- Gap: none. Severity: —.

## 18. Dark mode — IMPLEMENTED
- Flutter: `apps/flutter_user/lib/core/theme/app_theme.dart`, `app_colors.dart`, `theme_provider.dart`; `ThemeMode.system` default.
- Gap: none. Severity: —.

## 19. Polls + persistent voting — IMPLEMENTED
- Flutter: `apps/flutter_user/lib/features/polls/*`.
- Backend: `services/content-service/src/modules/polls/*`.
- DB: poll tables; vote persisted per user.
- Gap: none. Severity: —.

## 20. Citizen story submission — PARTIAL
- UI: not present in `flutter_user`. A full reporter app exists at `apps/flutter_reporter`, and backend `assignments`/article submission exists in content-service.
- Flutter (reader): MISSING entry point.
- Backend: `services/content-service/src/modules/assignments/*`, `articles.controller.ts` `POST /articles` + submit-review flow.
- API: `POST /articles`, `POST /articles/:id/submit-review`.
- DB: `articles`, `assignments`.
- Auth: JWT (reporter role).
- Gap: no lightweight "submit a tip/story" surface inside the reader app; the capability lives only in the separate reporter app.
- Severity: MEDIUM. Action: add a minimal citizen-submission entry (title + text + optional photo → `POST /articles` as draft) in the reader profile.

## 21. Jobs & government-exam alerts — IMPLEMENTED (this session)
- UI: Home → Jobs tab / `/jobs`.
- Flutter: `apps/flutter_user/lib/features/jobs/*`.
- Backend: `services/content-service/src/modules/jobs/*`.
- API: `GET /jobs?category=&stateId=&page=`, `GET /jobs/:id`.
- DB: `jobs` (auto-expire by `apply_end_date`).
- Auth: public read.
- Persistence: server; bookmarks reuse local system.
- Offline: last list cached.
- Tests: `services/content-service/src/modules/jobs/jobs.repository.spec.ts`.
- Gap: needs operator-seeded jobs. Severity: —.

## 22. Daily horoscope / astrology — IMPLEMENTED (this session)
- UI: `/horoscope`.
- Flutter: `apps/flutter_user/lib/features/horoscope/*` (zodiac selector, daily card, disclaimer).
- Backend: horoscope delivered through the articles system — `horoscope` category + `articles.zodiac_sign`.
- API: `GET /articles?categorySlug=horoscope&zodiacSign=`.
- DB: `articles.zodiac_sign`; `categories` (horoscope).
- Auth: public.
- Persistence: selected sign in SharedPreferences + user pref.
- Offline: last-fetched reading cached.
- Tests: articles query dto spec.
- Gap: content authored via CMS (no fabricated predictions in code). Severity: —.

## 23. Live cricket scores — BLOCKED_BY_PROVIDER
- UI: `/cricket` (existing sports UI, now API-driven).
- Flutter: `apps/flutter_user/lib/features/sports/*` — hardcoded data removed, now calls the backend.
- Backend: `services/content-service/src/modules/cricket/*` — provider abstraction (`cricket.interface.ts`) + `mock-cricket.provider.ts` returning clearly labelled SAMPLE data.
- API: `GET /cricket/matches?status=`, `GET /cricket/matches/:id`.
- DB: none (provider-fronted).
- Auth: public.
- Offline: last response cached.
- Tests: `services/content-service/src/modules/cricket/cricket.service.spec.ts`.
- Gap: real live scores require a licensed sports-data provider. Structure is production-ready; only the provider binding is pending.
- Severity: MEDIUM. Action: sign a licensed feed, implement a real `CricketProvider`, swap the DI binding.

## 24. Daily digital magazines — IMPLEMENTED (this session)
- UI: `/magazines` (shelf) + edition table-of-contents.
- Flutter: `apps/flutter_user/lib/features/magazines/*`.
- Backend: `services/content-service/src/modules/magazines/*`.
- API: `GET /magazines`, `GET /magazines/:slug`, `GET /magazines/:slug/:editionId`.
- DB: `magazine_editions`, `magazine_articles`.
- Auth: public read (published only).
- Persistence: server.
- Offline: last shelf cached.
- Tests: `services/content-service/src/modules/magazines/magazines.repository.spec.ts`.
- Gap: needs operator-published editions. Severity: —.

## 25. Buzz / entertainment — IMPLEMENTED (this session)
- UI: `/buzz` + Home tab.
- Flutter: `apps/flutter_user/lib/features/buzz/*` (image-forward card, "Entertainment" label).
- Backend: existing category system — `buzz` category.
- API: `GET /feed?feedType=category&categoryId=<buzz>` (via categorySlug resolution).
- DB: `categories` (buzz), `articles`.
- Auth: public.
- Gap: needs `buzz` category seeded/tagged. Severity: —.

## 26. Downloadable status media — NOT_APPLICABLE
- Rationale: NexVaani does not own or license user-shareable status media. A downloader would require per-asset content licensing, moderation infrastructure, attribution tracking, and legal review; copyright/IP risk is disproportionate to user value. No implementation.
- Severity: — (explicitly out of scope).

## 27. Exclusive interview discovery — PARTIAL
- UI: reachable as a category feed today (no dedicated surface).
- Backend: category system supports an `interviews` category; article `featured` flag exists.
- API: `GET /feed?feedType=category` with an interviews category.
- DB: `categories`, `articles.featured`.
- Gap: no branded "Exclusives/Interviews" destination or curation. Severity: LOW. Action: add a curated interviews category tile (reuses magazines/category patterns).

## 28. Notification inbox + unread + deep links — IMPLEMENTED
- UI: `/notifications`.
- Flutter: `apps/flutter_user/lib/features/notifications/*`.
- Backend: `services/notification-service/*`.
- API: notification list, unread count, mark-read.
- DB: notification tables.
- Auth: JWT.
- Deep links: notification tap routes to `/article/:id` etc.
- Gap: none. Severity: —.

## 29. Feed-interest & location preference management — IMPLEMENTED
- UI: Settings → Language / District / Interests, plus new Location (mandal/locality) settings this session.
- Flutter: `apps/flutter_user/lib/features/settings/pages/*`.
- Backend: user-service preferences.
- API: user-service preference update (now accepts `mandalId`/`localityId`).
- DB: `users` (+ `mandal_id`, `locality_id` this session).
- Auth: JWT.
- Gap: none. Severity: —.

## 30. Resume from previous reading position — IMPLEMENTED (this session)
- UI: Home feed opens at the last-read page.
- Flutter: `apps/flutter_user/lib/shared/widgets/feed/page_turn_feed.dart` (saves current page index; restores on launch), backed by `PreferencesStorage.feedResumeIndex`.
- Persistence: SharedPreferences.
- Offline: local, always available.
- Gap: none (feed-level resume). Article-scroll resume not required for the page-turn model. Severity: —.

## 31. Low-data / slow-network behaviour — IMPLEMENTED
- Flutter: cursor pagination (small pages), `FallbackContentRepository` (cache-on-failure), `OfflineBanner`, retry actions in `FeedStateView`.
- Backend: cursor-based `GET /feed` (bounded payloads).
- Gap: none blocking. Severity: —.

## 32. Accessibility, text scaling, screen reader — IMPLEMENTED
- Flutter: `SemanticsService` announcements in `page_turn_feed.dart`, a11y l10n keys (`a11y*`), text styles respect system scale.
- Gap: minor per-screen items tracked in `UX_ISSUES_AND_FIXES.md`. Severity: LOW.

---

## Summary counts (post-session)
- IMPLEMENTED: 25
- IMPLEMENTED (new this session): items 6, 7, 21, 22, 24, 25, 30 (7 items)
- PARTIAL: 4, 20, 27 (3 items)
- BLOCKED_BY_PROVIDER: 23 (1 item)
- NOT_APPLICABLE: 26 (1 item)

No open BLOCKER-severity gaps. Remaining actionable gaps are MEDIUM (citizen
submission surface, real cricket provider) and LOW (state picker, dynamic district
list, exclusives destination).
