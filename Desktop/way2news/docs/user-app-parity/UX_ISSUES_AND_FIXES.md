# UX Issues and Fixes

Phase 5 UX audit of the NexVaani reader (`apps/flutter_user`), 2026-08-01.
Each item: screen, file:line reference, issue, and the fix applied (or the
recommendation when no code change was warranted).

## Verified-good (no change needed)

1. **Primary card content** — `lib/shared/widgets/feed/full_story_page.dart`
   Headline, image, summary, source, and recency are all present in the
   page-turn story card. No action overload; secondary actions are grouped in an
   action sheet (`story_action_sheet.dart`), not crowded onto the card.

2. **Skeleton loaders** — `lib/shared/widgets/feed/feed_skeleton.dart`
   Feed shows `FeedSkeleton` while the first page loads
   (`page_turn_feed.dart:92`).

3. **Dark mode** — `lib/app.dart:102-103`
   `MaterialApp.router` sets both `darkTheme: buildDarkTheme()` and
   `themeMode: themeMode` (defaults to `ThemeMode.system` via
   `storage_providers.dart:151`). `AppColors` exposes dark variants and
   `*Of(context)` accessors.

4. **Screen-reader announcements** — `lib/shared/widgets/feed/page_turn_feed.dart:78`
   `SemanticsService.sendAnnouncement` fires on each page change and on
   bookmark/react/hide actions.

5. **Empty / error / loading states** — `lib/shared/widgets/feedback/`
   `AppEmptyState`, `AppErrorView` (with retry), and `AppLoadingView` exist and
   are used by bookmarks, search, notifications, history.

## Issues fixed this session

6. **No reading-position resume** — `lib/shared/widgets/feed/page_turn_feed.dart`
   - Issue: the vertical reader always opened at page 0; re-launching lost the
     reader's place (Way2News parity item 30).
   - Fix: added `_maybeRestorePosition` (jumps to the last-read page on first
     build, clamped to range, skipped when a deep-link `initialArticleId` is
     present) and persistence of the current index on every page change via
     `PreferencesStorage.feedResumeIndex`
     (`storage_providers.dart`). Save uses no `notifyListeners` to avoid feedback
     churn on each flip.

7. **Hyperlocal prefs not reaching the feed** — `content_providers.dart`
   - Issue: mandal/locality had no storage or query wiring.
   - Fix: `_savedPersonalization` now returns `mandalId`/`localityId` and both
     are added to the `/feed` query in `_fetchPersonalizedFeed`.

8. **Misleading onboarding copy** — `district_selection_page.dart:92`
   - Issue: subtitle told users "district feed filtering still needs backend
     preference sync" — stale and confusing.
   - Fix: replaced with copy that explains district scoping and the new
     mandal/locality steps.

9. **Onboarding step counter wrong after adding steps** —
   district/mandal/locality/interests/notifications pages.
   - Fix: step counts updated to the new 6-step flow (language 1 → district 2 →
     mandal 3 → locality 4 → interests 5 → notifications 6).

10. **Cricket used hardcoded team/score data** —
    `lib/features/sports/presentation/pages/cricket_scores_page.dart`
    - Issue: hardcoded `itemCount` and literal team names ("India"/"England",
      "Australia"/"South Africa") and scores.
    - Fix: rewritten to call `GET /cricket/matches?status=` via
      `cricketMatchesProvider`, with loading/error/empty states, a sample-data
      banner (`AppBanner`), and removal of all hardcoded fixtures.

## New surfaces built to spec

11. **Jobs, Horoscope, Magazines, Buzz** — each new page uses `AppLoadingView`,
    `AppErrorView` (retry), and `AppEmptyState`; touch targets use design-system
    `AppCard`/`AppButton`/`AppChip` (>= 44px); every user-facing string has an
    l10n key in `lib/l10n/app_en.arb` with an English fallback.

12. **Deadline urgency coloring** — `lib/features/jobs/presentation/widgets/job_card.dart`
    Deadline badge is red (<=2 days), amber (<=6 days), else green — accessible
    via `AppBadge` tones plus a text label (not colour-only).

13. **Official-source safety** — `job_card.dart`
    Job apply links open in an external browser (`LaunchMode.externalApplication`)
    behind an explicit "Official source" label.

## Recommendations (not implemented — tracked for follow-up)

- Per-section skeletons for related-stories, search results, and notifications
  lists (currently full-screen loaders only).
- Group the Profile settings list into Account / Discover / Reading / Location /
  About (Discover + Location sections added this session; further grouping is a
  polish pass).
- Location-aware empty feed message ("No stories yet in <district>").
- Dynamic district list in onboarding from `GET /districts` (currently a
  hardcoded AP list; the mandal step already resolves the district id from the
  name via `districtIdForNameProvider`).
