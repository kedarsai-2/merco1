# Phase 5 — Design System
## Way2News Platform

---

## 1. Design Philosophy

The Way2News design system prioritises:

- **One-hand readability**: All primary content and actions in the bottom 2/3 of the screen (thumb zone)
- **Reading density**: Maximum information without visual clutter — no empty chrome
- **Speed signals**: Every micro-interaction communicates "this is fast"
- **Typography-forward**: Headlines carry hierarchy; body text prioritises legibility
- **Neutral warmth**: No harsh blacks; warm grey text on warm white, with a single accent colour

---

## 2. Colour Palette

### 2.1 Neutral Foundation

| Token | Hex | Usage |
|---|---|---|
| `--surface` | `#F7F6F3` | App background, card surfaces |
| `--surface-raised` | `#FFFFFF` | Article cards, modals |
| `--surface-pressed` | `#EDECE8` | Active cards, pressed states |
| `--text-primary` | `#1A1A18` | Headlines, primary text |
| `--text-secondary` | `#6B6963` | Metadata, subtitles, timestamps |
| `--text-tertiary` | `#9C9A94` | Placeholder, disabled, captions |
| `--divider` | `#E4E2DC` | Borders, dividers |
| `--divider-strong` | `#C9C7C1` | Section dividers |

### 2.2 Semantic Colours

| Token | Hex | Usage |
|---|---|---|
| `--accent` | `#C0392B` | Primary accent — alerts, breaking news, CTAs |
| `--accent-hover` | `#A93226` | Hover/pressed state |
| `--accent-muted` | `#F9EBE9` | Tinted backgrounds |
| `--success` | `#1A7F37` | Approved, verified, go |
| `--warning` | `#D97706` | Pending, attention needed |
| `--danger` | `#C0392B` | Rejected, destructive |
| `--info` | `#2472C8` | Informational, neutral highlight |

### 2.3 Category Colour Mapping

| Category | Colour | Token |
|---|---|---|
| Politics | `#C0392B` | `--cat-politics` |
| Sports | `#1A7F37` | `--cat-sports` |
| Technology | `#2472C8` | `--cat-tech` |
| Entertainment | `#7C3AED` | `--cat-entertainment` |
| Business | `#B9770E` | `--cat-business` |
| Education | `#0E7490` | `--cat-education` |
| Health | `#059669` | `--cat-health` |
| Crime | `#DC2626` | `--cat-crime` |
| Agriculture | `#65A30D` | `--cat-agriculture` |
| Weather | `#0284C7` | `--cat-weather` |
| National | `#4F46E5` | `--cat-national` |
| International | `#6B7280` | `--cat-international` |

### 2.4 Dark Mode Overrides

| Token | Hex (Dark) | Notes |
|---|---|---|
| `--surface` | `#131311` | Deep charcoal, not pure black |
| `--surface-raised` | `#1C1B19` | Slightly lighter |
| `--text-primary` | `#EDECE8` | Near-white warm grey |
| `--text-secondary` | `#A8A6A0` | 73% white |
| `--divider` | `#2A2926` | Visible but subtle |
| `--accent-muted` | `#2E1917` | Tinted dark |

---

## 3. Typography

### 3.1 Typeface Stack

```
Display / Headlines:  DM Sans 700 (system fallback: SF Pro Display)
Body:                 DM Sans 400/500 (system fallback: SF Pro Text)
Mono / Data:          JetBrains Mono (system fallback: SF Mono)
Regional Languages:   Noto Sans {TE, TA, KN, ML}
```

### 3.2 Type Scale

| Name | Size | Weight | Line Height | Letter Spacing | Usage |
|---|---|---|---|---|---|
| Hero Headline | 28 sp | 700 | 34 sp | −0.5% | Article detail headline |
| Feed Headline | 17 sp | 600 | 22 sp | −0.2% | Feed card headlines |
| Section Headline | 20 sp | 700 | 26 sp | 0% | Screen titles |
| Body Large | 16 sp | 400 | 24 sp | 0% | Article body, comments |
| Body | 15 sp | 400 | 22 sp | 0% | Settings, forms |
| Body Small | 14 sp | 400 | 20 sp | 0% | Subtitles, metadata |
| Caption | 12 sp | 400 | 16 sp | 0.3% | Timestamps, captions |
| Label | 11 sp | 600 | 14 sp | 0.5% | Chips, badges, categories |
| Overline | 10 sp | 600 | 14 sp | 1% | Breaking banner, section labels |

