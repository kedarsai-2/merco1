# Phase 0 Flutter User UX/UI Audit

Scope: `apps/flutter_user` source, rebuilt as Flutter web on 2026-07-26 with:

```bash
flutter build web --dart-define=API_BASE_URL=http://localhost:8080/v1 --dart-define=INTEGRATION_TEST_MODE=true
```

No production Dart source was modified. Audit-only artifacts were added under `apps/flutter_user/docs/audit/`.

## Baseline Verdict

Do not approve Phase 1 yet without acknowledging these baseline gaps:

- **P0:** Browser/deep-link route restoration is unreliable. `GoRouter(initialLocation: '/')` overrides direct URLs; direct `/profile`, `/settings`, `/article/:id`, etc. initialize at the landing flow instead of the requested route. See `lib/core/router/app_router.dart:37-39`.
- **P1:** Home feed did not reach content within the screenshot capture window when API `localhost:8080` was unavailable; the baseline shows skeleton loading. The app has a fallback repository, but network-first loading can leave the primary screen looking stuck before fallback appears.
- **P1:** Telugu assets exist, but Telugu is not actually selectable/supported by `MaterialApp` because `AppL10n.supportedLocales` contains only English. See `lib/l10n/l10n.dart:16-18`.
- **P1:** Several screens bypass the design-system components/tokens, creating uneven dark mode, image fallbacks, spacing, and text scaling behavior.

## Project Structure

- Entry/app shell: `lib/main.dart`, `lib/app.dart`
- Router: `lib/core/router/app_router.dart`
- Core state and services: `lib/core/features`, `lib/core/network`, `lib/core/storage`, `lib/core/offline`, `lib/core/notification`
- Design/theme: `lib/core/theme`, `lib/core/design_system`
- Feature pages: `lib/features/{splash,onboarding,auth,home,search,notifications,bookmarks,profile,settings,article}`
- Dormant/unreachable feature modules: `lib/features/{polls,gamification,sports,ads}`, `lib/features/comments/widgets`
- Shared widgets: `lib/shared/widgets`
- Tests: `test`, `test/golden`, `integration_test`, `e2e`, `test_driver`

## Screen Inventory

| Screen | File | Implemented | Reachable | Production-ready |
|---|---|---:|---:|---:|
| Splash | `lib/features/splash/pages/splash_page.dart` | Yes | Yes, `/` | Partial; fixed delays and animation |
| Language onboarding | `lib/features/onboarding/pages/language_selection_page.dart` | Yes | Yes | No; only English selectable |
| District onboarding | `lib/features/onboarding/pages/district_selection_page.dart` | Yes | Yes via onboarding | Partial; hardcoded AP districts |
| Interests onboarding | `lib/features/onboarding/pages/interests_selection_page.dart` | Yes | Yes via onboarding | Partial; hardcoded English strings |
| Notification onboarding | `lib/features/onboarding/pages/notification_permissions_page.dart` | Yes | Yes via onboarding | Partial; custom card styling |
| Login | `lib/features/auth/pages/login_page.dart` | Yes | Yes via UI/profile | Partial; OTP route cannot deep-link |
| OTP | `lib/features/auth/pages/otp_page.dart` | Yes | Only from login `state.extra` | No for deep link/reload |
| Home feed | `lib/features/home/pages/home_page.dart` | Yes | Yes, tab shell | No; skeleton/fallback risk |
| Search | `lib/features/search/pages/search_page.dart` | Yes | Yes, tab shell | Partial; duplicated/search overlay UI |
| Notifications | `lib/features/notifications/pages/notifications_page.dart` | Yes | Yes, tab shell | Partial; guest state ready |
| Bookmarks | `lib/features/bookmarks/pages/bookmarks_page.dart` | Yes | Yes, tab shell | Partial; local `setState` duplicates provider state |
| Profile | `lib/features/profile/pages/profile_page.dart` | Yes | Yes, tab shell | Partial; duplicated card/tile containers |
| Settings | `lib/features/settings/pages/truthful_settings_page.dart` | Yes | Yes from profile | Partial; older `SettingsPage` remains unused |
| Appearance | `lib/features/settings/pages/settings_page.dart` | Yes | Yes from settings/profile | Partial |
| Language settings | `lib/features/settings/pages/settings_page.dart` | Yes | Yes | No; only English available |
| Privacy | `lib/features/settings/pages/privacy_page.dart` | Yes | Yes | Partial; static summary only |
| About | `lib/features/settings/pages/about_page.dart` | Yes | Yes | Partial; lists only English despite Telugu ARB |
| Article detail | `lib/features/article/pages/story_detail_page.dart` | Yes | Intended, but direct URL baseline failed | Not approved until deep links/API fallback verified |
| Comments | `lib/features/article/pages/comments_page.dart` | Yes | Intended from article | Not approved until article path verified |
| Category feed | `lib/features/home/pages/category_feed_page.dart` | Yes | Intended from `/category/:id` | Not approved; not exposed in main UI |
| Polls/Gamification/Sports | `lib/features/*` | Yes | No router entries | Not production-ready |

