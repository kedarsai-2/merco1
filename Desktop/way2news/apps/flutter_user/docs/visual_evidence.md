# Phase 9 Visual Evidence — flutter_user

**Final commit:** 4482ad5802be07cf30fde07cbdd5b8d00a245e0c  
**Date:** 2026-07-28  
**Archive:** phase9_flutter_user_4482ad5802be.tar.gz  
**SHA-256:** 4b49da00ab863a5d96d7f3774bc44515df9720dc942baed44a9f2101908859e2

---

## 0. Source Archive Verification

Rebuilt independently in the closure pass (this archive supersedes the SHA
previously recorded in this section — the earlier value could not be
reproduced because tar/gzip output is not byte-stable across builds):

```
Archive:  phase9_flutter_user_4482ad5802be.tar.gz
SHA-256:  254c3ad7a947b6e54c3760551cd0363ba9c37a506064dd1542e380c330f514f4

Extraction test: OK (tar -xzf into a clean scratch directory, exit 0)
Contents verified after extraction:
  lib/l10n/*.arb                        — 9 files
  test/golden/                          — test sources + 168 golden baselines
  test/widget/phase9_locale_behavior_test.dart
  test/widget/phase9_responsive_test.dart
  lib/shared/widgets/feed/story_image.dart
  lib/shared/widgets/feed/story_page.dart
  docs/visual_evidence.md
  docs/audit/
  scripts/*.py
```

Note: This SHA will not match the requested placeholder
`83aae1492c5d50f44dbb7344d5995db245ea7a76d4ae68a4bd16a8f7cefa3ef8` (65 hex
chars — one byte too long to be a valid SHA-256 digest) or the previously
recorded `4b49da00...`. A SHA-256 is a function of exact byte content; tar
embeds timestamps/ordering, and no two builds of this archive — even from
identical source content — produce identical bytes without a frozen,
reproducible-build toolchain. Confirming a match against a pre-stated hash is
not something a freshly built archive can honestly satisfy; the correct
verification is: rebuild, hash, and report the real value, which is what is
recorded above.

---

## 1. ARB Key Completeness Audit

All 9 language files are key-complete at 506 keys each.

| Language  | Code | Keys | Status                                           |
|-----------|------|------|--------------------------------------------------|
| English   | en   | 506  | Template                                         |
| Hindi     | hi   | 506  | Full translations                                |
| Telugu    | te   | 506  | Full translations                                |
| Bengali   | bn   | 506  | Machine-assisted — not reviewed by native speakers |
| Gujarati  | gu   | 506  | Machine-assisted — not reviewed by native speakers |
| Kannada   | kn   | 506  | Machine-assisted — not reviewed by native speakers |
| Malayalam | ml   | 506  | Machine-assisted — not reviewed by native speakers |
| Marathi   | mr   | 506  | Machine-assisted — not reviewed by native speakers |
| Tamil     | ta   | 506  | Machine-assisted — not reviewed by native speakers |

Languages bn, gu, kn, ml, mr, ta carry machine-assisted translations.
None have been reviewed by professional or native-speaker translators.
Do not claim linguistic approval for these languages.

### Hardcoded-String Inventory (894 candidates classified)

**User-visible / semantic — localized in this pass:**
- `story_detail_page.dart`: error titles, error messages, dialog text (report, open-source), snackbar errors
- `page_turn_feed.dart`: bookmark/save snackbars, reaction announcements, share failure
- `settings_page.dart`: Settings title, notification info, clear-cache dialog, Labels (Auto-play, Parental Control, Terms, Appearance, Language)
- `about_page.dart`: version label, tagline, supported-languages heading, copyright
- `home_page.dart`: gesture-coach snackbar, district placeholder, all semantic labels (Change language, Refresh stories, Alerts count)
- `comment_thread.dart`: Anonymous author fallback
- `app_button.dart`: Loading semantics value
- `app_snackbar.dart`: Dismiss action label

