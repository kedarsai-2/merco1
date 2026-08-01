# Phase 3 — User Flows
## Way2News Platform

---

## 1. Flow Map Index

```mermaid
graph TD
    F1[User Onboarding Flow]
    F2[Home Feed Flow]
    F3[Article Reading Flow]
    F4[Search Flow]
    F5[Reporter Workflow]
    F6[Editor Review Flow]
    F7[Notification Delivery Flow]
    F8[Authentication Flows]
    
    F1 --> F2
    F2 --> F3
    F2 --> F4
    F2 --> F7
    F5 --> F6
    F6 --> F2
```

---

## 2. User Onboarding Flow

### 2.1 First Launch Experience

```
[App Launch]
  │
  ├── Check: saved language preference?
  │   ├── Yes → [Language] → Skip to Step 4
  │   └── No  → Continue
  │
  ├── [Step 1: Language Selection]
  │   • Show 4-5 regional languages as large cards
  │   • Selected language highlights with animation
  │   • "Continue" button
  │
  ├── [Step 2: District Selection]
  │   • Map view with district outlines
  │   • Tap district to select
  │   • "Detect my location" shortcut
  │   • Show selected district name prominently
  │
  ├── [Step 3: Interest Categories]
  │   • Grid of 15 category chips (Politics, Sports, etc.)
  │   • Select minimum 3, maximum 8
  │   • "Continue" button
  │
  ├── [Step 4: Notification Permission]
  │   • "Get breaking news alerts?"
  │   • Two buttons: "Allow" / "Skip"
  │   • Brief explanation of notification types
  │
  └── [Home Feed]
      • Skeleton loading → content load
      • Welcome message for first-time users
```

### 2.2 Authentication Flow (Phone OTP)

```
[User taps "Login"]
  │
  ├── [Phone Number Entry]
  │   • Number pad in keyboard
  │   • Country code pre-selected (IN)
  │   • Format: +91 XXXXX XXXXX
  │   • "Send OTP" button
  │
  ├── [OTP Entry]
  │   • 6-digit PIN pad
  │   • Auto-focus first box
  │   • Auto-submit on 6th digit
  │   • "Resend in 30s" timer
  │   • Back button to edit number
  │
  ├── [API: POST /auth/otp/verify]
  │   • Backend validates OTP
  │   • Create or fetch user by phone
  │   • Return access + refresh tokens
  │   • Store refresh token securely
  │
  └── [Home Feed]
      • User data synced
      • Feed personalized by preferences
```

### 2.3 JWT Refresh Flow

```
[API Response: 401 Unauthorized]
  │
  ├── Interceptor catches error
  │
  ├── [POST /auth/refresh]
  │   • Send refresh token
  │   • Backend validates and issues new tokens
  │
  ├── Store new tokens
  │
  ├── Retry original request
  │
  └── [API Success]
      • Response flows back to UI
```

---

## 3. Home Feed Flow

### 3.1 Feed Loading Sequence

```
[User opens app / returns from background]
  │
  ├── [Cache Check]
  │   • Read local SQLite cache (last loaded)
  │   • If < 5 min old → display immediately
  │
  ├── [Background Refresh]
  │   • POST /feed?page=0&limit=20
  │   • Show progress indicator
  │
  ├── [Skeleton Loading]
  │   • 8 skeleton cards shown
  │   • Staggered fade-in animation
  │
  ├── [Data Response]
  │   • Parse article list
  │   • Hydrate with cached images
  │
  ├── [Render Real Content]
  │   • Skeleton cards morph into real cards
  │   • Fade animation (200ms)
  │   • Prefetch images for next 10 articles
  │
  └── [Ready]
      • Infinite scroll listener active
      • Cached for offline access
```

### 3.2 Infinite Scroll Flow

