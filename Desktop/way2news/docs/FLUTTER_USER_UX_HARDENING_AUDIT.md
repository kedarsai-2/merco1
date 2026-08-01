# Flutter User — Production UX & Feature Hardening Audit

**Role:** Principal Product / UX / Flutter / Performance / A11y / QA  
**App:** `apps/flutter_user`  
**Architecture source of truth:** `docs/FLUTTER_USER_AND_BACKEND_REFERENCE.md`  
**Date:** 2026-07-20  
**Mode:** Audit + roadmap only — **no implementation in this document**  
**Constraints:** Preserve APIs, schema, auth, routing, Riverpod, repositories. No rewrites.

**Overall App Store posture:** **NEEDS WORK** — strong immersive-reader foundation; gaps in discoverability, share, offline clarity, a11y coverage, l10n completeness, and polish consistency block “world-class” certification.

---

# PHASE 1 — COMPLETE PRODUCT AUDIT

## 1.1 Product thesis (as built)

Way2News User is a **guest-first, immersive vertical story reader** with email OTP upgrade path. The core loop is:

> Open app → (optional language) → swipe stories → save / comment / share → return via Saved / Search / Alerts / Profile

This is the correct product direction for regional news. Do **not** replace page-turn with a card list. Harden the existing loop.

## 1.2 Journey scores (1–5, evidence-based)

| Journey | Score | Verdict |
|---------|------:|---------|
| First launch / onboarding | 3.5 | Language works; district/interests exist but are skipped after language complete |
| Guest browse | 4.0 | Strong — published feed without friction |
| OTP sign-in | 4.0 | Clear; validation + guest CTA present |
| Immersive reading | 4.0 | Differentiator; body prefetch exists |
| Discover header / tabs | 2.5 | Header auto-hide is clever but **low discoverability** |
| Search | 3.5 | Debounce + history widgets exist; filters local-only risk |
| Bookmarks / Saved | 3.0 | Dual entry (home “Saved” + bottom “Saved”) can confuse |
| Notifications | 3.0 | Guest CTA good; empty/live polish uneven |
| Settings / appearance | 3.5 | Theme modes exist; toggles may be non-persisted stubs |
| Offline | 2.5 | Infrastructure present; **UX signaling weak** |
| Share | 2.0 | Feed share is weak vs `share_plus` on unrouted detail |
| A11y | 3.0 | Some Semantics/haptics; incomplete coverage |
| Localization | 2.5 | 8 locales declared, **3 ARB files** |
| Unrouted modules | 1.0 | Ads/gamification/polls/sports = dead weight risk |

## 1.3 Information architecture

**Strengths**
- 5-tab shell matches mental model of news apps
- Feed-as-destination (no obligatory detail drill-down) reduces taps
- Deep link `/article/:id` → in-feed jump is coherent

**Frictions**
- Home “Saved” tab vs bottom nav “Saved” / Bookmarks — duplicate IA
- Auto-hiding brand header hides Way2News identity and login affordance
- `/notifications` path used for onboarding permissions **and** alerts shell (cognitive/route ambiguity)
- Unwired features inflate codebase without user value

## 1.4 Motion & perceived performance

**Present:** page-turn transformer, header animation, skeletons on first feed load, reduce-motion hooks, button haptics.

**Missing for premium feel:** consistent pull-to-refresh on immersive feed, optimistic bookmark feedback beyond icon toggle, real system share sheet, offline banner, reading-time affordance, progressive image placeholders with consistent aspect.

## 1.5 Reliability / production readiness (UX-facing)

| Area | Status |
|------|--------|
| Error surfaces | Good (`AppErrorView` / banner / snackbars) |
| Empty states | Design system presets exist; copy consistency uneven |
| Loading | Skeleton on feed empty-load; mixed elsewhere |
| Token/IT storage | Production secure storage OK; IT memory store OK |
| Store signing / crash / FCM SDK | Still blocking real store release (out of this UX scope) |

## 1.6 Audit summary

The app is **architecturally ready** and **product-directionally strong**. It is **not yet polished to App Store “delight”**. Highest leverage: discoverability of chrome, share, offline clarity, a11y/l10n completeness, remove or quarantine dead features, and feed refresh/gesture affordances.

---

# PHASE 2 — UX AUDIT BY SCREEN

Format for each screen: Purpose → Goals → CTAs → Issues → Improvements.

---

## Splash (`SplashPage`)