### 3.3 Regional Language Typography

Each regional language variant loads a matching Noto Sans font:
- Telugu: Noto Sans Telugu
- Tamil: Noto Sans Tamil
- Kannada: Noto Sans Kannada
- Malayalam: Noto Sans Malayalam

Font size adjustments per script: Telugu/Kannada +1 sp for equal perceptual size at same DPI.

---

## 4. Spacing & Layout

### 4.1 8px Grid

```
──► 4px
──► 8px  ← base unit
──► 12px
──► 16px  ← most common
──► 20px
──► 24px
──► 32px
──► 40px
──► 48px
──► 64px
──► 80px
──► 96px
──► 128px
```

### 4.2 Touch Target Sizes

| Element | Size | Padding |
|---|---|---|
| Article card | Full width | 0 |
| Category tab | 52×52 dp | 4dp surrounding margin |
| Action button | 44×44 dp | 12dp margin |
| Icon button | 44×44 dp | — |
| Input field | 48 dp height | 16dp horizontal margin |
| Bottom nav item | 56×56 dp | — |

### 4.3 Safe Zones

| Device | Safe Top | Safe Bottom |
|---|---|---|
| Modern (no home bar) | 44 dp | 34 dp |
| Modern (with home bar) | 44 dp | 48 dp |

---

## 5. Component Library

### 5.1 Article Card

```
┌─────────────────────────────┐
│ [Image 16:9 aspect ratio]   │
│                             │
│  Headline (17sp, 600)       │
│                             │
│  Summary text (14sp, 400)   │
│  ···                        │
│                             │
│  🏷 Politics  ·  📍 Guntur  │
│  🕐 2h ago  ·  👤 Name      │
└─────────────────────────────┘
Dimensions:
- Width: match parent − 32dp
- Image: 16:9, object-fit cover
- Padding: 16dp
- Card radius: 12dp
- Card shadow: elevation 1
- Spacing: 12dp between cards
```

### 5.2 Breaking News Banner

```
┌──────────────────────────────────────┐
│ 🔴 BREAKING  Headline text max 55c   │
│   optional sub-line                  │
│                                   [×] │
└──────────────────────────────────────┘
Background: accent colour, 4% opacity tint
Border: accent colour, 2px bottom
Animation: slide-down from top (300ms)
Dismiss: tap [×], auto-dismiss 30s
Haptic: 100ms vibration on show
```

### 5.3 Category Tab

```
[ALL]  [POLITICS]  [SPORTS]  [TECH]  [...]
  ↑ active tab
```

```
Active:  underline accent, 3px, 28dp from bottom
Inactive: text-secondary, no underline
Spacing: 16dp between tabs
Font: label weight (11sp, 600)
Scrolling: scroll horizontally if overflow
```

### 5.4 Button Variants

```
┌──────────────────┐
│ Primary Button   │
│ Background: accent colour
│ Text: white 600
│ Height: 48 dp
│ Radius: 8 dp
│ Padding: 16dp horizontal

┌──────────────────┐
│ Secondary Button │
│ Border: 1px divider
│ Text: text-primary 600
│ Height: 48 dp

┌──────────────────┐
│ Text Button      │
│ No border
│ Text: accent colour 600
│ Height: 44 dp
└──────────────────┘
```

### 5.5 Skeleton Card