```
[User scrolls feed]
  │
  ├── [Scroll Event]
  │   • Check: within 500px of bottom?
  │
  ├── [Yes] → Load Next Page
  │   • Fetch page N+1
  │   • Prefetch images for new articles
  │   • Append to list (no rebuild)
  │   • Show 10 skeleton cards below
  │
  ├── [No] → Do nothing
  │
  ├── [All articles loaded]
  │   • Show "You're all caught up"
  │   • Disable scroll listener
  │
  └── [Error]
      • Show retry button
      • Keep loaded content visible
```

### 3.3 Breaking News Banner Flow

```
[Breaking news published]
  │
  ├── [Event: article.breaking_created]
  │   • Frontend websocket or push notification received
  │
  ├── [Show Breaking Banner]
  │   • Banner slides down from top (300ms)
  │   • Headline text (max 60 chars)
  │   • Pulse animation
  │   • Haptic feedback (vibrate 100ms)
  │
  ├── [User Interactions]
  │   • Tap banner → Scroll to article, highlight (1s)
  │   • Dismiss X → Banner slides up
  │   • Auto-dismiss after 30s
  │
  └── [Multiple breaking news]
      • Show latest, replace after 10s
      • Queue previous for cycling
```

---

## 4. Article Reading Flow

### 4.1 Article Page Structure

```
[User taps article card]
  │
  ├── [Page Transition]
  │   • Card image expands to hero image (400ms)
  │   • Content fades in below hero (100ms)
  │
  ├── [Hero Section]
  │   • Full-width image (16:9 or 4:3)
  │   • Headline (20sp, bold)
  │   • Summary (14sp, grey)
  │   • Timeline: "Published 2h ago"
  │   • Reporter info + avatar
  │   • Quick actions: Bookmark, Share, TTS
  │
  ├── [Article Body]
  │   • Font size user preference applied
  │   • Estimated read time shown
  │   • Paragraph spacing optimized
  │   • Image captions in italics
  │
  ├── [Action Bar (sticky bottom)]
  │   • Bookmark icon
  │   • Comment icon (with count)
  │   • Share icon
  │   • Font controls (A- A+ Aa)
  │
  ├── [Related Stories]
  │   • Horizontal scrollable list
  │   • Same category + district articles
  │
  └── [Exit Animation]
      • Back to feed with scroll position preserved
```

### 4.2 Text-to-Speech Flow

```
[User taps TTS button]
  │
  ├── [Check availability]
  │   • Device has TTS engine?
  │
  ├── [Yes] → Start playback
  │   • Read headline first
  │   • Then article body
  │   • Show progress bar
  │   • Pause/Resume controls
  │
  ├── [No] → Show error
  │   • "TTS not available on this device"
  │   • Provide translation option
  │
  └── [On completion]
      • Haptic feedback
      • Option to read next article
```

---

## 5. Search Flow

### 5.1 Search Experience

```
[User taps search bar]
  │
  ├── [Search Interface]
  │   • Full-width search bar
  │   • Recent searches (last 5)
  │   • Trending topics
  │   • Category filters below
  │
  ├── [User types query]
  │   • Debounce: 300ms
  │   • Show 3-5 suggestions
  │
  ├── [Search API Call]
  │   • GET /search?q=:query&page=0
  │   • OpenSearch query with filters
  │
  ├── [Results Display]
  │   • Group by relevance
  │   • Highlight search terms
  │   • Show estimated read time
  │   • Category badges
  │
  ├── [User taps result]
  │   • Navigate to article
  │   • Search query saved
  │
  └── [Empty results]
      • "No articles found"
      • Suggest broader search
```

### 5.2 Search Filters

| Filter | Type | Options |
|---|---|---|
| Category | Multi-select | All 12 categories |
| District | Single-select | User's district + 3 nearest |
| Date range | Date picker | Today, Week, Month, Custom |
| Language | Single-select | Available languages |
| Media type | Multi-select | Text, Photo, Video |

---

## 6. Reporter Workflow

### 6.1 Article Creation

