# Phase 7 Alerts And Saved Stories Contract Gaps

Date: 2026-07-27

Implemented capabilities:

- Alerts are loaded from the existing notifications repository contract.
- Alert deep links use `articleId` when the notification payload includes it.
- Saved stories use the existing bookmark ID set and fetch article details
  through the existing content repository.
- Cached saved-story rendering is supported only when the local `articles`
  table already contains a full article for the saved ID.

Known gaps not invented in Phase 7:

- The current API repository documents notification list/create only and does
  not expose a confirmed read-state endpoint. Mark-one and mark-all-as-read are
  hidden unless `NOTIFICATION_READ_SYNC_ENABLED` is enabled for a build that
  wires a real server read-sync contract.
- Bookmarks are stored as article IDs in shared preferences. Saving a story does
  not persist a full article snapshot by itself.
- Full offline saved-story storage needs a data-model contract that writes
  article detail snapshots, freshness/expiry metadata, and bookmark sync status
  together when a story is saved. Phase 7 does not fake offline availability
  from an ID-only bookmark.
