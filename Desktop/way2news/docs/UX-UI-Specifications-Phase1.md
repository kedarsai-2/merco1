# UX/UI Design Specifications - Way2News

## Document Version
- **Version**: 1.0
- **Date**: July 6, 2026
- **Status**: Draft
- **Author**: Senior UI Designer & UX Researcher
- **Reviewers**: Product Manager, Principal Flutter Engineer

---

## 1. Design Philosophy

### Core Principles
1. **Clarity Over Clutter**: Every element must serve a purpose
2. **Accessibility First**: WCAG 2.1 AA compliance as baseline
3. **Performance-Driven**: Design decisions consider load times
4. **Content-Centric**: News content takes visual priority
5. **Inclusive Design**: Works for all abilities, devices, and contexts
6. **Trustworthy Aesthetics**: Professional, credible visual language

### Design System Foundation
- **Framework**: Tailwind CSS v4 with custom design tokens
- **Component Library**: Headless UI + Radix UI primitives
- **Typography**: System font stack with custom web fonts for long-form
- **Color System**: Semantic color tokens for theming
- **Spacing**: 8px base grid system
- **Motion**: CSS transitions + Framer Motion (60fps target)

---

## 2. Typography System

### Font Stack

#### Primary Font (Headings & UI)
```css
--font-sans: 'Inter', -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif;
```

#### Secondary Font (Long-form Content)
```css
--font-serif: 'Newsreader', Georgia, 'Times New Roman', serif;
```

#### Monospace (Code & Data)
```css
--font-mono: 'JetBrains Mono', 'Fira Code', Consolas, monospace;
```

### Type Scale

| Token | Size | Line Height | Weight | Usage |
|-------|------|-------------|--------|-------|
| `text-xs` | 0.75rem (12px) | 1rem | 400 | Captions, metadata |
| `text-sm` | 0.875rem (14px) | 1.25rem | 400 | Secondary text, UI labels |
| `text-base` | 1rem (16px) | 1.5rem | 400 | Body text, default |
| `text-lg` | 1.125rem (18px) | 1.75rem | 400 | Lead paragraphs |
| `text-xl` | 1.25rem (20px) | 1.75rem | 600 | H4, card titles |
| `text-2xl` | 1.5rem (24px) | 2rem | 700 | H3, section headers |
| `text-3xl` | 1.875rem (30px) | 2.25rem | 700 | H2, article headlines |
| `text-4xl` | 2.25rem (36px) | 2.5rem | 800 | H1, page titles |
| `text-5xl` | 3rem (48px) | 3rem | 800 | Hero headlines |

### Reading Optimization
- **Optimal line length**: 60-75 characters for body text
- **Line height**: 1.6x for body, 1.2x for headings
- **Letter spacing**: +0.01em for uppercase, -0.02em for large headings
- **Paragraph spacing**: 1.5em between paragraphs

---

## 3. Color System

### Semantic Color Tokens

```css
/* Primary Colors - Trust & Authority */
--color-primary-50: #eff6ff;
--color-primary-100: #dbeafe;
--color-primary-200: #bfdbfe;
--color-primary-300: #93c5fd;
--color-primary-400: #60a5fa;
--color-primary-500: #3b82f6;    /* Primary brand */
--color-primary-600: #2563eb;    /* Hover states */
--color-primary-700: #1d4ed8;    /* Active states */
--color-primary-800: #1e40af;
--color-primary-900: #1e3a8a;

/* Semantic Colors */
--color-success: #10b981;        /* Verified content, positive actions */
--color-warning: #f59e0b;        /* Breaking news, alerts */
--color-error: #ef4444;          /* Fact-check flags, errors */
--color-info: #3b82f6;           /* Information, links */

/* Neutral Scale (Accessibility-focused) */
--color-gray-50: #f9fafb;        /* Background */
--color-gray-100: #f3f4f6;       /* Borders, dividers */
--color-gray-200: #e5e7eb;       /* Subtle borders */
--color-gray-300: #d1d5db;       /* Disabled elements */
--color-gray-400: #9ca3af;       /* Placeholder text */
--color-gray-500: #6b7280;       /* Secondary text */
--color-gray-600: #4b5563;       /* Body text */
--color-gray-700: #374151;       /* Headings */
--color-gray-800: #1f2937;       /* High emphasis */
--color-gray-900: #111827;       /* Highest emphasis */
--color-gray-950: #030712;       /* Background override */
```

