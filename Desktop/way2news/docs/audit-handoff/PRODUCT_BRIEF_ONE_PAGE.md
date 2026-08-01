# Way2News — One-Page Product Brief (Audit Handoff)

**Product:** Way2News regional news platform (reader Flutter app + NestJS services)  
**Evidence base:** `docs/Phase1_Product_Requirements_Document.md`, live controllers/migrations, `apps/flutter_user`  
**Date:** 2026-07-25  
**Status note:** This repo **is** the Way2News rebuild. Answers below reflect product intent in docs + what ships in code today. Items marked *intent* are planned; *in code* are implemented.

---

### 1. Which states, districts, and languages are your first market?

| Dimension | First market (intent) | In code today |
|-----------|----------------------|---------------|
| **States** | Andhra Pradesh + Telangana (personas: Guntur, Vijayawada, Hyderabad) | District list uses `stateId: '1'` only — Telangana-oriented sample set |
| **Districts** | Hyperlocal by district | Hardcoded: Hyderabad, Warangal, Nizamabad, Karimnagar, Khammam (`content-service` `/districts`) |
| **Languages** | Launch: English + 2 regional; expand to 5 in 18 months | Locale names for en/hi/ta/te/bn/mr/kn/ml; **ARB files:** en, hi, te; **`supportedLocales` currently `[en]` only** |

**First-market recommendation for auditors:** treat **Telugu belt (AP + Telangana)** as P0 geography, with **English + Telugu (+ Hindi as secondary UI)** as launch languages — then verify district seed data is expanded beyond the five Telangana samples before release.

---

### 2. Who is the primary audience?

**Primary:** Regional news **readers** (mobile-first) — e.g. commuters who want brief, district-relevant stories in their language (persona: Ramesh, Guntur).

**Secondary (platform users):**
- **Stringer / field reporters** (Flutter reporter app)
- **Desk editors** (editor CMS)
- **Platform admins** (admin dashboard)

---

### 3. What are your three strongest differences from Way2News?

**Important:** This codebase **is branded and modeled as Way2News** (colors/UX match the production consumer app). It is not a separate competitor product.

If the auditor meant **vs. traditional regional news / legacy stacks**, the three intended differentiators (from Phase 1 PRD) are:

1. **Reporter → editor → publish pipeline with AI assist** — field filing, mandatory human editor gate, publish-to-feed under 60s target.
2. **District + language-first personalization** — hyperlocal feed/alerts, not national-generic ranking.
3. **Integrated monetization for local journalism** — subscriptions + ads with publisher revenue share (schema exists; **gateway currently returns 404** for public monetization routes).

If the auditor meant **vs. the live Play Store / App Store Way2News app**, product owners must supply a confirmed gap list — this repo deliberately mirrors that brand and immersive page-turn UX.

---

### 4. Where does your news content come from?

**Primary source (product model):** Original reporting from **staff / stringer reporters** via the reporter app, reviewed by **editors**, then published into the feed.

**Supporting systems in architecture (partially built):** media upload (S3/local), assignments, comments, search over published articles.  
**Not in default launch path:** third-party wire aggregation as the main content source (PRD mentions aggregation as a capability; Phase 1 workflow is reporter-led).

---

### 5. Will reporters, editors, users, or AI produce the summaries?

| Role | Responsibility |
|------|----------------|
| **Reporters** | Write full article body |
| **AI (Ollama, planned)** | Auto-generate **summary ≤ 60 words**, grammar check, tags, category suggestions on submit |
| **Editors** | Human gate — approve / reject / request changes before publish |
| **Users** | Consume; do **not** author summaries |

**In code today:** Article `excerpt`/content fields exist; Ollama AI summary endpoints are still roadmap (`Phase11` unchecked). Treat summaries as **AI-drafted, editor-approved** when AI ships — not user-generated.

---

### 6. How will the application make money?

| Stream | Model | Status |
|--------|-------|--------|
| **Premium subscriptions** | Monthly/annual plans (`subscription_plans`, Stripe fields in schema); target ARPU ~₹30/mo (Y1) | Service exists; **nginx gateway blocks** `/v1/plans`, `/subscriptions`, `/payments` (404) until payment webhooks approved |
| **Advertising** | Targeted / local ads; **~70% revenue share** to publishers (PRD) | Ads UI stubs in Flutter; ad management in admin roadmap |
| **Publisher network** | Onboard local journalists/publishers | Reporter + assignment flows partially live |

---

### 7. Branding / Figma / logo / color system

| Asset | Status |
|-------|--------|
| **Figma** | Referenced as required deliverable in UX spec; **no Figma URL or file in this repo** |
| **Logo** | Spec mentions SVG logo; Flutter package has **web favicon/icons** only — no dedicated brand logo asset pack under `assets/` |
| **Color system** | Implemented in code: `apps/flutter_user/lib/core/theme/app_colors.dart` — brand red `#C62828`, interactive blue `#2196F3`, highlight yellow `#FFC107`, true-black dark surfaces |
| **Typography** | DM Sans (UI) + JetBrains Mono (mono); regional body +1sp for te/kn — fonts named in code, **not declared in `pubspec.yaml` fonts section** |
| **Motion / tokens** | `design_tokens.dart`, `app_motion.dart` |

See also: `BRANDING_REFERENCES.md` in this folder.

---

### Audit readiness checklist (what we can provide now)

- [x] Sanitized Flutter source ZIP (`flutter_user-source-sanitized.zip`)
- [x] OpenAPI stub from live routes (`openapi-v1.json`)
- [x] Database schema from service migrations (`database-schema-from-migrations.sql`)
- [x] Branding references from code
- [ ] **Screen recording** — must be captured by product/QA (not in repo)
- [ ] **Figma file** — not present; needs design team link
- [ ] Confirmed “vs live Way2News store app” differentiation list — needs product owner
