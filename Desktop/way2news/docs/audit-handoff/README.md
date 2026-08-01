# Audit handoff package

**Workspace paths (use these — do not ask for re-attachment):**

| Artifact | Path |
|----------|------|
| Product brief | `docs/audit-handoff/PRODUCT_BRIEF_ONE_PAGE.md` |
| Branding | `docs/audit-handoff/BRANDING_REFERENCES.md` |
| OpenAPI | `docs/audit-handoff/openapi-v1.json` |
| DB schema | `docs/audit-handoff/database-schema-from-migrations.sql` |
| **Flutter source (browseable)** | `docs/audit-handoff/flutter_user-source/` |
| Flutter ZIP (download) | `docs/audit-handoff/flutter_user-source-sanitized.zip` |

For Cursor/Claude agents: prefer the **unpacked** tree  
`docs/audit-handoff/flutter_user-source/`  
(entry: `lib/main.dart`, `pubspec.yaml`, `lib/features/`, `lib/core/`, `test/`).  
`*.zip` was previously ignored by `.claudecodeignore`; the sanitized zip is now allowlisted.

Prepared for external UI/product audit. **No production secrets, signing keys, `.env`, or Firebase credential files.**

## Contents

| File | Purpose |
|------|---------|
| `PRODUCT_BRIEF_ONE_PAGE.md` | Market, audience, differentiation, content, summaries, monetization, branding |
| `BRANDING_REFERENCES.md` | Color/type/logo status from code (no Figma URL in repo) |
| `openapi-v1.json` | OpenAPI 3 inventory of live `/v1` routes |
| `database-schema-from-migrations.sql` | Concatenated SQL from `services/*/migrations/` |
| `flutter_user-source/` | Sanitized Flutter reader app (unpacked) |
| `flutter_user-source-sanitized.zip` | Same tree, zipped for email/download |

## Flutter source includes

- `lib/`, `pubspec.yaml`, `pubspec.lock`
- `android/`, `ios/` (sanitized configs)
- `test/`, `integration_test/`, `e2e/`, `test_driver/`
- `web/` icons/favicon
- `README.md`, `PRODUCTION_READINESS.md`, `scripts/`

## Explicitly removed

- `.env*` / secrets
- `*.jks` / `*.keystore` / `key.properties`
- `google-services.json` / `GoogleService-Info.plist`
- `local.properties`, `Generated.xcconfig`, `flutter_export_environment.sh`
- `build/`, `.dart_tool/`, `Pods/`, Gradle caches

Only `android/key.properties.example` (placeholders) may remain.

## Still needed from product/QA (not in repo)

1. **Screen recording** of primary reader flows (onboarding → feed swipe → save/search/alerts/profile)
2. **Figma** share link (if any) — not present in monorepo
3. Product-owner confirmation of **vs live Way2News store app** differentiators (this codebase *is* Way2News-branded)

## Suggested auditor kickoff prompt

```text
All handoff files are already in the workspace under docs/audit-handoff/.
Read PRODUCT_BRIEF_ONE_PAGE.md, openapi-v1.json, database-schema-from-migrations.sql,
and browse Flutter at docs/audit-handoff/flutter_user-source/ (or apps/flutter_user/).
Perform a screen-by-screen UI audit with file/widget-level recommendations:
interaction issues, missing states, accessibility, performance.
Prioritize roadmap: (1) release blockers, (2) competitive essentials, (3) differentiating features.
Do not request re-attachment of ZIP or credentials. Screen recording may still be pending from QA.
```