**Purpose:** Brand moment + route decision.  
**User goal:** Feel trust; reach content fast.  
**Primary CTA:** None (auto). **Secondary:** None.

| Issue area | Finding |
|------------|---------|
| Friction | Acceptable if &lt;1.5s to next screen |
| Cognitive load | Low |
| Missing | Skip affordance if splash exceeds ~1.2s on slow devices |
| A11y | Announce brand name for VoiceOver |
| Loading | Must not hang on uninitialized auth |

**Improvements:** Cap splash duration; ensure semantics label “Way2News”; never block on network.

---

## Language onboarding (`LanguageSelectionPage`)

**Purpose:** Locale preference.  
**User goal:** Read in preferred language.  
**Primary CTA:** Language chip → continue. **Secondary:** None.

| Issue | Finding |
|-------|---------|
| Friction | Completing language marks onboarding complete and jumps home — district/interests abandoned |
| Cognitive load | Low if few languages; high if 8 shown but only 3 fully translated |
| Missing | Progress indicator if multi-step onboarding is intended |
| Localization | Selecting `ta`/`bn`/etc. without ARB → English fallback (silent quality drop) |

**Improvements:** Either (A) ship ARBs for declared locales, or (B) only list locales with complete ARBs; optional “More setup” for district later from Profile.

---

## District / Interests / Notification permissions

**Purpose:** Personalization & permission.  
**Status:** Screens exist; **not in forced path**.

| Issue | Finding |
|-------|---------|
| Navigation | Dead ends relative to current language→home flow |
| Friction | If reintroduced, must be skippable |
| Missing | Soft ask for notifications after first meaningful session (better conversion) |

**Improvements:** Keep optional; entry from Profile “Set your district”; defer OS notification prompt until value demonstrated.

---

## Login (`LoginPage`)

**Purpose:** Upgrade guest → account.  
**Primary CTA:** Continue (send OTP). **Secondary:** Continue as guest.

| Issue | Finding |
|-------|---------|
| Friction | Low — email only |
| Hierarchy | Brand icon + Sign in is clear |
| Missing | Resend cooldown messaging lives on OTP; OK |
| A11y | Form labels via `AppTextField` Semantics — good |
| Error | Snackbar on send failure — good |
| Touch | Button height 48 — meets target |

**Improvements:** Show “We’ll email a 6-digit code” microcopy; disable double-submit already partially handled via `_loading`.

---

## OTP (`OtpPage`)

**Purpose:** Verify identity.  
**Primary CTA:** Verify. **Secondary:** Resend.

| Issue | Finding |
|-------|---------|
| Friction | 6-digit constraint good |
| Missing | Paste-from-clipboard / autofill hints (`AutofillHints.oneTimeCode`) |
| Error | Stays on screen on wrong code — good |
| State | Auth state flip must not drop route (already hardened) |

**Improvements:** SMS/email autofill hints; remaining attempts copy if API returns it; focus management to first digit field.

---

## Home / Immersive feed (`HomePage` + `PageTurnFeed` + `FullStoryPage`)

**Purpose:** Primary reading surface.  
**User goal:** Consume next story with minimal chrome.  
**Primary CTA:** Vertical swipe to next story. **Secondary:** Bookmark / Comment / Share / More; reveal header.

| Issue area | Finding |
|------------|---------|
| Discoverability | Header hidden by default — brand + login + News/Saved tabs hard to find |
| Cognitive load | Medium — gesture-first is powerful but needs onboarding tip once |
| Gesture | Vertical page-turn strong; no obvious pull-to-refresh |
| Share | Weak / snackbar path vs system share |
| Bookmark | Toggle + haptics exist; undo toast missing |
| Loading | Skeleton on cold load; body lazy-load with `isLoadingBody` |
| Error | Banner when feed has articles + error; full error if empty |
| Offline | No persistent offline chip on feed |
| Reading | No estimated read time; fit-to-viewport may truncate long stories poorly |
| A11y | Page changes need live region announcements |
| Dual Saved | Home “Saved” tab overlaps bottom nav Saved |

**Improvements (product, not redesign):**
1. First-run coach mark: “Swipe up for next · Tap top for menu”
2. Always-visible thin brand mark OR peeking handle with higher affordance
3. System share sheet on share action
4. Pull-to-refresh or “double-tap handle to refresh”
5. Offline banner when `!isOnline`
6. Resolve Saved IA (home tab = “Read later queue” vs bookmarks list — name distinctly OR remove duplicate)

---