```
[Reporter opens Reporter App]
  │
  ├── [Dashboard]
  │   • Today's assignments (0-5 cards)
  │   • Pending submissions
  │   • Recent earnings
  │
  ├── [Tap "Create New Article"]
  │   • Blank article form
  │
  ├── [Step 1: Headline]
  │   • Auto-suggest from AI based on context
  │   • Char counter (max 100)
  │
  ├── [Step 2: Content]
  │   • Rich text editor
  │   • Markdown support
  │   • Auto-save every 30s
  │
  ├── [Step 3: Media]
  │   • Upload photos/videos
  │   • Caption input for each
  │   • Rearrange by drag
  │
  ├── [AI Assistance Panel]
  │   • Grammar check results
  │   • Accept/reject suggestions
  │   • Generated summary
  │   • Suggested tags
  │   • Category recommendations
  │
  ├── [Step 4: Location]
  │   • GPS auto-detection
  │   • Manual district selector
  │
  ├── [Save as Draft / Submit]
  │   • Draft saved locally + cloud
  │   • Submit → status: pending
  │
  └── [Submission Complete]
      • Confirmation message
      • Expected review time: 2h
      • Notification on status change
```

### 6.2 Offline Draft Handling

```
[Reporter offline]
  │
  ├── [Create/Edit Article]
  │   • Save to local SQLite
  │   • Mark as "unsynced"
  │
  ├── [Reporter goes online]
  │   • Detect network
  │   • Show sync notification
  │
  ├── [Sync Process]
  │   • Upload media to R2
  │   • Sync article to backend
  │   • Mark as "synced"
  │
  └── [Confirmation]
      • Notification: "Draft synced"
      • Open in editor
```

---

## 7. Editor Review Flow

### 7.1 Review Queue

```
[Editor logs into Admin Dashboard]
  │
  ├── [Dashboard]
  │   • Review queue: N pending articles
  │   • Avg review time: 5 min
  │
  ├── [Tap "Review Queue"]
  │   • List of pending articles
  │   • Sort by: newest, reporter, category
  │
  ├── [Select article]
  │   • Full article preview
  │   • AI quality score
  │   • Reporter history
  │
  ├── [Editor Actions]
  │   ├── Approve → Select publish time → Confirm
  │   ├── Reject → Reason required → Confirm
  │   ├── Request Changes → Comment + reason
  │   └── Schedule → Select date/time
  │
  ├── [After Approval]
  │   • Update article status
  │   • Trigger notification to reporter
  │
  ├── [If scheduled]
  │   • BullMQ job created
  │   • Article auto-publishes at time
  │
  └── [Next article in queue]
```

### 7.2 Image Cropping Tool

```
[Editor detects image issue]
  │
  ├── [Open Image Cropper]
  │   • Full image preview
  │   • Crop tool with guides
  │   • Aspect ratio lock
  │
  ├── [Crop]
  │   • Drag/resize crop area
  │   • Preview result
  │   • Reset button
  │
  ├── [Apply Crop]
  │   • Process on backend
  │   • Replace original in storage
  │   • Update article media
  │
  └── [Continue Review]
```

---

## 8. Notification Delivery Flow

### 8.1 Breaking News Push

```
[Editor publishes breaking article]
  │
  ├── [API: POST /articles/:id/publish]
  │   • Set status: published
  │   • Set published_at: now
  │
  ├── [Article Published Event]
  │   • Emit event: 'article.published'
  │
  ├── [Notification Service Listens]
  │   • Check: is_breaking = true?
  │   │   ├── Yes → High priority
  │   │   └── No → Normal flow
  │
  ├── [Topic Subscription Query]
  │   • Find users with: breaking OR district:XX OR category:XX
  │
  ├── [Create Notification Records]
  │   • One per eligible user
  │   • Status: pending
  │
  ├── [Queue for Delivery]
  │   • Push to BullMQ queue
  │   • Priority: high
  │
  ├── [BullMQ Worker Processes]
  │   • Select provider (FCM/APNs)
  │   • Send push notification
  │   • Log delivery result
  │
  ├── [Delivery Results]
  │   ├── Success → mark sent
  │   ├── Failed → retry (3 attempts)
  │   │   ├── After 3 failures → dead-letter queue
  │   │   └── Log failure reason
  │   └── Device token invalid → mark user as unsubscribed
  │
  └── [Analytics]
      • Track: sent, delivered, opened, dismissed
```

