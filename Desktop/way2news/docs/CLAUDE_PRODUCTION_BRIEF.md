# Claude — Production-Ready Completion Brief

**Paste this into Claude Code after exiting plan mode (`shift+tab`).**  
**Do not invent “production ready” claims. Default status is NEEDS WORK until verified.**

---

## Mission

Complete your open task list in a **production-ready manner**. Prefer minimal, correct diffs over big rewrites. Ship evidence, not narratives.

### Your current task list (finish all)

1. Fix backend security and architecture issues
2. Fix all routing and navigation bugs
3. Fix critical runtime bugs across all feature pages
4. Implement missing features: offline, share, localization, dark mode, loading states
5. Write tests for all fixed/improved functionality
6. (+ any remaining pending items in your todo list)

Scope apps in priority order:

1. `apps/flutter_user` (reader) — highest
2. Backend `services/*` + gateway only when blocking the above
3. `apps/flutter_reporter`, `apps/admin-dashboard`, `apps/editor-cms` when blocking shared APIs

---

## Hard rules (non-negotiable)

1. Read first: `docs/PRODUCTION_HANDOFF.md`, `apps/flutter_user/PRODUCTION_READINESS.md`, `.cursor/AGENTS.md`
2. Follow: `minimal-change-engineer`, `application-security-engineer`, `reality-checker`, `mobile-app-builder`
3. **Do not mark done** without running verification commands and recording results
4. No secrets in git (`.env`, keystores, API keys)
5. Do not expand scope into store signing / Firebase store upload unless listed as a blocker you can finish without secrets
6. Prefer fixing real bugs over building unused abstractions
7. Preserve existing design system / routing patterns; do not redesign for aesthetics

---

## Already verified (do not redo unless regressions)

- Backend integration: `TEARDOWN=Y npm run test:integration` → **91/91**
- Flutter user device IT: `npm run test:flutter-user:integration` → **37/37**
- Key harness fixes already landed: in-memory tokens in `INTEGRATION_TEST_MODE`, GoRouter not recreating on auth watch, OTP direct route, NavigationBar shell wait

If you change auth, routing, tokens, or feed — **re-run** the suites above before claiming done.

---

## Definition of done (per task)

### 1. Backend security / architecture

- Authz and JWT handling correct (no privilege escalation, no duplicate `sub`/`aud` claims)
- No raw error/stack leaks to clients; consistent error envelope
- Dangerous defaults documented or gated (`OTP_TEST_MODE` must not be on for prod compose)
- Gateway routes match service paths; health dependencies honest
- **Verify:** `npm run test:integration` + smoke: `curl -sf http://localhost:8081/v1/health`

### 2. Routing / navigation

- Every route in `apps/flutter_user/lib/core/router/app_router.dart` has a real screen and valid redirects (guest vs auth vs onboarding)
- No dead deep links; `/article/:id` behavior matches product (home feed deep link is OK if intentional)
- Bottom nav + Profile/Settings/OTP login/logout flows work on macOS device IT
- **Verify:** `npm run test:flutter-user:integration` + targeted widget/unit tests you add

### 3. Critical runtime bugs

- No dispose / used-after-dispose / Navigator lock crashes in hot paths
- Secure storage / Keychain failures must degrade safely (see `MemorySecureKeyValueStore` for IT only — production stays secure storage)
- Loading / empty / error states on feed, search, bookmarks, notifications, profile
- **Verify:** full Flutter IT + `flutter test` for touched packages

### 4. Missing features (implement only what is product-critical)

Apply **MVP that works**, not half-finished stubs:

| Feature | Production bar |
|---------|----------------|
| Offline | Read cached articles / degrade gracefully when offline; clear offline messaging |
| Share | Share article URL/title via `share_plus` (or existing package) from story UI |
| Localization | Don’t break existing `l10n`; incomplete locales get English fallback |
| Dark mode | Use existing theme provider / settings; both themes usable |
| Loading states | Skeletons or `AppLoadingView` on async screens; no blank flashes |

Skip store signing, CI store upload, and real Firebase SDK unless already scaffolding exists.

### 5. Tests

- Add/extend unit + widget tests for every bugfix and each new feature path
- Keep integration suite green
- Commands:
  ```bash
  cd apps/flutter_user && flutter test
  npm run test:flutter-user:integration
  TEARDOWN=Y npm run test:integration   # if backend touched
  npm run verify:frontend               # if web touch
  ```

---

## Execution protocol

1. Exit plan mode and **implement** (don’t keep planning)
2. Work task-by-task; commit only if the user asks
3. After each task: run the relevant verify commands; paste pass counts in your reply
4. Update checklists in `apps/flutter_user/PRODUCTION_READINESS.md` and `docs/PRODUCTION_HANDOFF.md` with evidence dates — mark items `[x]` only with proof
5. Final reply format:
   - What shipped
   - Commands run + results
   - Remaining **NEEDS WORK** blockers (honest list)
   - Explicit: **not store-release ready** unless signing + release QA are done

---

## Paste prompt (copy into Claude)

```
Exit plan mode and implement the open todo list production-ready.

Follow docs/CLAUDE_PRODUCTION_BRIEF.md exactly.

Rules:
- minimal diffs; no drive-by refactors
- reality-checker: NEEDS WORK until verified
- re-run npm run test:flutter-user:integration (expect 37/37) after Flutter changes
- re-run TEARDOWN=Y npm run test:integration if backend changed
- update PRODUCTION_READINESS.md / PRODUCTION_HANDOFF.md with evidence only
- do not claim production/store ready without signed builds + full QA

Start with: backend security/architecture blockers that affect flutter_user, then routing, then runtime bugs, then MVP missing features, then tests.
```