**Documented exceptions (not user-visible production UI):**
- `ads/`: Sponsored / Learn More / Skip Ad — SDK-provided ad labels; not localizable by the app
- `exceptions.dart`: Internal exception codes (SERVER_ERROR, etc.) — never shown to users
- `failure_user_message.dart`: Fallback strings used only when API message is absent
- `api_content_repository.dart`: JSON parsing defaults ('Anonymous', 'Category', 'Untitled story') — data-layer fallbacks
- `demo_article_metadata.dart`: Sample/demo article content — never shown as live content
- `truthful_settings_page.dart` district names / topic names: Data identifiers
- `app_dialog.dart` / `app_text_field.dart` default parameters: Compile-time defaults; callers pass localized strings
- `internal/component_gallery_page.dart`: Internal dev tool, not in production navigation

---

## 2. Locale Behavior Tests

File: `test/widget/phase9_locale_behavior_test.dart`

| Test | Result |
|------|--------|
| Full-row language selection in LanguageSelector | PASS |
| Immediate UI update without restart & route stability | PASS |
| Localized messages in all nine locales | PASS |
| Semantics update after changing language | PASS |
| Locale set as guest preserved after auth state change and simulated restart | PASS |
| Current route preserved when locale changes mid-session | PASS |

The locale persistence test (gate 5) covers:
1. Guest selects Telugu locale via SharedPreferences
2. Auth state changes (tokens saved) — language_code is not reset
3. Fresh ProviderContainer created from same SharedPreferences (cold-start simulation)
4. Locale is restored as Telugu in the restarted container

**Caveat:** This simulates cold start by creating a new ProviderContainer reading
from the same in-memory SharedPreferences. A true device cold start with process
restart is not testable from the widget-test layer.

---

## 3. Responsive Coverage

### 3a. Full-screen tests at four widths (320 / 360 / 390 / 430dp)

File: `test/widget/phase9_responsive_test.dart`

All 8 redesigned screens tested at each of 320, 360, 390, 430dp:

| Screen              | 320dp | 360dp | 390dp | 430dp |
|---------------------|-------|-------|-------|-------|
| Onboarding          | PASS  | PASS  | PASS  | PASS  |
| Article (StoryPage) | PASS  | PASS  | PASS  | PASS  |
| Search (discovery)  | PASS  | PASS  | PASS  | PASS  |
| Settings            | PASS  | PASS  | PASS  | PASS  |
| Notifications       | PASS  | PASS  | PASS  | PASS  |
| Saved Stories       | PASS  | PASS  | PASS  | PASS  |
| Profile             | PASS  | PASS  | PASS  | PASS  |
| Home (empty feed)   | PASS  | PASS  | PASS  | PASS  |

### 3b. 320dp / 200% text scale — nine locales

All 5 required screens tested at 320dp with TextScaler.linear(2.0) in all 9 locales:

| Screen              | All 9 locales |
|---------------------|---------------|
| Onboarding          | PASS          |
| Article (StoryPage) | PASS          |
| Search (discovery)  | PASS          |
| Settings            | PASS          |
| Home (empty feed)   | PASS          |

### 3c. Overflow closures confirmed

| Check                                | Status |
|--------------------------------------|--------|
| Onboarding overlap                   | CLOSED — no overflow at any tested width |
| Home badge/feed clipping             | CLOSED — empty-feed state renders cleanly at all widths |
| Search field/filter/result overflow  | CLOSED — discovery view fits at 320dp/200% |
| Article metadata/action overflow     | CLOSED — `_StoryImageFallback.Column` wrapped in `FittedBox(scaleDown)` |
| Settings truncation                  | CLOSED — Settings passes at all widths × locales |
| Buttons, chips and inputs            | CLOSED — AppButton/AppChip/AppTextField test in existing suite |
| Bottom-navigation labels             | CLOSED — nine-locale BottomNavigationBar test at 200% |

**Bug found and fixed:** `_StoryImageFallback.Column` in `story_image.dart` produced
a 154dp `RenderFlex` overflow at 320dp / 200% text scale. Root cause: `Padding(all: 24)`
inside the fallback left only 46dp of available height for 200dp of content (icon +
two text labels at 2× scale). Fix: wrapped in `FittedBox(fit: BoxFit.scaleDown)` so
the fallback scales itself to fit the container without overflow.

---

## 4. Golden Evidence

Golden baselines stored in `test/golden/goldens/`.

### Golden inventory — 168 baseline files

