# Phase 6 Search And Discovery Capability Gaps

Date: 2026-07-27

Implemented capabilities:

- Search uses the existing `GET /search` repository contract.
- Query suggestions use the existing `GET /search/suggestions` repository
  contract.
- Category suggestions use the existing categories repository contract.
- Recent searches are stored locally on device through the existing
  `search_history` table.

Known gaps not invented in Phase 6:

- No confirmed configured source for production trending topics is available in
  this app. Trending topics are not hardcoded.
- No backend search-history sync contract is available. Recent searches are
  local-only.
- No confirmed district suggestion/search filtering contract is exposed through
  the search repository. The search screen can suggest the user's saved district
  only when that local preference exists.