### 8.2 Scheduled Notification

```
[Cron job triggers]
  │
  ├── [Fetch scheduled notifications]
  │   • WHERE scheduled_at <= NOW() AND status = 'scheduled'
  │
  ├── [For each notification]
  │   • Resolve target users
  │   • Create notification records
  │   • Queue for delivery
  │   • Update status: 'sent'
  │
  └── [Next cron check in 1 minute]
```

---

## 9. Comment Flow

```
[User taps comment icon]
  │
  ├── [Comment List]
  │   • Show top-level comments (50)
  │   • Infinite scroll for replies
  │
  ├── [Add Comment]
  │   • Text input
  │   • Post button
  │
  ├── [API: POST /comments]
  │   • Validate user session
  │   • Auto-moderation (AI check)
  │   • Create comment record
  │
  ├── [Moderation Check]
  │   • AI score: 0-1 (toxic content)
  │   • Score > 0.7 → queue for human review
  │   • Score < 0.3 → publish immediately
  │   • Score 0.3-0.7 → publish + flag
  │
  ├── [Comment displayed]
  │   • Show in list
  │   • Option to reply
  │   • Like button
  │
  └── [Reporter/Editor response]
      • Special badge: "Author" / "Editor"
      • Higher visibility
```

---

## 10. Bookmark Flow

```
[User taps bookmark icon]
  │
  ├── [Check: article bookmarked?]
  │   ├── No → Add bookmark
  │   │   • POST /bookmarks
  │   │   • Icon changes to filled
  │   │   • Toast: "Added to bookmarks"
  │   └── Yes → Remove bookmark
  │       • DELETE /bookmarks/:id
  │       • Icon changes to outline
  │       • Toast: "Removed"
  │
  ├── [Sync across devices]
  │   • Update user preferences
  │
  └── [Bookmarks Tab]
      • Show all saved articles
      • Sort by: recent, oldest
      • Delete individual
```

---

## 11. Error & Recovery Flows

### 11.1 Network Error Handling

```
[API Call Fails]
  │
  ├── [Check error type]
  │   ├── Network timeout
  │   │   • Show: "Slow network. Retrying..."
  │   │   • Retry with exponential backoff (1s, 2s, 4s)
  │   │   • Max 3 retries
  │   │
  │   ├── 401 Unauthorized
  │   │   • Trigger refresh token flow
  │   │   • Retry original request
  │   │
  │   ├── 429 Rate Limited
  │   │   • Show: "Too many requests. Wait 30s."
  │   │   • Backoff strategy
  │   │
  │   ├── 500 Server Error
  │   │   • Show: "Server error. Try again later."
  │   │   • Cache data for offline
  │   │
  │   └── Connection Lost
  │       • Show: "No internet connection"
  │       • Enable offline mode
  │       • Queue operations for retry
  │
  └── [User Action]
      • Retry button shown
      • Dismiss option
```

### 11.2 Data Consistency

```
[User modifies data offline]
  │
  ├── [Operation Queue]
  │   • Store operation in local queue
  │   • Mark as "pending sync"
  │
  ├── [Network available]
  │   • Process queue in order
  │   • Show sync progress
  │
  ├── [Sync Success]
  │   • Mark as "synced"
  │   • Update local cache
  │
  ├── [Sync Failure]
  │   • Keep in queue
  │   • Retry on next sync
  │   • Notify user after 3 failures
  │
  └── [Conflict Resolution]
      • Last-write-wins for bookmarks
      • Merge for drafts
      • Prompt user for conflicts
```

---

*End of Phase 3 — next: Phase 4 UX Wireframes*