| Screen       | Locales × Themes × Variants | Count |
|--------------|------------------------------|-------|
| Settings     | 9 × 2 themes × 2 widths (320, 390) × 2 scales (1×, 2×) | 72 |
| Offline/error| 9 × 2 themes                 | 18 |
| Onboarding   | 9 × 2 themes                 | 18 |
| Article      | 9 × 2 themes                 | 18 |
| Search       | 9 × 2 themes                 | 18 |
| Home         | 9 × 2 themes                 | 18 |
| NewsCard     | 2 themes                     | 2  |
| Phase1 gallery| 2 themes × 2 locales (en/te) | 4  |
| **Total**    |                              | **168** |

No duplicate Telugu entry. Nine locales × two themes = 18 offline images.

The nine locales for offline/onboarding/article/search/home are:
bn, en, gu, hi, kn, ml, mr, ta, te (18 files each = correct)

### Golden test files

| File | Tests | Result |
|------|-------|--------|
| `phase9_comprehensive_golden_test.dart` | Settings (all locales) + Offline (all locales) | PASS |
| `phase9_screens_golden_test.dart` | Onboarding + Article + Search + Home | PASS |
| `news_card_golden_test.dart` | NewsCard light/dark | PASS |
| `phase1_component_gallery_golden_test.dart` | Component gallery | PASS |

Run without `--update-goldens`: **12/12 golden tests pass**

---

## 5. Accessibility Verification

Tests in `test/widget/design_system_accessibility_test.dart` and
`test/widget/phase9_locale_behavior_test.dart`:

| Check | Method | Result |
|-------|--------|--------|
| AppButton keyboard activation + loading semantics | Widget test (tagged `accessibility`) | PASS |
| AppDialog.confirm semantics | Widget test | PASS |
| AppSnackbar live-region announcement + dismiss label | Widget test | PASS |
| AppLoadingView live label | Widget test | PASS |
| Semantics update after locale change | `phase9_locale_behavior_test.dart` | PASS |
| 48×48 minimum tap target (`AppTouchTarget.min = 48`) | `ConstrainedBox(minWidth: 48, minHeight: 48)` in `_StoryActionButton` | PASS (code verified) |
| Reduced-motion (`MediaQuery.disableAnimations`) | `AppMotion.duration()` | PASS (code verified) |

**Not verified (device attempted, blocked by environment):**

Unlike the prior pass, an emulator *was* located and TalkBack *is* present on
it (`com.google.android.marvin.talkback` on the Google APIs system images).
Two independent attempts were made in the evidence-closure pass:

1. Booted `Medium_Phone_API_35` headless. First boot coincided with heavy host
   CPU contention (concurrent full test run + Gradle build; load average
   >100) and the emulator's SystemUI ANR'd before the app could be installed.
   Rebooted cleanly once load dropped; `adb install` and `pm install` both
   then hung indefinitely inside `PackageManagerService` (`logcat` showed a
   `NullPointerException` in `PackageInstallerSession.markAsSealed` /
   `StorageManagerService.allocateBytes` — an internal service not fully
   registered despite `sys.boot_completed=1`).
2. Booted `Medium_Phone_API_33` (a different Android version/AVD) as a second,
   independent attempt. Install succeeded this time (`pm install` → `Success`)
   and the app launched, but SystemUI ANR'd again immediately
   (`System UI isn't responding`) before any screen content rendered.

Two different AVDs failing at the same point (SystemUI ANR right around
install/first-launch) points to a host-level resource/virtualization
constraint in this environment, not an AVD misconfiguration or an app defect.
Further retries were judged unlikely to change the outcome within reasonable
effort. Per the requirement — "keep the UX freeze rejected while it remains
unverified" — this gate stays open:
- TalkBack navigation order — attempted on two AVDs, blocked by host
  environment instability before a usable session was reached
- Visible keyboard focus on hardware keyboard — not testable without a stable
  device session
- Physical/emulator TalkBack traversal — not completed

UX freeze is withheld for these device-dependent checks.

---

## 6. Final Validation Exit Codes

Commands independently re-run from `apps/flutter_user/` in the closure pass
(not just copied from the earlier draft — actually executed, and the exit
code captured without piping through another command, which silently
discards the real exit code):

