# NexVaani Differentiation Roadmap

Planning-only document (no implementation in this session). Seven differentiators
that move NexVaani beyond Way2News parity toward a trust-first, hyperlocal reader.

Each entry follows a fixed spec template. Effort: S (<1wk), M (1–2wk), L (3–4wk),
XL (>1mo). Priority: P1 (next), P2 (soon), P3 (later).

---

## 1. Trust Card — P1 · Effort M
- **User problem:** Readers can't quickly judge whether a story's source is
  reliable or has a correction history.
- **UX:** An expandable "Trust" strip on the story card showing source identity,
  verified badge, correction count, and links to supporting sources.
- **Data source:** `articles.publisher_id` + a new `sources` table (identity,
  verified flag) + existing `article_corrections`.
- **API:** `GET /articles/:id/trust` → `{ source, verified, correctionCount, supportingLinks[] }`.
- **Persistence:** server-computed; cache 5 min client-side.
- **Authorization:** public read; editors manage source verification.
- **Offline:** last-seen trust snapshot cached with the article.
- **Analytics:** `trust_card_expanded { articleId, sourceId }`.
- **Accessibility:** verified state exposed as text + semantics, not colour only.
- **Localization:** all labels via l10n; source names not translated.
- **Abuse/security:** verification is editor-only; supporting links sanitized/allow-listed.
- **Success metric:** +10% story dwell time on stories where the card is expanded.

## 2. Why this story — P1 · Effort S
- **User problem:** Personalized feeds feel opaque ("why am I seeing this?").
- **UX:** A one-line "Why this story" chip ("Your district · Telugu · Politics")
  with an inline "Adjust" that opens preference toggles.
- **Data source:** the personalization signals already sent to `/feed`
  (language, interests, district/mandal/locality).
- **API:** none new — the feed response echoes the matched signals per article.
- **Persistence:** device preferences (existing `PreferencesStorage`).
- **Authorization:** none.
- **Offline:** fully local (signals are on-device).
- **Analytics:** `why_this_story_opened`, `preference_adjusted_from_feed`.
- **Accessibility:** chip is a labelled button; adjust sheet is focus-trapped.
- **Localization:** signal labels localized.
- **Abuse/security:** none.
- **Success metric:** +5% preference-update rate; lower "not interested" taps.

## 3. Local Impact — P2 · Effort L
- **User problem:** Readers want to know how a story affects *them* locally.
- **UX:** An "In your area" block: relevant deadlines, closures, official actions
  tied to the reader's district/mandal.
- **Data source:** `articles.mandal_id`/`locality_id` + a new `local_impacts`
  table (type, date, area).
- **API:** `GET /feed/local-impact?mandalId=&localityId=`.
- **Persistence:** server; cached per area for the day.
- **Authorization:** public read; editors author impacts.
- **Offline:** last impact list cached per area.
- **Analytics:** `local_impact_viewed { mandalId }`.
- **Accessibility:** dates/areas as text; no colour-only encoding.
- **Localization:** fully localized including date formats.
- **Abuse/security:** editor-authored only; official links allow-listed.
- **Success metric:** +15% engagement on hyperlocal readers.

## 4. News modes (Quick / Context / Listen) — P2 · Effort L
- **User problem:** One format doesn't fit every moment (skim vs. deep vs. audio).
- **UX:** A mode switch on the story: Quick (current flip summary), Context
  (background + timeline), Listen (TTS/audio).
- **Data source:** existing article body; new `article_timeline` for Context;
  TTS for Listen (on-device first).
- **API:** `GET /articles/:id/context` → `{ background, timeline[] }`.
- **Persistence:** preferred mode in device prefs.
- **Authorization:** public.
- **Offline:** Quick + cached Context offline; Listen needs on-device TTS.
- **Analytics:** `news_mode_selected { mode }`, `listen_completed`.
- **Accessibility:** Listen mode itself is an accessibility win; ensure controls labelled.
- **Localization:** TTS voice per language; timeline localized.
- **Abuse/security:** none.
- **Success metric:** +8% completion rate; Listen adoption among commuters.

## 5. Smart daily briefing — P1 · Effort M
- **User problem:** Readers want a fast morning/evening catch-up.
- **UX:** A twice-daily briefing card: local + state + national summary with taps
  through to underlying stories.
- **Data source:** feed ranking + summaries; new `briefings` table (edition, area).
- **API:** `GET /briefing?slot=morning|evening&district=`.
- **Persistence:** server-generated per area/slot; cached client-side.
- **Authorization:** public; personalized when authed.
- **Offline:** last briefing cached.
- **Analytics:** `briefing_opened { slot }`, `briefing_story_tapped`.
- **Accessibility:** summaries as readable text; each item a labelled link.
- **Localization:** fully localized.
- **Abuse/security:** summaries link only to published articles.
- **Success metric:** DAU lift from briefing push at 7am/7pm.

## 6. Follow entities — P2 · Effort M
- **User problem:** Readers want ongoing updates on specific districts, topics,
  departments, or teams — not just a static feed.
- **UX:** "Follow" on districts/topics/departments/teams with per-entity
  notification controls; a "Following" tab.
- **Data source:** new `follows` table (userId, entityType, entityId) + extends
  the existing interests model.
- **API:** `POST/DELETE /follows`, `GET /follows`, `GET /feed?followedOnly=true`.
- **Persistence:** server; mirrored locally.
- **Authorization:** JWT.
- **Offline:** follow list cached; toggles queue when offline.
- **Analytics:** `entity_followed { type, id }`.
- **Accessibility:** follow buttons expose pressed/labelled state.
- **Localization:** entity type labels localized.
- **Abuse/security:** rate-limit follow churn; validate entity ids.
- **Success metric:** retention lift among users following >=3 entities.

## 7. Misinformation resistance — P1 · Effort L
- **User problem:** Readers need protection from and signals about disputed info.
- **UX:** Correction banners, source transparency, "disputed" labels, and a fast
  one-tap report on every story.
- **Data source:** `article_corrections`, new `article_disputes` table, existing
  report flow.
- **API:** `GET /articles/:id/disputes`, `POST /articles/:id/report`.
- **Persistence:** server; disputed state cached with article.
- **Authorization:** public read; editors set dispute/correction; users report.
- **Offline:** disputed/correction state cached with the article snapshot.
- **Analytics:** `dispute_label_shown`, `story_reported { reason }`.
- **Accessibility:** disputed state is text + icon + semantics, never colour only.
- **Localization:** labels localized; correction text authored per language.
- **Abuse/security:** report rate-limiting; editor-only dispute setting;
  audit log of corrections.
- **Success metric:** reduced shares of later-corrected stories; report latency.

---

## Recommended immediate three (P1, best leverage now)
1. **Why this story** (Effort S) — cheapest, reinforces the personalization work
   just shipped, and directly improves preference tuning.
2. **Trust Card** (Effort M) — anchors the trust-first brand and reuses the
   existing corrections data.
3. **Smart daily briefing** (Effort M) — strongest retention/DAU lever and reuses
   the ranked feed already in place.