```
┌─────────────────────────────┐
│ ░░░░░░░░░░░░░░░░░░░░░░░░░ │ (shimmer)
│ ░░░░░░░░░░░░░░░░░░░░░░░░░ │
│ ░░░░░░░░░░░░░░░░░░░░░░░░░ │
│ ░░░░░░░░░░░░░░░░░░░░░░░░░ │
│ ░░░░░░░░░░░░░░░░░░░░░░░░░ │
└─────────────────────────────┘
- Grey background with shimmer animation
- Opacity: surface-pressed
- Shimmer: 1.5s linear, 90° angle
```

---

## 6. Animation Principles

### 6.1 Timing

| Interaction | Duration | Easing |
|---|---|---|
| Page transition | 350 ms | ease-out |
| Element reveal | 250 ms | ease-out |
| Element hide | 150 ms | ease-in |
| Micro-interaction | 100 ms | ease-out |
| Skeleton shimmer | 1500 ms | linear |
| Breaking banner slide | 300 ms | ease-out |
| Haptic feedback | 100 ms | N/A |

### 6.2 Gesture Animations

| Gesture | Response |
|---|---|
| Swipe left on card | 0.5× opacity, spring back or dismiss |
| Pull to refresh | Rubber band to overscroll, release triggers refresh |
| Scroll past threshold | Prefetch next page |
| Long press | Context menu (share, bookmark, read later) |

### 6.3 Accessibility in Motion

- All animations respect `Settings > Accessibility > Reduce Motion`
- When reduce motion is on, transitions are instant (0 ms)
- All interactive elements have haptic/touch feedback

---

## 7. Iconography

### 7.1 Style

- Outlined style by default, filled on active/selected
- 24×24 dp stroke width
- Material Design System baseline
- Category icons: filled style, 12×12 dp within chips

### 7.2 Icon Set

| Icon | Usage | Name |
|---|---|---|
| 🏠 | Home tab | Home |
| 🔍 | Search tab | Search |
| 📚 | Bookmarks tab | Bookmark |
| 👤 | Profile tab | Person |
| 🔖 | Bookmark article | Bookmark |
| 🔗 | Share | Share |
| 💬 | Comments | Comment |
| 🔊 | Text-to-speech | VolumeUp |
| ⏰ | Schedule | Schedule |
| ✏️ | Edit | Edit |
| ✅ | Approve | CheckCircle |
| ❌ | Reject | Cancel |
| 🔄 | Request changes | RefreshCw |
| 📷 | Add photo | Camera |
| 🎤 | Voice note | Mic |
| 📍 | Location | MapPin |
| 🔥 | Trending | Flame |
| ⭐ | Featured | Star |
| ☰ | Menu | Menu |

---

## 8. Responsive & Adaptive

### 8.1 Layout Adaptation

| Device Width | Layout Changes |
|---|---|
| < 360 dp | Compact card mode, 2 cols content |
| 360–411 dp | Default, 1 col feed |
| 411–600 dp | Larger body text, more whitespace |
| > 600 dp | 2-col grid for explore sections |

### 8.2 Content Adaptation

| Context | Change |
|---|---|
| Poor network | Reduce image quality, hide thumbnails |
| Low storage | Limit offline cache to 100 articles |
| Dark mode on | Auto-switch all surfaces |
| Large text (150%+) | Increase body to 18 sp, clip long headlines |
| Slow device | Reduce animation, show fewer skeleton items |

---

## 9. Writing & Tone

### 9.1 Voice

- **Direct and clear**: "Published 2 hours ago" not "This article was published 2 hours ago"
- **Active voice**: "Submit article" not "Article should be submitted"
- **One action per line**: No compound sentences in buttons
- **Time-first**: Timestamps before labels — "2h ago" before "Guntur"

### 9.2 Button Labels

| Action | Label |
|---|---|
| Primary | "Publish", "Submit", "Save", "Send" |
| Secondary | "Save Draft", "Schedule", "Preview" |
| Destructive | "Delete", "Reject", "Remove" |
| Neutral | "Cancel", "Dismiss", "Skip" |

### 9.3 Headline Guidelines

- Start with the most important word
- Avoid burying the lead
- Under 70 characters preferred, 100 max
- No clickbait language

---

*End of Phase 5 — next: Phase 6 Flutter Component Tree*