## Category feed (`CategoryFeedPage`)

**Purpose:** Browse by category.  
**Primary CTA:** Open story. **Secondary:** Back / refresh (`AppRefreshIndicator` present — good).

| Issue | Finding |
|-------|---------|
| Entry | How users reach categories from immersive home is unclear |
| Hierarchy | Needs clear category title + count |

**Improvements:** Entry from story category chip → category feed; keep pull-to-refresh.

---

## Search (`SearchPage`)

**Purpose:** Find stories by query/topic.  
**Primary CTA:** Submit/search. **Secondary:** Filters, history, trending.

| Issue | Finding |
|-------|---------|
| Friction | Focus overlay complexity (`_showFocusOverlay`) may confuse |
| Filters | Category/district selection may not always hit API filters |
| Empty | “No articles found” vs design-system “No results found” inconsistency |
| Missing | Voice search (optional); suggestion chips from API |
| A11y | Search field semantics present |

**Improvements:** Wire filters to API params; unify empty copy; show recent searches prominently when query empty; skeleton on search in-flight.

---

## Bookmarks (`BookmarksPage`)

**Purpose:** Revisit saved stories.  
**Primary CTA:** Open story. **Secondary:** Remove / clear.

| Issue | Finding |
|-------|---------|
| Pull refresh | Present — good |
| Empty | Copy may diverge from `AppEmptyStates.bookmarks` |
| Guest | Must explain sign-in benefit without blocking local saves if local works |
| Navigation | Overlap with home Saved tab |

**Improvements:** Single source of truth for saved content; undo on remove; optimistic UI already partially possible via local IDs.

---

## Notifications / Alerts (`NotificationsPage`)

**Purpose:** Digests & alerts.  
**Primary CTA (guest):** Sign in. **Primary (auth):** Open notification.

| Issue | Finding |
|-------|---------|
| Guest | Clear empty CTA — good |
| Auth empty | “All caught up” — good |
| Missing | Mark read; deep link reliability; badge sync with bottom nav yellow badge |

**Improvements:** Wire unread count into `AppBottomNav.unreadNotificationCount`; tap → story deep link; pull-to-refresh.

---

## Profile (`ProfilePage`)

**Purpose:** Identity + settings entry.  
**Primary CTA (guest):** Sign in. **Primary (auth):** Manage account / history / settings.

| Issue | Finding |
|-------|---------|
| Hierarchy | Stats row (Saved / Read / Following) — Following always “—” undermines trust |
| Missing | District shortcut; clear guest vs member benefits |
| Sign out | Dialog confirm — good; macOS IT flaky historically |

**Improvements:** Hide Following until feature ships; show language + district tiles with current values; never show fake zeros that look broken.

---

## Settings / Appearance / Language / Privacy / About

**Purpose:** Preferences & legal.  
**Primary CTA:** Toggle / navigate.

| Issue | Finding |
|-------|---------|
| Consistency | Some toggles may be local-only / non-functional |
| Theme | Segmented control — good |
| Cache clear | Must confirm + success snackbar |
| Privacy/About | Static — ensure real policy URLs when shipping |

**Improvements:** Persist every toggle or remove it; open privacy in `url_launcher` when URL exists; version from `package_info_plus`.

---

## Comments (`CommentsPage`)

**Purpose:** Discussion.  
**Primary CTA:** Post. **Secondary:** Refresh.

| Issue | Finding |
|-------|---------|
| Empty | Conversation CTA — good |
| Missing | Optimistic post; edit/delete; moderation copy |
| A11y | Input semantics |

**Improvements:** Optimistic append + rollback; character counter; disable send when empty.

---

# PHASE 3 — FEATURE GAP ANALYSIS

Only UX-positive gaps. Priority tags: **P0** ship-blocker polish, **P1** high leverage, **P2** nice-to-have.

