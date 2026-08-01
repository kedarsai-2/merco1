# RC1 Manual Test Checklist

Run on: physical Android device (API 26+), connected to the staging backend.

Mark each item: ✅ Pass | ❌ Fail | ⚠️ Partial | N/A

---

## 1. Fresh Install and Onboarding

- [ ] App installs on Android device (API 26+)
- [ ] App installs on Android device (API 33+)
- [ ] Onboarding language selection screen appears
- [ ] All 9 languages selectable (EN, HI, TE, KN, ML, MR, TA, GU, BN)
- [ ] Language selection persists after tapping Back
- [ ] State selection loads from backend (not hardcoded)
- [ ] District selection filters by chosen state
- [ ] Interest categories load from backend
- [ ] Notification permission request shown
- [ ] Declining notification permission proceeds onboarding normally
- [ ] All selections persisted after app restart
- [ ] Backend user record created on onboarding completion
- [ ] Device push token registered after accepting notifications

---

## 2. Authentication

- [ ] OTP request sends email (verify inbox receives email)
- [ ] Invalid email shows validation error
- [ ] OTP verify with wrong code shows error
- [ ] OTP verify with correct code issues JWT tokens
- [ ] Access token stored securely (FlutterSecureStorage)
- [ ] Authenticated API calls succeed
- [ ] Token refresh triggers on 401 response
- [ ] Two simultaneous 401 responses result in single refresh (race-condition guard)
- [ ] Refresh token expiry → navigates to login screen
- [ ] Logout clears tokens and navigates to login
- [ ] After logout, return to an authenticated route → redirects to login → completes login → returns to original route

---

## 3. Reader Feeds

- [ ] Home feed loads personalized articles
- [ ] Local/district feed loads articles for selected district
- [ ] State feed loads articles for selected state
- [ ] Category tab loads articles filtered by category
- [ ] Trending feed shows articles
- [ ] Breaking news banner / badge appears
- [ ] Video feed shows video articles with preview
- [ ] Scroll to bottom triggers next page load
- [ ] Pull-to-refresh reloads feed
- [ ] Duplicate articles do not appear across pages
- [ ] "Not interested" sheet opens on article long-press or menu
- [ ] "Not interested" removes article from feed immediately (optimistic)
- [ ] Undo snackbar appears for 4 seconds
- [ ] Tapping Undo restores article at original position
- [ ] After feed refresh, hidden article does not reappear (server-side persistence)

---

## 4. Article Detail

- [ ] Tapping article opens detail page
- [ ] Full article content loads
- [ ] Like button shows filled/outline state correctly
- [ ] Tapping like → article liked; tapping again → unliked
- [ ] `isLiked` state correct after returning to feed and re-opening article
- [ ] Share button opens Android share sheet
- [ ] View count increments (check analytics-service)
- [ ] Bookmark button saves article
- [ ] Bookmarked articles appear in profile bookmarks list
- [ ] Related stories section appears
- [ ] Tapping a related story opens its detail page
- [ ] Attempting to open a deleted/unpublished article shows error state

---

## 5. Search

- [ ] Search bar visible on home screen
- [ ] Typing triggers suggestions after debounce (~300ms)
- [ ] Selecting a suggestion runs the search
- [ ] Results paginate on scroll
- [ ] Empty results state shown for no matches
- [ ] Recent searches list appears on empty query
- [ ] Tapping a recent search runs the search
- [ ] Offline state shows appropriate error
- [ ] Filter by category narrows results
- [ ] Filter by date range narrows results

---

## 6. Social — Comments

- [ ] Comments section loads for article
- [ ] Post a comment → appears immediately (optimistic)
- [ ] Reply to a comment → appears under parent
- [ ] React to a comment (like)
- [ ] Edit own comment → changes reflect
- [ ] Delete own comment → removed from list
- [ ] Cannot edit/delete another user's comment (actions hidden)
- [ ] Report comment → confirmation shown
- [ ] Comment count updates correctly

---

## 7. Notifications

- [ ] Notification list loads (may be empty on fresh install)
- [ ] Unread count badge shown in navigation
- [ ] Tapping a notification marks it read (badge decrements)
- [ ] Mark all read clears badge
- [ ] Notification preferences screen accessible from profile
- [ ] Disabling a notification category persists
- [ ] Deep link from notification opens correct article
- [ ] App in background: notification appears in system tray
- [ ] Tapping system tray notification opens app and navigates to article

---

## 8. Polls

- [ ] Polls appear in article feed (if any polls exist)
- [ ] Vote on a poll option → option highlight changes
- [ ] Vote percentages update
- [ ] Voting again on same poll shows "already voted" (no duplicate vote)
- [ ] Closed poll shows results only (no vote button)
- [ ] Poll from a second device with same account shows first vote as selected

---

## 9. Reporter Workflow

- [ ] Reporter can log in with reporter credentials
- [ ] Category dropdown loads from API (not hardcoded UUIDs)
- [ ] State/district dropdowns load from API
- [ ] Create a new story draft
- [ ] Draft saves on app background
- [ ] Reopen app → draft restored
- [ ] Add media (photo/video) → metadata shown
- [ ] Submit story → appears in editor queue
- [ ] Editor can log into admin dashboard
- [ ] Editor sees submitted story in review queue
- [ ] Editor requests changes → reporter sees "Changes requested" status
- [ ] Reporter updates and resubmits
- [ ] Editor approves story
- [ ] Scheduling: editor sets future publish time → article appears at scheduled time
- [ ] Published story appears in reader feed
- [ ] Editor unpublishes story → disappears from reader feed within one refresh cycle
- [ ] Correction workflow: editor can update a published article

---

## 10. Admin / Editor Essentials

- [ ] Admin logs in (admin dashboard)
- [ ] Admin can view users list
- [ ] Admin can view reporters list
- [ ] Admin can manage categories
- [ ] Admin can view published content
- [ ] Audit log shows recent admin actions
- [ ] Unauthorized role cannot access admin routes (403 returned)

---

## 11. Offline and Resilience

- [ ] App launches without network: shows last-cached content
- [ ] Network request failure: retry button appears
- [ ] Airplane mode mid-scroll: app does not crash
- [ ] Poor network (simulate 3G): app loads with acceptable delay
- [ ] Force-stop and reopen mid-request: correct state restored

---

## 12. Localization

- [ ] Switch app language to Telugu: all strings update
- [ ] Switch to Kannada, Malayalam, Marathi, Tamil, Gujarati, Bengali: all strings update
- [ ] No English stub text visible in any supported language
- [ ] Right-to-left layout not required (all 9 languages are LTR)
- [ ] Date/time formats respect locale

---

## 13. Accessibility

- [ ] TalkBack enabled: article card reads headline, source, time
- [ ] TalkBack: "Not interested" button announced correctly
- [ ] TalkBack: like button announces state ("Liked" / "Not liked")
- [ ] Font size 200%: no text overflow or truncation on key screens
- [ ] Tap target sizes ≥ 48×48 dp on all actionable elements
- [ ] WCAG AA contrast in both light and dark mode

---

## Sign-off

| Tester | Device | Android version | Date | Result |
|---|---|---|---|---|
| | | | | |
| | | | | |