### Theme Variants

#### Light Theme (Default)
```css
:root {
  --bg-primary: #ffffff;
  --bg-secondary: #f9fafb;
  --bg-tertiary: #f3f4f6;
  --text-primary: #111827;
  --text-secondary: #4b5563;
  --text-tertiary: #9ca3af;
  --border-color: #e5e7eb;
}
```

#### Dark Theme
```css
[data-theme="dark"] {
  --bg-primary: #0f172a;
  --bg-secondary: #1e293b;
  --bg-tertiary: #334155;
  --text-primary: #f1f5f9;
  --text-secondary: #cbd5e1;
  --text-tertiary: #64748b;
  --border-color: #334155;
}
```

#### High Contrast Theme (Accessibility)
```css
[data-theme="high-contrast"] {
  --bg-primary: #000000;
  --bg-secondary: #000000;
  --text-primary: #ffffff;
  --text-secondary: #ffff00;
  --border-color: #ffffff;
}
```

### Color Usage Rules
- **Primary Blue**: CTAs, active states, links, brand elements
- **Success Green**: Verified content badges, success states
- **Warning Amber**: Breaking news indicators, alerts
- **Error Red**: Fact-check failures, error states
- **Neutral Grays**: Body text, UI chrome, backgrounds

---

## 4. Spacing & Layout

### Spacing Scale (8px Grid)

| Token | Value | Usage |
|-------|-------|-------|
| `space-1` | 4px | Icon padding, tight spacing |
| `space-2` | 8px | Element gaps, padding |
| `space-3` | 12px | Card padding, list spacing |
| `space-4` | 16px | Standard padding |
| `space-5` | 20px | Medium spacing |
| `space-6` | 24px | Section spacing |
| `space-8` | 32px | Component spacing |
| `space-10` | 40px | Large gaps |
| `space-12` | 48px | Section dividers |
| `space-16` | 64px | Page sections |
| `space-20` | 80px | Major sections |

### Grid System
- **Desktop**: 12-column grid, 1200px max-width, 24px gutters
- **Tablet**: 8-column grid, 768px max-width, 20px gutters
- **Mobile**: 4-column grid, 100% width, 16px gutters

### Breakpoints
```css
/* Mobile First Approach */
--breakpoint-sm: 640px;    /* Large phones */
--breakpoint-md: 768px;    /* Tablets */
--breakpoint-lg: 1024px;   /* Laptops */
--breakpoint-xl: 1280px;   /* Desktops */
--breakpoint-2xl: 1536px;  /* Large screens */
```

---

## 5. Component Library

### Core Components

#### Button Component
```tsx
// Variants
<Button variant="primary">Read More</Button>
<Button variant="secondary">Cancel</Button>
<Button variant="ghost">Share</Button>
<Button variant="danger">Delete</Button>
<Button variant="outline">Subscribe</Button>

// Sizes
<Button size="sm">Small</Button>
<Button size="md">Medium</Button>
<Button size="lg">Large</Button>

// States
<Button disabled>Disabled</Button>
<Button loading>Loading...</Button>

// Accessibility
<Button aria-label="Share article">
  <ShareIcon />
</Button>
```

**Design Specs:**
- **Height**: 40px (sm: 32px, lg: 48px)
- **Padding**: 12px horizontal (lg: 16px)
- **Border Radius**: 8px
- **Font Weight**: 600
- **Min Width**: 80px (prevents layout shift)
- **Focus Ring**: 2px offset, 2px width, primary color