## Router And State

- `StatefulShellRoute.indexedStack` preserves tab branch state for Home/Search/Notifications/Bookmarks/Profile (`app_router.dart:122-175`).
- Redirect logic allows guest access to most routes after onboarding (`app_router.dart:51-60`).
- Direct route baselines fail because `initialLocation: '/'` is hardcoded (`app_router.dart:37-39`).
- OTP requires `state.extra.email`; reload or direct navigation redirects to login (`app_router.dart:103-118`).

## Riverpod Ownership Map

- Auth: `authStateProvider` owns bootstrap, OTP, logout, onboarding completion.
- Preferences/theme: `preferencesStorageProvider`, `themeModeProvider`.
- Feed/search/article/comments/notifications/bookmarks: `content_providers.dart`.
- Offline/cache: `offlineModeProvider`, `offline_strategy.dart`, `databaseServiceProvider`.
- Network/API: `dioProvider`, auth/refresh/retry interceptors.

Risk: `BookmarksPage` keeps local `_bookmarks` plus listens to `bookmarkedIdsProvider`, while the provider has `bookmarksListProvider`; this duplicates state ownership.

## Visual Inconsistency Inventory

P1:

- `lib/features/search/pages/search_page.dart:222-329` builds a custom modal/search surface instead of `AppBottomSheet` + `AppTextField`; final screenshot shows nested rounded input surfaces.
- `lib/features/profile/pages/reading_history_page.dart:89-147` uses `Image.network`, grey placeholders, and raw `BorderRadius.circular(8)` instead of `AppImage`.
- `lib/shared/widgets/article/story_header.dart` and `lib/shared/widgets/feed/news_card.dart` still use `CachedNetworkImage` directly instead of centralizing fallback through `AppImage`.
- `lib/features/bookmarks/pages/bookmarks_page.dart` and `lib/features/profile/pages/profile_page.dart` manually rebuild AppCard-like containers.
- `lib/features/settings/pages/settings_page.dart` contains an older rich settings implementation, while router uses `ProductionSettingsPage` from `truthful_settings_page.dart`; this creates two divergent settings UIs.

P2:

- `lib/shared/widgets/navigation/app_bottom_nav.dart` hardcodes font sizes, badge dimensions, and label text style.
- `lib/shared/widgets/feed/full_story_page.dart` uses page dots and labels that can crowd small screens.
- `lib/features/onboarding/pages/*` use direct `FilledButton`, `FilterChip`, `GridView` styles instead of design-system buttons/chips.

## Hardcoded Style Inventory

Color:

- Raw `Colors.*` in route/shared widgets: `login_page.dart`, `notification_permissions_page.dart`, `breaking_news_banner.dart`, `image_viewer.dart`, `reading_history_page.dart`, `settings_page.dart`.
- Direct `CachedNetworkImage` color fallbacks in `story_header.dart`, `news_card.dart`, `search_results_section.dart`.

Typography:

- Local `TextStyle` in `district_selection_page.dart:111`, `interests_selection_page.dart:113`, `app_bottom_nav.dart:149-190`, `search_page.dart:738-742`, `settings_page.dart:163`.
- Negative letter spacing exists in canonical tokens (`app_text_styles.dart:18,27`), which should be revisited for Telugu readability.

Spacing:

- Fixed positions/sizes in `home_page.dart` (`_headerBodyHeight = 48`, handle height 44), `search_page.dart` overlay, `app_bottom_nav.dart`, `reading_history_page.dart`.
- Some generated screenshots show large empty vertical areas in onboarding/search due sparse content with no responsive balancing.

Radius:

- Tokenized radii exist, but hardcoded `BorderRadius.circular(24/12/8/2)` appears in search, reading history, polls, ads, sports, comments.

Animation:

- Tokenized `AppMotion` exists, but splash uses fixed `800ms` and `1200ms`; search debounce uses `400ms`; comments mock uses artificial delays; retry/network constants are separate.

## Reusable Component Map

Retain:

- `AppButton`, `AppCard`, `AppChip`, `AppImage`, `AppSkeleton`, `AppDialog`, `AppSnackbar`, `AppTextField`, `AppBottomNav`, `AppMotion`, `AppColors`, `AppTextStyles`, `AppSpacing`.

Refactor:

- Search input/overlay into `AppTextField`, `AppBottomSheet`, `AppChip`.
- Profile/bookmarks/settings cards into `AppCard` and one shared settings/profile tile.
- Reading history, story header, search results, avatars into `AppImage`/central fallback.
- Onboarding selection cards/chips into reusable selectable-tile components.

Replace/remove:

- Unused `SettingsPage` implementation if `ProductionSettingsPage` is canonical.
- `features/comments/widgets/CommentThread/CommentCard/CommentInput` mock stack unless it is wired into router/tests.
- Direct `Image.network` in production surfaces.

## Screenshots

Valid UI-driven baselines:

- `docs/audit/phase0_screenshots/light_language.png`
- `docs/audit/phase0_screenshots/light_district.png`
- `docs/audit/phase0_screenshots/light_interests.png`
- `docs/audit/phase0_screenshots/light_onboarding_notifications.png`
- `docs/audit/phase0_screenshots/light_login.png`
- `docs/audit/phase0_screenshots/light_home.png`
- `docs/audit/phase0_screenshots/light_search.png`
- `docs/audit/phase0_screenshots/light_notifications.png`
- `docs/audit/phase0_screenshots/light_bookmarks.png`
- `docs/audit/phase0_screenshots/light_profile.png`
- `docs/audit/phase0_screenshots/light_settings.png`
- `docs/audit/phase0_screenshots/light_appearance.png`
- `docs/audit/phase0_screenshots/light_privacy.png`
- `docs/audit/phase0_screenshots/light_about.png`
- Same set with `dark_` prefix.

Not approved as route baselines:

- `*_article_detail.png` and `*_comments.png` came from the failed direct-link pass and should not be used for approval.

Capture helpers:

- `docs/audit/capture_phase0_reachable_screens.cjs` is the valid UI-driven helper.
- `docs/audit/capture_phase0_screenshots.cjs` documents the failed direct-link attempt.

## State Coverage

- Loading: `AppLoadingView`, skeletons; home screenshot shows skeleton as primary startup baseline.
- Empty: `AppEmptyStates` used for bookmarks/search/notifications/feed/comments.
- Offline: home has inline offline banner, but primary feed currently waits on network-first path.
- Error: `AppErrorView`/`AppErrorBanner` used widely.
- Success: `AppSnackbar.success` used for bookmark/language/cache actions.

## Accessibility And Text Scaling

P1:

- Telugu not actually selectable despite `app_te.arb`.
- Many hardcoded English strings bypass `AppLocalizations`.
- `FitStoryContent` claims “no internal scrolling” but uses `SingleChildScrollView`; vertical story paging competes with internal body scroll.

P2:

- Some semantics are present on buttons, tabs, loading, errors, and images.
- Image semantic labels are inconsistent because only `AppImage` centralizes them.
- Fixed bottom nav/font sizing may degrade with larger text.

## Tests Inventory

- Unit: auth notifier, feed notifier, failure mapping, content/bookmarks repositories.
- Widget: home, login, news card, onboarding, settings truthfulness, feed readability, accessibility, feature state safety.
- Golden: `test/golden/news_card_golden_test.dart`; existing failure artifacts under `test/golden/failures`.
- Integration: `integration_test/app_test.dart`, onboarding, offline, security, breaking news, grouped suites.
- E2E: Playwright suite in `e2e/flutter-user.spec.ts`.

Risk: E2E uses hash navigation while current web build appears path-router oriented and hardcoded `initialLocation` masks deep links.

## Risk List

P0:

- Direct URL/deep-link routing is unreliable due `initialLocation: '/'`; affects notifications, article links, sharing, E2E, and restore-after-reload.
- Home feed can remain skeleton under unavailable API; fallback behavior is not fast enough for a trustworthy guest baseline.

P1:

- Telugu localization exists but is not reachable.
- OTP route cannot survive reload/direct open because email only lives in `state.extra`.
- Image loading/fallback behavior is fragmented.
- Home story uses nested scroll inside vertical page view.
- Settings has duplicate implementations.

P2:

- Hardcoded visual constants across search/onboarding/profile/bookmarks/settings.
- Unreachable feature modules increase maintenance/test ambiguity.

## Phase 1 File-Level Plan

1. Routing:
   - `lib/core/router/app_router.dart`: remove/adjust hardcoded `initialLocation`, validate deep links, add article/comment/category route tests.
   - `e2e/flutter-user.spec.ts`: align navigation strategy with router reality.

2. Localization:
   - `lib/l10n/l10n.dart`: include `te` if Telugu is intended for release.
   - Convert visible strings in onboarding, tabs, search, profile, settings, feed actions to `AppLocalizations`.

3. Feed startup:
   - `content_providers.dart`, `fallback_content_repository.dart`, `dio_client.dart`: make guest local fallback immediate or bounded under API outage.
   - Add widget/integration tests for API-down home feed.

4. Design system adoption:
   - `search_page.dart`, `bookmarks_page.dart`, `profile_page.dart`, `settings_page.dart`, `truthful_settings_page.dart`: replace custom cards/inputs/chips with shared components.
   - `reading_history_page.dart`, `story_header.dart`, `search_results_section.dart`, `news_card.dart`: standardize on `AppImage`.

5. Accessibility/text scale:
   - `fit_story_content.dart`, `full_story_page.dart`, `app_bottom_nav.dart`: test at large text scale and reduce nested vertical gesture conflict.

6. Cleanup:
   - Remove or route/test dormant modules only after product decision: polls, sports, gamification, ads, mock comments stack.

## Approval Gate

Approval should explicitly confirm:

- The screen inventory above matches the build intended to ship.
- The valid screenshot set is accepted as the baseline.
- The non-approved article/comment direct-link captures are not treated as shipped-screen baselines.
- Phase 1 may begin with routing/localization/feed-startup fixes before visual redesign.
