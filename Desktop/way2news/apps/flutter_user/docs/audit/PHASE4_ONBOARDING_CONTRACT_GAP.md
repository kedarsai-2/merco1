# Phase 4 Onboarding Contract Gap

Date: 2026-07-27

The redesigned onboarding stores language, district, topic interests, and the
notification choice locally in `SharedPreferences`.

Known backend gap:

- There is no confirmed API contract for synchronizing onboarding district or
  topic-interest preferences to the backend.
- The authenticated feed request currently calls `GET /feed` with `userId` and
  `limit`; it does not send onboarding district or interest choices.
- The public content feed request currently calls `GET /articles` with publish
  status, limit, cursor, and optional category id; it does not receive a district
  preference from onboarding.

Phase 4 intentionally does not add preference-sync endpoints, query parameters,
or request bodies. Product copy must not claim that onboarding topics or district
personalize the feed until the backend contract exists and the feed consumes
those saved choices.