| Gap | Screens | Pri | Benefit |
|-----|---------|-----|---------|
| First-run gesture coach mark | Home | P0 | Fixes discoverability of swipe + header |
| System share (`share_plus`) on feed action bar | Home/Feed | P0 | Core social loop |
| Offline connectivity banner | Shell/Home | P0 | Trust when network fails |
| Pull-to-refresh or explicit refresh on feed | Home | P0 | Recovery without killing app |
| Unify Saved IA | Home + Bookmarks | P0 | Reduce confusion |
| Locale list = ARB coverage | Language | P0 | Avoid broken-language promise |
| Estimated reading time | Full story | P1 | Scanability |
| Bookmark undo snackbar | Feed | P1 | Error forgiveness |
| Search API-backed filters + suggestions | Search | P1 | Result quality |
| Unread badge wiring | Alerts nav | P1 | Habit loop |
| Skeleton on search/bookmarks/history | Multiple | P1 | Perceived performance |
| Progressive images (fade + placeholder) | Feed hero | P1 | Less pop-in |
| Autofill OTP | OTP | P1 | Friction ↓ |
| Hide stub Profile stats | Profile | P1 | Credibility |
| Quarantine/remove unrouted features from ship path | Ads/etc. | P1 | Maintainability |
| Dynamic type stress-test / clamp | Story body | P1 | A11y |
| Haptics on breaking banner | Breaking | P2 | Polish |
| Voice search | Search | P2 | Optional |
| Related stories strip | End of story | P2 | Retention |
| Reading progress for long bodies | Story | P2 | If fit-layout fails |
| Semantic live regions on page change | Feed | P1 | Screen readers |

---

# PHASE 4 — FLUTTER ENGINEERING REVIEW

## Issue — Feed rebuild surface

## Why it matters
`PageTurnFeed` watches full `feedProvider`; any feed state change can rebuild the `PageView`.

## Recommended solution
Split selectors: articles list vs loading flags; use `select` on Riverpod watches; keep `PageController` stable across refreshes.

## UX impact
Fewer janks during loadMore/prefetch.

## Engineering impact
Medium; localized to feed providers/widgets.

## Files affected
`page_turn_feed.dart`, `content_providers.dart`

## Risks
Stale UI if selectors miss fields.

## Testing
Feed IT + unit notifier tests; scroll while loadMore.

## Acceptance criteria
Page index preserved across loadMore; no full PageView remount.

---

## Issue — Dual bookmark data paths

## Why it matters
Home Saved tab, Bookmarks page, and `bookmarkedIdsProvider` / sqflite / API can diverge.

## Recommended solution
Single `BookmarksRepository` façade already intended — enforce one read model for UI lists; migrate all screens to it.

## UX impact
Consistent Saved counts.

## Engineering impact
Medium.

## Files affected
`bookmarks_page.dart`, `home_page.dart` `_ReadLaterTab`, `bookmarks_repository_impl.dart`

## Risks
Guest local vs server sync races.

## Testing
Bookmark toggle IT; guest + auth cases.

## Acceptance criteria
One toggle updates all surfaces within one frame + sync.

---

## Issue — Search filter state not clearly bound to API

## Why it matters
Local `_selectedCategories` may not affect repository query → user distrust.

## Recommended solution
Pass filters into `SearchNotifier.search(...)`; disable chips until wired or label “Coming soon”.

## UX impact
Honest UI.

## Engineering impact
Low–medium.

## Files affected
`search_page.dart`, `content_providers.dart`, `api_content_repository.dart`

## Risks
API may lack district filter — degrade gracefully.

## Testing
Widget test filter → query params.

## Acceptance criteria
Documented behavior matches network calls.

---

## Issue — Provider / dispose safety

## Why it matters
Past IT failures: dispose after navigation, BreakingNews double-dispose.

## Recommended solution
Keep `mounted` / request-id cancellation patterns; audit listeners in banners.

## UX impact
Crash-free navigation.

## Engineering impact
Low ongoing discipline.

## Files affected
`breaking_news_banner.dart`, `breaking_news_service.dart`, feed notifier

## Risks
None if minimal.

## Testing
Full `npm run test:flutter-user:integration`

## Acceptance criteria
37/37 remains green after changes.

---

## Issue — Image loading strategy

## Why it matters
Hero images dominate viewport; pop-in feels cheap.

## Recommended solution
Standardize on `AppImage` + `cached_network_image` with memory/disk cache sizes; fade-in; error placeholder.

## UX impact
Premium feel.

## Engineering impact
Low.

## Files affected
`app_image.dart`, `fit_story_content.dart`, story header

## Risks
Memory on low-end devices — cap cache.

## Testing
Golden + manual scroll 50 stories.

## Acceptance criteria
No blank flash &gt;100ms after first paint of URL.

---

## Issue — Dead feature modules

## Why it matters
Increase review surface, confuse contributors, risk accidental shipping.

## Recommended solution
Move to `lib/features/_experimental/` or document “not in router”; exclude from release QA scope.

## UX impact
Indirect (focus).

## Engineering impact
Low (move) / none (docs).