#### Card Component
```tsx
// Article Card Variants
<ArticleCard variant="standard" />
<ArticleCard variant="featured" />
<ArticleCard variant="compact" />
<ArticleCard variant="horizontal" />

// States
<ArticleCard hoverable />
<ArticleCard selected />
<ArticleCard withBookmark />
```

**Design Specs:**
- **Border Radius**: 12px
- **Shadow**: elevation-1 (sm: 0 1px 3px)
- **Padding**: 16px
- **Image Aspect Ratio**: 16:9 (articles), 1:1 (avatars)
- **Hover State**: Shadow elevation-3, subtle scale (1.01)
- **Focus State**: 2px ring offset

#### Navigation Component
```tsx
// Header
<Header>
  <Logo />
  <Navigation items={navItems} />
  <SearchBar />
  <UserMenu />
</Header>

// Mobile Navigation
<MobileNav>
  <BottomNav items={bottomNavItems} />
  <HamburgerMenu />
</MobileNav>
```

**Design Specs:**
- **Header Height**: 64px (desktop), 56px (mobile)
- **Bottom Nav Height**: 64px
- **Sticky Position**: Yes (backdrop blur)
- **Logo**: SVG, min-width 120px

#### Input Component
```tsx
<Input
  label="Search articles"
  placeholder="Search news..."
  icon={<SearchIcon />}
  error={errors.search}
  hint="Try 'Austin local news'"
/>
```

**Design Specs:**
- **Height**: 44px
- **Border Radius**: 8px
- **Padding**: 12px horizontal, 12px vertical
- **Border**: 1px solid gray-300
- **Focus**: 2px ring, primary color
- **Error**: Red border, error message below
- **Icon**: 20px, positioned 12px from left

---

## 6. Page Layouts

### Homepage Layout

```
┌─────────────────────────────────────────┐
│ [Header: Logo | Categories | Search | User] │
├─────────────────────────────────────────┤
│                                         │
│ ┌─────────────────────────────────────┐ │
│ │      HERO SECTION                   │ │
│ │  [Breaking News Banner]             │ │
│ │  [Featured Article - Full Width]    │ │
│ └─────────────────────────────────────┘ │
│                                         │
│ ┌──────────────┬──────────────────────┐ │
│ │  SIDEBAR     │   MAIN FEED          │ │
│ │  (25%)       │   (75%)             │ │
│ │              │                     │ │
│ │ - Trending   │ [Article Card]      │ │
│ │ - Quick Links│ [Article Card]      │ │
│ │ - Local Ads  │ [Article Card]      │ │
│ │ - Newsletter │ [Article Card]      │ │
│ │   Signup     │ [Article Card]      │ │
│ │              │                     │ │
│ └──────────────┴──────────────────────┘ │
│                                         │
│ ┌─────────────────────────────────────┐ │
│ │      FOOTER                         │ │
│ └─────────────────────────────────────┘ │
└─────────────────────────────────────────┘
```

### Article Detail Layout

```
┌─────────────────────────────────────────┐
│ [Header]                                │
├─────────────────────────────────────────┤
│                                         │
│ ┌─────────────────────────────────────┐ │
│ │ Article Header                       │ │
│ │ Category Badge                       │ │
│ │ Headline (H1)                       │ │
│ │ Subtitle                             │ │
│ │ Author | Date | Read Time           │ │
│ └─────────────────────────────────────┘ │
│                                         │
│ ┌──────────────┬──────────────────────┐ │
│ │              │   Article Body       │ │
│ │  TABLE OF    │   - Optimized        │ │
│ │  CONTENTS    │     typography       │ │
│ │  (Sticky)    │   - Images inline    │ │
│ │              │   - Pull quotes      │ │
│ │              │   - Related articles │ │
│ │              │                     │ │
│ └──────────────┴──────────────────────┘ │
│                                         │
│ ┌─────────────────────────────────────┐ │
│ │ Author Card                          │ │
│ └─────────────────────────────────────┘ │
│                                         │
│ ┌─────────────────────────────────────┐ │
│ │ Related Articles                     │ │
│ └─────────────────────────────────────┘ │
│                                         │
│ ┌─────────────────────────────────────┐ │
│ │ Comments Section                     │ │
│ └─────────────────────────────────────┘ │
└─────────────────────────────────────────┘
```

