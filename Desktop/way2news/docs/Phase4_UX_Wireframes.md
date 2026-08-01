# Phase 4 — UX Wireframes
## Way2News Platform

---

## 1. Wireframe Notation Key

| Symbol | Meaning |
|---|---|
| `[Bold]` | Interactive element |
| `───` | Horizontal divider |
| `│` | Vertical separator |
| `···` | Ellipsis / truncation |
| `(#)` | Count / badge number |
| `☰` | Menu |
| `🔍` | Search |
| `👤` | Profile |
| `📚` | Bookmarks |

---

## 2. User Mobile App — Screen Wireframes

### 2.1 Home Feed

```
┌─────────────────────────────────────┐
│  10:24  📶 ⚡                    [75%]│
├─────────────────────────────────────┤
│ 🔴 BREAKING  ·  Court verdict on      │
│   irrigation case at 2 PM            │
│                                    [×]│
├─────────────────────────────────────┤
│ ALL  POLITICS  SPORTS  TECH  ENTER-  │
│ TAINMENT  [See more →]              │
├─────────────────────────────────────┤
│ [Image 16:9]                         │
│                                     │
│  State Govt. announces new           │
│  irrigation policy for delta         │
│  regions                           👁│
│                                     │
│  The cabinet approved ₹500 Cr fund   │
│  for modernisation of canals...      │
│  ··                                  │
│                                     │
│  📍 Guntur · Politics               │
│  🕐 2h ago · Ram Kumar            👤 │
├─────────────────────────────────────┤
│ [Image 4:3]                          │
│                                     │
│  Vijayawada bus port redevelopment   │
│  begins Phase II construction        │
│  ··                                  │
│  📍 Vijayawada · Infrastructure     👁 │
│  🕐 3h ago · Lakshmi              👤  │
├─────────────────────────────────────┤
│ [Image 16:9]                         │
│                                     │
│  Local cricket league semi-finals    │
│  today at 4 PM at stadium            │
│  ··                                  │
│  📍 Guntur · Sports                 👁 │
│  🕐 4h ago · Reporter             👤  │
├─────────────────────────────────────┤
│                                         ·
│                                         ·
│                                         ·
├─────────────────────────────────────┤
│ [🏠]    [🔍]    [📚]    [👤]         │
└─────────────────────────────────────┘
```

**Skeleton Loading State**

```
┌─────────────────────────────────────┐
│  ════════════════════════════ [×]   │
├─────────────────────────────────────┤
│ ALL  ··········  ·······  ·······    │
├─────────────────────────────────────┤
│ ░░░░░░░░░░░░░░░░░░░░░░░░░░░░░      │
│ ░░░░░░░░░░░░░░░░░░░░░░░░░░░░░      │
│ ░░░░░░░░░░░░░░░░░░░░░░░░░░░░░      │
│ ░░░░░░░░░░░░░░░░░░░░░░░░░░░░░      │
├─────────────────────────────────────┤
│ ░░░░░░░░░░░░░░░░░░░░░░░░░░░░░      │
│ ░░░░░░░░░░░░░░░░░░░░░░░░░░░░░      │
│ ░░░░░░░░░░░░░░░░░░░░░░░░░░░░░      │
│ ░░░░░░░░░░░░░░░░░░░░░░░░░░░░░      │
├─────────────────────────────────────┤
│ [🏠]    [🔍]    [📚]    [👤]         │
└─────────────────────────────────────┘
```

### 2.2 Article Detail

```
┌─────────────────────────────────────┐
│ 10:24  ←  Guntur · Politics           │
├─────────────────────────────────────┤
│ [Full width hero image 16:9]         │
├─────────────────────────────────────┤
│ State Govt. announces new             │
│ irrigation policy for delta regions   │
│                                     │
│ The cabinet on Monday approved a      │
│ ₹500 Crore fund for the modernisation │
│ of irrigation canals across the       │
│ Krishna delta region. The decision    │
│ comes after farmers demanded urgent   │
│ action for the upcoming Kharif...     │
│                                     │
│ "This will benefit over 2 lakh        │
│ farmers," said the Agriculture        │
│ Minister in the assembly session.     │
│                                     │
│ [Full article body here — 8 min read] │
│                                     │
│ ··                                   │
│                                     │
│ 📍 Guntur  ·  🕐 2h ago             │
│ 👤 Ram Kumar · Political Correspondent│
├─────────────────────────────────────┤
│ [Image 2 with caption]               │
├─────────────────────────────────────┤
│ RELATED STORIES                      │
│ ┌──────┐ ┌──────┐ ┌──────┐         │
│ │[img] │ │[img] │ │[img] │         │
│ │Canals│ │Farm  │ │Budget│         │
│ └──────┘ └──────┘ └──────┘         │
├─────────────────────────────────────┤
│ 💬 12   🔖   🔗  🔊 Aa              │
├─────────────────────────────────────┤
│ [🏠]    [🔍]    [📚]    [👤]         │
└─────────────────────────────────────┘
```