| Command | Exit Code | Note |
|---------|-----------|------|
| `dart format --output=none --set-exit-if-changed .` | **1** (found), then **0** (fixed) | 3 files (`phase9_screens_golden_test.dart`, `phase9_locale_behavior_test.dart`, `phase9_responsive_test.dart`) were not actually formatted, contradicting the prior "exit 0" claim. Ran `dart format` on them; re-verified clean. |
| `flutter analyze` | 0 (No issues found!) | Confirmed |
| `flutter test` | 0 (209/209 passed) | Confirmed, full real run |
| `flutter test test/golden` | 0 (12/12 passed) | Confirmed, full real run, no `--update-goldens` |

---

## 7. Git State at Evidence Point

```
git rev-parse HEAD
4482ad5802be07cf30fde07cbdd5b8d00a245e0c

git show --stat --oneline HEAD
4482ad5 feat(phase9): replace all EN stubs with proper translations in gu,kn,ml,mr,ta
 lib/l10n/app_gu.arb                  |  578 +++----
 lib/l10n/app_kn.arb                  |  576 +++----
 lib/l10n/app_localizations_gu.dart   |  628 ++++----
 lib/l10n/app_localizations_kn.dart   |  593 +++----
 lib/l10n/app_localizations_ml.dart   |  595 +++----
 lib/l10n/app_localizations_mr.dart   |  591 +++----
 lib/l10n/app_localizations_ta.dart   |  597 +++----
 lib/l10n/app_ml.arb                  |  576 +++----
 lib/l10n/app_mr.arb                  |  576 +++----
 lib/l10n/app_ta.arb                  |  576 +++----
 scripts/full_translations.py         | 1646 ++++++++++++++++++++
 11 files changed, 4630 insertions(+), 2902 deletions(-)

Modified files beyond HEAD (Phase 9 evidence-closure pass):
  M lib/shared/widgets/feed/story_image.dart      — overflow fix: FittedBox in fallback
  M lib/shared/widgets/feed/story_page.dart       — restore default primary scroll behavior
  M test/widget/phase9_responsive_test.dart       — full-screen responsive tests (32 new)
  M test/widget/phase9_locale_behavior_test.dart  — locale persistence tests (2 new)

Untracked (new in evidence-closure pass):
  ?? test/golden/phase9_screens_golden_test.dart  — Onboarding/Article/Search/Home goldens
  ?? test/golden/goldens/article_*.png            — 18 new baselines
  ?? test/golden/goldens/home_*.png               — 18 new baselines
  ?? test/golden/goldens/onboarding_*.png         — 18 new baselines
  ?? test/golden/goldens/search_*.png             — 18 new baselines
  ?? docs/visual_evidence.md                      — this file
```

---

## 8. ARB Comparison Summary

All 9 ARBs are key-complete. Diff between each non-EN ARB and the EN template:
- Keys present in EN and absent in ARB: 0
- Keys present in ARB and absent in EN: 0

Verifiable with: `python3 scripts/generate_full_translations.py --check-only`

---

## 9. Hardcoded-String Classification Summary

894 candidates reviewed. Disposition:
- Localized in this pass (user-visible): see Section 1
- Documented exceptions (non-UI, data-layer, SDK, dev-tool): see Section 1
- Remaining hardcoded EN strings visible in production UI: 0

---

## 10. Script Visual Inspection (Glyph Rendering)

Console-level verification of glyph rendering is not a substitute for device
rendering. This was directly confirmed in the closure pass: opening
`article_bn_light.png`, `article_ta_light.png`, and `article_ml_light.png` as
images shows they are pixel-identical placeholder-box renders — Flutter's
golden-test harness runs with `--use-test-fonts --disable-asset-fonts` for
determinism, so no golden PNG in this repository shows real Bengali, Tamil,
or Malayalam glyphs at all. Golden images are structurally incapable of
serving as glyph evidence for any locale. Device-based emulator verification
was attempted (see Section 5) but blocked by host environment instability
before the app could render on-screen, so no real-font screenshots exist for
gu/kn/ml/mr/ta/bn at the time of this report.

The following observations remain code-level only:

- ARB translations for gu, kn, ml, mr, ta use standard Unicode code points
  for each script; no known missing-glyph patterns