## Files affected
ads, gamification, polls, sports, `story_detail_page.dart`

## Risks
None if not imported.

## Testing
Compile + router inventory test.

## Acceptance criteria
Router inventory test lists only ship screens.

---

# PHASE 5 — PERFORMANCE REVIEW

| Target | Current posture | Optimization |
|--------|-----------------|--------------|
| Fast startup | Splash + Hive + prefs | Defer non-critical init; don’t await network on splash |
| Smooth scroll / page-turn | Transformer + full story layout | Avoid rebuild of offscreen pages; `AutomaticKeepAliveClientMixin` carefully; keep page builders light |
| 60 FPS animations | Header + page turn | Honor reduce-motion; avoid blur/shadow during swipe |
| Reduced rebuilds | Riverpod watch breadth | `ref.watch(provider.select(...))` |
| Memory | Cached images + PageView | Limit cache; dispose controllers; don’t keep all story bodies in memory — prefetch window already exists |
| Feed rendering | FitStoryContent | Precompute text layout sparingly; avoid sync JSON in build |
| Pagination | loadMore near end | Prefetch already; debounce loadMore; cancel stale |
| Caching | Hive TTL + Dio | Ensure feed cache key includes guest vs userId |
| API calls | Risk of duplicate category/feed | Dedupe in notifier with request id (partially present) |

**Explain:** Immersive feeds are GPU/CPU heavy because each page is a full article. Winning strategy is **windowed work** (prefetch N±2), **stable controllers**, **selector-based rebuilds**, and **image cache budgets** — not replacing the UX.

---

# PHASE 6 — ACCESSIBILITY REVIEW

| Check | Finding | Action |
|-------|---------|--------|
| Semantic labels | Partial (`AppButton`, bookmark/like, news_card) | Add labels to header handle, page dots, share/comment |
| Screen reader | Page-turn not announced | Announce “Story {i} of {n}: {title}” on page change |
| Dynamic text | Regional +1sp only | Test 200% text; ensure FitStoryContent doesn’t overflow unusable |
| Contrast | Brand red on white generally OK; yellow badge on dark needs verify | Audit badge contrast AA |
| Focus order | Web/desktop | Ensure tab order login → OTP → shell |
| Touch targets | Tokens min 44 | Verify header handle hit area ≥44 (visual 4px bar is too small — expand hit slop) |
| Keyboard | Web | Arrow keys for next/prev story (P2) |

---

## Issue — Header drag handle hit target

## Why it matters
4px visual handle with 28px area may still fail Fitts’s law / a11y.

## Recommended solution
Minimum 44×44 hit target; larger visual cue on first launches.

## UX impact
Users can reveal chrome.

## Engineering impact
Trivial.

## Files affected
`home_page.dart`

## Risks
None.

## Testing
Semantics + tap integration.

## Acceptance criteria
VoiceOver focuses “Show menu”; tap succeeds reliably.

---

# PHASE 7 — CONSISTENCY REVIEW

| Pattern | Status | Action |
|---------|--------|--------|
| Spacing | Tokens exist | Ban raw `EdgeInsets.all(13)` in new code; lint optional |
| Typography | DM Sans / JetBrains named | Bundle fonts or fall back documented |
| Animations | `AppDurations` / `AppMotion` | Use everywhere (breaking banner included) |
| Dialogs | `AppDialog` | Profile sign-out uses it — keep |
| Sheets | `AppBottomSheet` / `story_action_sheet` | Standardize share/more |
| Snackbars | `AppSnackbar` | All errors/success through it |
| Icons | `AppIcons` + Material | Prefer `AppIcons` for semantic actions |
| Loading | `AppLoadingView` / skeleton | Search/bookmarks/history align |
| Buttons | `AppButton` | Avoid raw `ElevatedButton` in ship screens (Bookmarks still has some) |
| Empty copy | Mixed strings | Route through `AppEmptyStates` + l10n keys |

---

# PHASE 8 — IMPLEMENTATION ROADMAP

Do **not** implement until explicitly asked for Phase 9.  
Order optimized for user impact / risk.

## Wave A — Discoverability & trust (3–5 days)

