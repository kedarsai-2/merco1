# Branding references (from repository)

**Figma:** No Figma file or share link is checked into this monorepo. UX Phase 1 docs list Figma as a required design deliverable — obtain from design owners separately.

## Color system (source of truth in code)

File: `apps/flutter_user/lib/core/theme/app_colors.dart`

| Token | Hex | Use |
|-------|-----|-----|
| Brand red | `#C62828` | Primary brand |
| Brand hover | `#8E0000` | Pressed brand |
| Brand blue | `#2196F3` | Selected nav, toggles, interactive |
| Highlight yellow | `#FFC107` | Unread / alert badges |
| Danger / breaking | `#B71C1C` | Breaking-news banner |
| Error | `#B3261E` | Destructive (distinct from brand) |
| Surface light | `#FAFAFA` / `#FFFFFF` | Background / raised |
| Surface dark | `#000000` / `#0A0A0A` | True-black dark mode |

Category accents (politics, sports, tech, etc.) are defined in the same file via `categoryColor(slug)`.

## Typography

| Family | Role |
|--------|------|
| DM Sans | UI / headlines / body |
| JetBrains Mono | Monospace |

Note: families are referenced in code; `pubspec.yaml` does not currently declare a `fonts:` asset section.

## Logo / imagery

- Web PWA icons under `apps/flutter_user/web/icons/` and `web/favicon.png`
- No dedicated `assets/logo.svg` (or similar) package in the Flutter user app
- Immersive feed UX intentionally mirrors production Way2News identity

## Related docs

- `docs/UX-UI-Specifications-Phase1.md` — layout / component guidance
- `docs/Phase5_Design_System.md` — design-system phase notes
- `docs/FLUTTER_USER_AND_BACKEND_REFERENCE.md` §3 — UX & design system inventory