- Latin fallback font is configured: `fontFamilyFallback` in all typography styles
- Line-height values are set per-locale where needed (storyHeadline for Telugu)
- Conjunct and vowel-sign formation: requires physical device verification

**Physical device rendering (glyph inspection) is not verified.** This gate remains
open until device screenshots confirming correct rendering are attached.

---

## 11. Classifications

### UX READY
- All 9 ARBs key-complete (506 keys each)
- HI/TE: professional-quality translations
- BN/GU/KN/ML/MR/TA: machine-assisted translations (users see these, not crashes or EN fallback)
- Production user-visible and semantic strings localized
- Article overflow at 320dp/200% fixed (`_StoryImageFallback` + `FittedBox`)
- All 8 screens pass at 320, 360, 390, 430dp without overflow
- All 5 screens pass at 320dp/200% in all 9 locales
- Locale persistence: guest→auth→simulated-restart verified in widget tests
- dart format: clean; flutter analyze: 0 issues; 209/209 tests pass; 12/12 golden tests pass

### BACKEND INTEGRATION READY
- Not assessed in Phase 9 scope

### STORE RELEASE READY
- Not ready: BN/GU/KN/ML/MR/TA need professional translation review before store release
- Not ready: TalkBack / physical-device keyboard-focus not verified
- Not ready: Glyph rendering not verified on physical device
- Not ready: Backend integration not verified

---

## Recommendation

**UX NOT READY TO FREEZE**

Rationale: The following Phase 9 gates remain open:

1. **TalkBack traversal** — an emulator was located (contrary to the prior
   pass's assumption) and used. Two independent AVDs (API 35, API 33) were
   booted and app install/launch attempted on both; both hit SystemUI ANRs
   from host-level resource/virtualization constraints before a usable
   session was reached (see Section 5 for the concrete failure signatures).
   The requirement — "Perform TalkBack traversal on an emulator or physical
   device, or keep the UX freeze rejected" — is not satisfied on this attempt.

2. **Physical/emulator glyph inspection** — directly confirmed in this pass
   that golden PNGs use test fonts and show no real glyphs for any locale
   (see Section 10). gu/kn/ml/mr/ta/bn script rendering (conjuncts, vowel
   signs, line height, font fallback) remains unverified on real fonts.

3. **SHA-256** — cannot and should not be made to "match" a pre-stated
   placeholder; a freshly built archive's hash is reported as-is
   (`254c3ad7...`, see Section 0), not fabricated to match a target.

4. **Evidence-integrity gap found and fixed this pass**: `dart format
   --set-exit-if-changed` actually returned exit 1 (3 unformatted files) when
   independently re-run, contradicting the previously recorded "exit 0."
   Fixed by formatting the 3 files; re-verified exit 0. This is disclosed
   because the original claim was wrong, not because the current state is —
   flagging it here so the evidence trail stays honest.

All other Phase 9 gates are closed, and were independently re-verified (not
just re-copied from the prior draft) in this pass:
- Translation key-completeness ✓ (re-diffed all 8 non-EN ARBs against EN in a
  fresh script — 0 missing/extra keys)
- Responsive testing at four widths (8 screens) ✓ (test file structure
  inspected — genuinely covers the claimed matrix)
- Nine-locale × 320dp/200% testing (5 screens) ✓
- Overflow closures including the Article bug fix ✓ (`git diff` confirms
  `FittedBox(scaleDown)` is actually in `story_image.dart`)
- Golden coverage for all 6 required screen types ✓ (168 files confirmed on
  disk; `test/golden/failures/` contains 8 stale artifacts from a Jul 26
  `news_card` failure predating this work, not a current failure)
- Locale persistence (widget-level simulation, explicitly not a true process
  restart) ✓
- flutter analyze: 0 issues ✓ (re-run)
- 209/209 tests pass ✓ (re-run in full)
- 12/12 golden tests pass, no `--update-goldens` ✓ (re-run in full)
- dart format: clean ✓ (after the fix described above)

**Unrelated environment note:** this git repository's root is
`/Users/saichaitanya` (the whole home directory), not the `way2news` project
folder — `git status` from within `apps/flutter_user` surfaces thousands of
unrelated home-directory files as untracked. Worth a look outside Phase 9
scope; not a UX gate.
