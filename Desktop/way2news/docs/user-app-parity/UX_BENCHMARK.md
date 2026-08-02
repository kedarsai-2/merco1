# NexVaani UX Benchmark

Per-screen UX scoring (1–5, higher is better) as of 2026-08-01, after the Phase 5
UX fixes in this session. Scores reflect the reader app (`apps/flutter_user`).

Dimensions: Information hierarchy (IH), Readability (RD), Navigation clarity (NC),
Touch targets (TT), Loading behaviour (LB), Empty states (ES), Dark mode (DM),
Accessibility (AX). Max per screen = 40.

| Screen | IH | RD | NC | TT | LB | ES | DM | AX | Total |
|--------|----|----|----|----|----|----|----|----|-------|
| Home feed (vertical reader) | 5 | 5 | 4 | 5 | 5 | 4 | 5 | 4 | 37 |
| Article detail | 5 | 5 | 5 | 5 | 4 | 4 | 5 | 4 | 37 |
| Search | 4 | 4 | 5 | 5 | 4 | 5 | 5 | 4 | 36 |
| Bookmarks | 4 | 5 | 5 | 5 | 4 | 5 | 5 | 4 | 37 |
| Profile | 4 | 4 | 4 | 5 | 4 | 4 | 5 | 4 | 34 |
| Onboarding | 5 | 5 | 5 | 5 | 4 | 4 | 5 | 4 | 37 |
| Notifications | 4 | 4 | 5 | 5 | 4 | 5 | 5 | 4 | 36 |

## Findings and recommended fixes

### Home feed — 37/40
- Strengths: one full story per screen (excellent hierarchy), page-turn reader with
  custom physics, skeleton loader (`FeedSkeleton`), breaking band, screen-reader
  announcements on page change.
- NC (4): overlaid action affordances can compete with the "flip up" gesture for
  first-time users. Fix (done this session): reading-position resume + clearer page
  label; recommend a one-time coach mark (future).
- ES (4): empty feed uses `FeedStateView`; illustration is generic. Recommend a
  location-aware empty message ("No stories yet in <district>").
- AX (4): announcements present; ensure action buttons expose semantic labels
  (tracked in `UX_ISSUES_AND_FIXES.md`).

### Article detail — 37/40
- Strengths: readable typography, reactions/share/report, related stories.
- LB (4): related-stories section lacks its own skeleton. Recommend inline skeleton.
- ES/AX (4): correction/report entry points good; verify contrast on secondary meta.

### Search — 36/40
- Strengths: suggestions, history, filters, strong empty state.
- IH (4): filter chips can crowd on small widths — recommend horizontal scroll with
  fade edges.
- LB (4): add result-list skeleton while querying.

### Bookmarks — 37/40
- Strengths: compact cards, good empty state, offline reads.
- IH/LB (4): add a subtle "available offline" indicator per saved item.

### Profile — 34/40 (lowest)
- IH (4): settings entries are a flat list; group into Account / Reading / Location /
  About for scannability.
- NC (4): add the new Location (mandal/locality) entry near District.
- LB/ES/AX (4): ensure loading and signed-out states are explicit.

### Onboarding — 37/40
- Strengths: stepped scaffold, Telugu/English copy, progress indicator, resume path.
- ES (4): mandal/locality steps show a clear empty/skip state when no data is seeded
  (added this session).
- LB (4): show a skeleton while mandal/locality lists load.

### Notifications — 36/40
- Strengths: unread badge, deep links, good empty state.
- IH (4): group by day for long lists.
- LB (4): add list skeleton.

## Overall
- Average total: ~36.3 / 40 — strong, ship-quality baseline.
- Lowest-scoring surface: Profile (grouping + new location entry).
- Highest leverage fixes: per-section skeletons, Profile grouping, location-aware
  empty states. Detailed, file-level items in `UX_ISSUES_AND_FIXES.md`.