| # | Item | Pri | Reason | User impact | Effort | Risk | Files | Deps | Tests | Est. |
|---|------|-----|--------|-------------|--------|------|-------|------|-------|------|
| A1 | Gesture coach mark (once) | P0 | Hidden chrome | High | S | Low | `home_page.dart`, prefs | prefs key | Widget + IT | 0.5d |
| A2 | Expand header hit target + label | P0 | A11y/discover | High | XS | Low | `home_page.dart` | — | Semantics | 0.25d |
| A3 | Offline banner | P0 | Honesty | High | S | Low | shell or home, `network_info` | connectivity | Widget | 0.5d |
| A4 | System share on feed | P0 | Core loop | High | S | Low | `page_turn_feed.dart` | share_plus | Unit mock | 0.5d |
| A5 | Locale list = ARB only | P0 | Quality | Med | S | Low | language pages, `l10n.dart` | ARBs | Widget | 0.5d |
| A6 | Hide Following stub | P1 | Trust | Med | XS | None | `profile_page.dart` | — | Widget | 0.1d |

## Wave B — Feed reliability & polish (3–4 days)

| # | Item | Pri | Effort | Risk | Files | Tests | Est. |
|---|------|-----|--------|------|-------|-------|------|
| B1 | Feed refresh affordance | P0 | S | Med | `page_turn_feed.dart`, feed notifier | IT refresh | 0.75d |
| B2 | Riverpod `select` on feed | P1 | M | Med | feed widgets/providers | Unit + IT | 1d |
| B3 | Bookmark undo snackbar | P1 | S | Low | feed actions | Widget | 0.5d |
| B4 | Image fade/placeholder standard | P1 | S | Low | `app_image`, fit story | Manual | 0.5d |
| B5 | Reading time estimate | P1 | S | Low | `full_story_page` / header | Unit | 0.5d |

## Wave C — Search / alerts / comments (3–4 days)

| # | Item | Pri | Effort | Files | Tests | Est. |
|---|------|-----|--------|-------|-------|------|
| C1 | Wire or hide search filters | P1 | M | search_* , providers | Widget | 1d |
| C2 | Unify empty/loading copy | P1 | S | search, bookmarks | Widget | 0.5d |
| C3 | Unread badge provider | P1 | M | nav, notifications | Widget | 0.75d |
| C4 | Comments optimistic post | P1 | M | comments providers/UI | Unit | 1d |
| C5 | OTP autofill hints | P1 | XS | `otp_page.dart` | Widget | 0.25d |

## Wave D — Consistency / debt (2–3 days)

| # | Item | Pri | Effort | Files | Tests | Est. |
|---|------|-----|--------|-------|-------|------|
| D1 | Replace raw buttons with `AppButton` | P1 | S | bookmarks etc. | Widget | 0.5d |
| D2 | Quarantine unrouted features | P1 | S | features/* | Compile | 0.5d |
| D3 | Settings toggle persist or remove | P1 | M | settings | Unit | 1d |
| D4 | Fonts in pubspec or doc fallback | P2 | S | pubspec | Visual | 0.5d |
| D5 | A11y live region on page change | P1 | S | page_turn_feed | Manual SR | 0.5d |

## Wave E — Verification gate (ongoing)

After each wave:

```bash
cd apps/flutter_user && flutter test
npm run test:flutter-user:integration   # expect 37/37
# Manual: guest browse, OTP, share, offline airplane mode, VoiceOver sample
```

Update `apps/flutter_user/PRODUCTION_READINESS.md` **only with evidence**.

**Still not store-ready** without signing, crash reporting, and device QA — call that out after every wave.

---

# PHASE 9 — IMPLEMENTATION

**Status:** Waiting for explicit go-ahead.

When approved, execute **Wave A → B → C → D** one item at a time, re-run tests after each, no architecture breaks.

---

# TOP 10 RECOMMENDATIONS (EXECUTIVE)

1. **First-run coach mark** for swipe + reveal header  
2. **System share** from story action bar  
3. **Offline banner**  
4. **Feed refresh** affordance  
5. **Unify Saved** information architecture  
6. **Locales with ARBs only** (or finish ARBs)  
7. **Riverpod select** to cut feed rebuilds  
8. **Unread badge** on Alerts  
9. **Quarantine dead features**  
10. **Expand header hit target** + semantics  

---

# APPENDIX — REVIEW METHOD

Audited against live code paths: `home_page.dart`, `page_turn_feed.dart`, `full_story_page.dart`, `login_page.dart`, `search_page.dart`, design system tokens, a11y/haptics grep, and `docs/FLUTTER_USER_AND_BACKEND_REFERENCE.md`.

**Certification:** NEEDS WORK — do not claim world-class until Waves A–B land and integration suite stays green.