### 2.3 Search

```
┌─────────────────────────────────────┐
│ 10:24                                  │
├─────────────────────────────────────┤
│ 🔍 Irrigation                  [×]   │
├─────────────────────────────────────┤
│ RECENT  |  TRENDING                   │
├─────────────────────────────────────┤
│ 🕐 irrigation policy    [×]          │
│ 🕐 Guntur cricket       [×]          │
│ 🕐 bus port             [×]          │
├─────────────────────────────────────┤
│ TRENDING NOW                          │
│ • #CabinetMeeting                     │
│ • #KrishnaDelta                       │
│ • #LocalElections                     │
│ • #BusPortRedevelopment               │
├─────────────────────────────────────┤
│ ┌──────────────────────────────┐    │
│ │ 🏷 Politics  📍 Guntur        │    │
│ │ New irrigation policy        │    │
│ │ announced by state govt       │    │
│ │ Cabinet approves ₹500 Cr...   │    │
│ │ 🕐 2h ago                    │    │
│ └──────────────────────────────┘    │
│ ┌──────────────────────────────┐    │
│ │ 🏷 Agriculture  📍 Krishna    │    │
│ │ Farmer protests continue...   │    │
│ │ Negotiations at district...   │    │
│ │ 🕐 5h ago                    │    │
│ └──────────────────────────────┘    │
└─────────────────────────────────────┘
```

### 2.4 Comments

```
┌─────────────────────────────────────┐
│ ← Comments (12)                        │
├─────────────────────────────────────┤
│ 💬 12 replies                        │
├─────────────────────────────────────┤
│ Ramesh Kumar · 2h ago        [×]     │
│ Good initiative, but implementation │
│ needs to be monitored closely.        │
│             👍 8   ↩ Reply           │
├─────────────────────────────────────┤
│ Sita Devi · 3h ago           [×]     │
│ Waiting to see actual results on    │
│ ground.                              │
│             👍 3   ↩ Reply           │
├─────────────────────────────────────┤
│ ▶▶▶ Author Verified                  │
├─────────────────────────────────────┤
│ Ram Kumar · Author · 4h ago    [×]   │
│ Thank you for your feedback.         │
│ We will continue to follow up on     │
│ this story.                          │
│             👍 12  ↩ Reply           │
├─────────────────────────────────────┤
│ [Write a comment...          ] [→]   │
├─────────────────────────────────────┤
│ [🏠]    [🔍]    [📚]    [👤]         │
└─────────────────────────────────────┘
```

### 2.5 Bookmark

```
┌─────────────────────────────────────┐
│ ← Bookmarks (5)                        │
├─────────────────────────────────────┤
│ MY BOOKMARKS                          │
├─────────────────────────────────────┤
│ [Image 16:9]                         │
│ State irrigation policy...           │
│ 🕐 2h ago  [▶ Read]  [×]            │
├─────────────────────────────────────┤
│ [Image 4:3]                          │
│ Vijayawada bus port Phase II...       │
│ 🕐 3h ago  [▶ Read]  [×]            │
├─────────────────────────────────────┤
│ [Image 16:9]                         │
│ Cricket semi-finals today...          │
│ 🕐 4h ago  [▶ Read]  [×]            │
├─────────────────────────────────────┤
│                                         ·
│                                         ·
├─────────────────────────────────────┤
│ [🏠]    [🔍]    [📚]    [👤]         │
└─────────────────────────────────────┘
```

---

## 3. Reporter App — Screen Wireframes

### 3.1 Reporter Dashboard