---

## 7. Wireframes & Mockups

### Homepage Wireframe (Desktop)

**Key Elements:**
1. **Header**: Logo, category nav, search, user menu
2. **Breaking News Banner**: Scrolling ticker for urgent news
3. **Featured Article**: Full-width hero with large image
4. **Sidebar**: Trending, quick links, newsletter signup
5. **Article Feed**: Standard card layout
6. **Load More**: Infinite scroll with sentinel
7. **Footer**: Site links, legal, social

### Mobile Homepage Wireframe

```
┌─────────────────────┐
│ [≡]  Logo    [🔍]  │
├─────────────────────┤
│                     │
│ ┌─────────────────┐ │
│ │ BREAKING NEWS   │ │
│ │ Banner          │ │
│ └─────────────────┘ │
│                     │
│ ┌─────────────────┐ │
│ │ Featured Article│ │
│ │ [Image]         │ │
│ │ Headline        │ │
│ │ Category | Time │ │
│ └─────────────────┘ │
│                     │
│ ┌─────────────────┐ │
│ │ Article 1       │ │
│ │ [Thumb] Headline│ │
│ └─────────────────┘ │
│                     │
│ ┌─────────────────┐ │
│ │ Article 2       │ │
│ │ [Thumb] Headline│ │
│ └─────────────────┘ │
│                     │
├─────────────────────┤
│ [🏠] [🔍] [❤] [👤] │
└─────────────────────┘
```

### Article Reading View

**Key Elements:**
1. **Progress Bar**: Reading progress at top
2. **Back Navigation**: Back to feed button
3. **Article Header**: Category, headline, byline
4. **Featured Image**: Full-width, captioned
5. **Article Body**: Optimized for readability
6. **Toolbar**: Share, bookmark, font size controls
7. **Author Card**: Author bio and articles
8. **Related Articles**: Recommendations
9. **Comments**: Discussion thread

---

## 8. Accessibility Specifications

### WCAG 2.1 AA Compliance Checklist

#### Perceivable
- [ ] **Text Alternatives**: All images have alt text
- [ ] **Captions**: Video content has captions
- [ ] **Color Contrast**: 4.5:1 minimum for text
- [ ] **Resize Text**: Up to 200% without loss of content
- [ ] **Reflow**: Content accessible at 320px width

#### Operable
- [ ] **Keyboard Access**: All functionality via keyboard
- [ ] **No Keyboard Trap**: Users can navigate away
- [ ] **Skip Links**: "Skip to main content" links
- [ ] **Focus Visible**: 2px+ focus indicators
- [ ] **Timing**: Users can adjust time limits
- [ ] **Motion**: Respects prefers-reduced-motion

#### Understandable
- [ ] **Language**: Page language specified
- [ ] **Consistent Navigation**: Same nav on all pages
- [ ] **Error Identification**: Clear error messages
- [ ] **Labels/Instructions**: Form fields labeled
- [ ] **Error Suggestions**: Helpful error corrections

#### Robust
- [ ] **Valid HTML**: Proper markup
- [ ] **Name/Role/Value**: Accessible components
- [ ] **Status Messages**: ARIA live regions

