# Phase 0.5 Flutter User Baseline Stabilization

Date: 2026-07-26

Scope: `apps/flutter_user`

Phase 0.5 stabilized the current UX baseline only. No redesign, new palette, new typography system, or backend contract change was started.

## Files Modified

- `lib/app.dart`
- `lib/core/router/app_router.dart`
- `lib/core/storage/storage_providers.dart`
- `lib/core/features/auth/presentation/providers/auth_providers.dart`
- `lib/core/features/content/data/fallback_content_repository.dart`
- `lib/core/features/content/presentation/providers/content_providers.dart`
- `lib/core/design_system/components/app_image.dart`
- `lib/core/theme/app_colors.dart`
- `lib/features/article/pages/story_detail_page.dart`
- `lib/features/auth/pages/otp_page.dart`
- `lib/features/notifications/pages/notifications_page.dart`
- `lib/features/onboarding/pages/language_selection_page.dart`
- `lib/features/onboarding/pages/district_selection_page.dart`
- `lib/features/onboarding/pages/interests_selection_page.dart`
- `lib/features/onboarding/pages/notification_permissions_page.dart`
- `lib/features/profile/pages/reading_history_page.dart`
- `lib/features/search/pages/search_page.dart`
- `lib/features/search/widgets/search_input_bar.dart`
- `lib/features/search/widgets/search_results_section.dart`
- `lib/features/search/widgets/search_history_section.dart`
- `lib/features/search/widgets/trending_topics_section.dart`
- `lib/features/settings/pages/about_page.dart`
- `lib/features/settings/pages/truthful_settings_page.dart`
- `lib/l10n/l10n.dart`
- `lib/shared/widgets/article/category_chip.dart`
- `lib/shared/widgets/feed/page_turn_feed.dart`
- `web/index.html`
- `pubspec.yaml`
- `pubspec.lock`
- `e2e/flutter-user.spec.ts`
- `docs/audit/capture_phase0_reachable_screens.cjs`
- `docs/audit/capture_phase0_screenshots.cjs`
- `docs/audit/capture_phase05_baselines.cjs`
- `test/widget/phase05_baseline_stabilization_test.dart`
- `test/unit/features/content/fallback_content_repository_test.dart`
- `test/widget/settings_truthfulness_test.dart`

## Root Causes And Fixes

P0 router reliability:

- Root cause: hardcoded GoRouter startup and auth-bootstrap redirect behavior could discard direct destinations.
- Fix: removed hardcoded initial location, preserved requested routes during auth bootstrap, enabled path URL strategy on web, and updated audit/e2e helpers to use path URLs.
- Verified: `/profile`, `/settings`, `/article/:id`, `/category/:id`, and notification `articleId` destinations.

P1 OTP restoration:

- Root cause: OTP route depended on `state.extra`, which does not survive reload.
- Fix: successful OTP send stores transient `pending_otp_email`; `/otp` restores from local auth context and redirects to login when unavailable. OTP-code URL parameters are ignored.

P1 home-feed startup and truthfulness:

- Root cause: API reads could leave feed startup in skeleton/fallback ambiguity, and local samples could be presented as live content.
- Fix: bounded read timeout, distinct feed issue state, explicit fallback disclosure, and sample fallback gated behind explicit integration/dev flags. Production default does not present sample content as live news.

P1 dark-theme contrast:

- Root cause: search, category chips, image placeholders, and notification tiles still used light-mode constants on dark surfaces.
- Fix: added context-aware semantic helpers and updated shared widgets to use existing theme semantic foregrounds/backgrounds.

P1 viewport correctness:

- Root cause: web host page lacked a full-viewport reset, and the capture script used `fullPage`, which included Flutter web measurement/semantics artifacts.
- Fix: added `html/body` viewport reset, changed captures to viewport-clipped screenshots, and added small/normal/large phone viewport checks for dark Home/Profile.

P1 localization activation:

- Root cause: Telugu generated assets existed, but support/usage was partial.
- Fix: exposed Telugu as a supported locale, verified persistence, and wired existing ARB strings into onboarding labels/actions used by the Telugu baseline.

P1 valid baseline capture:

- Root cause: previous “loaded” baselines used sample fallback after API timeout.
- Fix: capture helper now serves a deterministic fixture API at `/v1`, separately captures success, skeleton, failed image, timeout, offline, and empty feed states, and uses an opaque fixture image for loaded-image evidence.

## Validation Results

Passed:

- `dart format ...`
- `flutter test test/unit/features/content/fallback_content_repository_test.dart test/widget/phase05_baseline_stabilization_test.dart test/providers/feed_notifier_test.dart test/unit/features/feed/feed_notifier_test.dart test/widget/settings_truthfulness_test.dart test/core/notification/mobile_services_test.dart`
- `flutter build web --dart-define=API_BASE_URL=http://localhost:5175/v1 --dart-define=INTEGRATION_TEST_MODE=true`
- `node docs/audit/capture_phase05_baselines.cjs`

Pre-existing / separate:

- `flutter analyze` still exits non-zero with 20 unrelated lint/info findings, including `lib/core/database/database_service.dart:2`, ads/comments/polls/sports lint debt, and `lib/shared/widgets/feed/trending_banner.dart:5`.
- `flutter test test/widget/login_page_test.dart` still fails one unrelated copy expectation: test expects `Enter a valid email`, production renders `Enter a valid email address`.
- Web build still reports existing wasm dry-run warnings from `flutter_secure_storage_web`; regular web build succeeds.

## Screenshot Inventory

Captured under `docs/audit/phase05_screenshots/`:

- Light/dark: `language`, `district`, `interests`, `notification_onboarding`, `login`, `otp`, `home`, `search`, `alerts`, `saved_stories`, `profile`, `settings`, `appearance`, `privacy`, `about`, `article_loaded`, `article_error_offline`.
- Feed states: `feed_skeleton_loading.png`, `feed_success_story_and_image.png`, `feed_failed_image_fallback.png`, `feed_api_timeout.png`, `feed_offline_state.png`, `feed_empty_state.png`.
- Locale/text scale: `english_default_text_home.png`, `telugu_default_text_onboarding.png`, `telugu_default_text_article.png`, `text_scale_200_article.png`.

Total screenshots: 44.

## Remaining Work For Phase 1

P1:

- Many visible strings remain hardcoded English outside the activated onboarding subset: district names, interest names, auth copy, search/trending text, profile/settings/privacy/about copy, article actions, comments, and fixture/content text.
- 200% article text remains usable but crowded; Phase 1 should address accessible large-text layouts.

P2:

- Analyzer lint/info debt remains in unrelated modules.
- Wasm build readiness remains blocked by `flutter_secure_storage_web`.

## Recommendation

READY FOR PHASE 1