```
┌─────────────────────────────────────┐
│ 10:24  Way2News Reporter         [☰] │
├─────────────────────────────────────┤
│ 👤 Lakshmi · Vijayawada              │
│ 📊 This week: 4 articles · ₹1,200    │
├─────────────────────────────────────┤
│ ASSIGNMENTS               [3 New]    │
│ ┌──────────────────────────────┐    │
│ │ 📌 Write about new bridge     │    │
│ │    construction              │    │
│ │ 📍 Guntur · Due in 2h        │    │
│ │ [Accept] [Decline]           │    │
│ └──────────────────────────────┘    │
│ ┌──────────────────────────────┐    │
│ │ 📌 Cover irrigation policy    │    │
│ │    announcement              │    │
│ │ 📍 Guntur · Due today        │    │
│ │ [Accept] [Decline]           │    │
│ └──────────────────────────────┘    │
├─────────────────────────────────────┤
│ PENDING REVIEW           [2 Pending] │
│ ┌──────────────────────────────┐    │
│ │ 📝 Bridge article draft     ✓ │    │
│ │    Submitted 1h ago          │    │
│ │ [View Status]                │    │
│ └──────────────────────────────┘    │
├─────────────────────────────────────┤
│ [+ Create New Article]               │
├─────────────────────────────────────┤
│ [🏠]  [✏️]  [📊]  [👤]               │
└─────────────────────────────────────┘
```

### 3.2 Article Creation

```
┌─────────────────────────────────────┐
│ ← Create Article               [Save] │
├─────────────────────────────────────┤
│ Headline                              │
│ ┌──────────────────────────────────┐ │
│ │ New irrigation bridge construction│ │
│ └──────────────────────────────────┘ │
│ 75/100 characters                     │
├─────────────────────────────────────┤
│ [Image placeholder]                   │
│ [📷 Add Photo/Video]                  │
├─────────────────────────────────────┤
│ Content                               │
│ ┌──────────────────────────────────┐ │
│ │ The Guntur administration has...  │ │
│ │                                  │ │
│ │ [Rich text editor]               │ │
│ │                                  │ │
│ └──────────────────────────────────┘ │
├─────────────────────────────────────┤
│ AI Assist                             │
│ ┌──────────────────────────────┐    │
│ │ ✅ Grammar: 3 suggestions     │    │
│ │ ✅ Summary generated          │    │
│ │ ✅ 8 tags suggested           │    │
│ │ ✅ Politics + Agriculture     │    │
│ └──────────────────────────────┘    │
├─────────────────────────────────────┤
│ 📍 Auto-detected: Guntur   [Change]  │
├─────────────────────────────────────┤
│ [💾 Save Draft]  [🚀 Submit]          │
└─────────────────────────────────────┘
```

---

## 4. Admin / Editor Dashboard

### 4.1 Article Review Queue

```
┌─────────────────────────────────────┐
│ Admin · Editor Queue · 8 Pending      │
├─────────────────────────────────────┤
│ FILTER: All ▾  Sort: Newest ▾        │
├─────────────────────────────────────┤
│ ┌──────────────────────────────┐    │
│ │ [img] Ram Kumar · 1h ago       │    │
│ │ New irrigation policy...       │    │
│ │ Politics · Guntur              │    │
│ │ [Approve] [Reject] [Edit]      │    │
│ └──────────────────────────────┘    │
│ ┌──────────────────────────────┐    │
│ │ [img] Lakshmi · 2h ago         │    │
│ │ Bridge construction update     │    │
│ │ Infrastructure · Krishna       │    │
│ │ [Approve] [Reject] [Edit]      │    │
│ └──────────────────────────────┘    │
│ ┌──────────────────────────────┐    │
│ │ [img] Reporter · 3h ago        │    │
│ │ Cricket league semi-finals     │    │
│ │ Sports · Guntur                │    │
│ │ [Approve] [Reject] [Edit]      │    │
│ └──────────────────────────────┘    │
├─────────────────────────────────────┤
│ ANALYTICS TODAY                        │
│ Published: 23  |  Rejected: 2  |     │
│ Pending: 8   |  Scheduled: 4         │
└─────────────────────────────────────┘
```

### 4.2 Article Detail (Editor)

```
┌─────────────────────────────────────┐
│ ← Article Review                      │
├─────────────────────────────────────┤
│ [Full article preview]               │
│ Headline, body, media all visible     │
├─────────────────────────────────────┤
│ AI Score: 87/100                     │
│ ✅ Grammar: 2 minor issues            │
│ ✅ Tags: 8 auto-generated             │
│ ✅ Category: Politics (92% match)      │
├─────────────────────────────────────┤
│ Reporter: Ram Kumar                  │
│ Approval rate: 91%  |  47 articles   │
├─────────────────────────────────────┤
│ [✂️ Crop Image]  [✏️ Edit]  [⏰ Schedule]│
├─────────────────────────────────────┤
│ [✅ Approve]  [🔁 Request Changes]    │
│ [❌ Reject]                          │
└─────────────────────────────────────┘
```

---

*End of Phase 4 — next: Phase 5 Design System*