### Screen Reader Optimization
```tsx
// Semantic HTML
<article aria-labelledby="article-headline">
  <h1 id="article-headline">Article Title</h1>
  <time dateTime="2026-07-06">July 6, 2026</time>
</article>

// ARIA labels
<button aria-label="Share article on Twitter">
  <ShareIcon aria-hidden="true" />
</button>

// Live regions for dynamic content
<div aria-live="polite" aria-atomic="true">
  {notifications.length > 0 && (
    <p>You have {notifications.length} new notifications</p>
  )}
</div>

// Image alt text
<img
  src="article-image.jpg"
  alt="Mayor Jane Smith speaks at city council meeting, July 2026"
/>
```

---

## 9. Responsive Design Strategy

### Mobile-First Approach
- Design starts at 320px minimum width
- Progressive enhancement for larger screens
- Touch targets minimum 44x44px
- Content reflows naturally at all breakpoints

### Breakpoint Strategies

#### Mobile (< 640px)
- Single column layout
- Bottom navigation bar
- Hamburger menu for secondary nav
- Full-width images
- Swipe gestures for navigation
- Optimized touch targets

#### Tablet (640px - 1024px)
- Two-column layout where appropriate
- Side navigation
- Larger touch targets
- Responsive images
- Sidebar collapsible

#### Desktop (> 1024px)
- Multi-column layouts
- Full navigation visible
- Hover states enabled
- Maximized reading width (65-75 characters)
- Keyboard shortcuts enabled

### Responsive Images
```tsx
<picture>
  <source
    media="(min-width: 1024px)"
    srcset="image-large.webp"
    type="image/webp"
  />
  <source
    media="(min-width: 640px)"
    srcset="image-medium.webp"
    type="image/webp"
  />
  <img
    src="image-small.webp"
    alt="Description"
    loading="lazy"
    decoding="async"
  />
</picture>
```

---

## 10. Animation & Motion Design

### Animation Principles
1. **Purposeful**: Every animation communicates something
2. **Subtle**: Enhance UX, don't distract
3. **Fast**: 200-300ms for micro-interactions, 300-500ms for transitions
4. **Natural**: Use easing curves that feel organic

### Core Animations

#### Micro-Interactions
```css
/* Button Press */
.button:active {
  transform: scale(0.98);
  transition: transform 100ms ease-in;
}

/* Like Button Heart */
.heart-button {
  animation: heartBeat 300ms ease-out;
}

@keyframes heartBeat {
  0% { transform: scale(1); }
  50% { transform: scale(1.2); }
  100% { transform: scale(1); }
}
```

#### Page Transitions
```css
/* Fade In */
.fade-in {
  animation: fadeIn 300ms ease-out;
}

@keyframes fadeIn {
  from { opacity: 0; transform: translateY(10px); }
  to { opacity: 1; transform: translateY(0); }
}

/* Slide In */
.slide-in {
  animation: slideIn 300ms ease-out;
}

@keyframes slideIn {
  from { transform: translateX(-100%); }
  to { transform: translateX(0); }
}
```

#### Loading States
```css
/* Skeleton Loading */
.skeleton {
  background: linear-gradient(
    90deg,
    #f0f0f0 25%,
    #e0e0e0 50%,
    #f0f0f0 75%
  );
  background-size: 200% 100%;
  animation: skeleton-loading 1.5s infinite;
}

@keyframes skeleton-loading {
  0% { background-position: 200% 0; }
  100% { background-position: -200% 0; }
}
```

### Motion Preferences
```css
/* Respect user preferences */
@media (prefers-reduced-motion: reduce) {
  *,
  *::before,
  *::after {
    animation-duration: 0.01ms !important;
    animation-iteration-count: 1 !important;
    transition-duration: 0.01ms !important;
  }
}
```

---

## 11. Iconography

### Icon System
- **Library**: Phosphor Icons (open source, consistent)
- **Style**: Outline (default) and Fill (active state)
- **Size**: 20px (default), 16px (compact), 24px (large)
- **Stroke Width**: 1.5px (light), 2px (default)

### Icon Usage
```tsx
import { Icon } from '@phosphor-icons/react';

// Default size (20px)
<Icon name="Heart" />

// Specific size
<Icon name="Heart" size={24} weight="fill" />

// Color
<Icon name="Heart" color="primary-500" />

// Accessibility
<Icon
  name="Heart"
  aria-label="Like article"
  role="img"
/>
```

### Core Icon Set
- Navigation: House, MagnifyingGlass, Heart, User
- Actions: CaretDown, CaretUp, DotsThree, Share, Bookmark
- Content: Article, Image, Video, Play
- Status: CheckCircle, XCircle, Info, Warning
- Social: TwitterLogo, FacebookLogo, LinkedInLogo

---

## 12. Design Tokens

### Token System (JSON)
```json
{
  "colors": {
    "primary": {
      "50": { "value": "#eff6ff" },
      "100": { "value": "#dbeafe" },
      "500": { "value": "#3b82f6" },
      "900": { "value": "#1e3a8a" }
    },
    "typography": {
      "fontFamily": {
        "sans": { "value": "Inter, sans-serif" },
        "serif": { "value": "Newsreader, serif" }
      },
      "fontSize": {
        "xs": { "value": "0.75rem" },
        "base": { "value": "1rem" },
        "xl": { "value": "1.25rem" }
      }
    },
    "spacing": {
      "1": { "value": "4px" },
      "2": { "value": "8px" },
      "4": { "value": "16px" }
    }
  }
}
```

### Token Usage in Code
```tsx
// Using Tailwind
<div className="p-4 text-primary-500">
  Content
</div>

// Using CSS custom properties
.button {
  background: var(--color-primary-500);
  padding: var(--space-4);
}
```

---

## 13. Design Handoff Specifications

### Developer Deliverables
1. **Design Files**: Figma files with all components
2. **Style Guide**: Complete design system documentation
3. **Component Library**: Storybook with all components
4. **Asset Export**: SVGs, optimized images, icons
5. **Responsive Specs**: All breakpoints documented
6. **Interaction Specs**: Animation timings, states
7. **Accessibility Specs**: WCAG compliance checklist

### Handoff Checklist
- [ ] All components built in Figma
- [ ] Variants and states documented
- [ ] Responsive behavior specified
- [ ] Animation specifications included
- [ ] Accessibility requirements listed
- [ ] Color contrast verified
- [ ] Typography scale finalized
- [ ] Spacing system confirmed
- [ ] Icons and assets exported
- [ ] Storybook components ready

---

## 14. Usability Testing Plan

### Testing Phases

#### Phase 1: Concept Testing
- **Participants**: 20 users across personas
- **Method**: Remote moderated interviews
- **Duration**: 45 minutes per session
- **Goals**: Validate information architecture, content hierarchy

#### Phase 2: Wireframe Testing
- **Participants**: 30 users
- **Method**: Unmoderated remote testing
- **Duration**: 20 minutes per session
- **Goals**: Test navigation, task completion, comprehension

#### Phase 3: Prototype Testing
- **Participants**: 50 users
- **Method**: Interactive prototype testing
- **Duration**: 30 minutes per session
- **Goals**: Test user flows, feature discoverability

#### Phase 4: Production Testing
- **Participants**: 100+ beta users
- **Method**: Production site testing with feedback
- **Duration**: Ongoing
- **Goals**: Real-world validation, bug identification

### Success Metrics
- **Task Success Rate**: >90%
- **Time on Task**: <30s for common tasks
- **System Usability Scale (SUS)**: >80/100
- **Net Promoter Score (NPS)**: >50

---

## Conclusion

This design specification provides a comprehensive foundation for building the Way2News user interface. The design system ensures consistency across all platforms while maintaining flexibility for different contexts and user needs.

The focus on accessibility, performance, and user experience aligns with our commitment to creating a world-class news platform that serves all users effectively.

---

*Document Approved by Design Leadership*

_________________________
Senior UI Designer, Way2News

_________________________
UX Researcher, Way2News

_________________________
Principal Flutter Engineer, Way2News