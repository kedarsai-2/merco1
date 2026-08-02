# Way2News Flutter User App — Feature Matrix

> Updated: 2026-08-02 (Phase 1 differentiation pass)
> Flutter files: `apps/flutter_user/lib/` (170 Dart files)  
> Backend: `services/` (7 NestJS micro-services)

Legend: ✅ VERIFIED END-TO-END · ⚠️ PARTIAL · ❌ DISCONNECTED

---

## 1. Feed & Story Viewing

| Feature | Status | Flutter file | Provider | Repository | API endpoint | Backend | DB table | Auth rule | Test |
|---|---|---|---|---|---|---|---|---|---|
| Vertical page-flip feed | ✅ | `shared/widgets/feed/page_turn_feed.dart` | `feedProvider` (content_providers.dart:197) | `ApiContentRepository.getFeed` | `GET /feed` | `feed-service` FeedController | `articles` + `feed_reads` | guest-safe | `feed_notifier_test.dart` |
| Page-flip respects reduced motion | ✅ | `shared/widgets/feed/page_turn_transformer.dart:20` | — | — | — | — | — | — | `phase9_responsive_test.dart` |
| Cursor pagination (dedup) | ✅ | `content_providers.dart:477-482` | `feedProvider` | `getFeed(cursor:)` | `GET /feed?cursor=` | feed-service | — | — | `feed_notifier_test.dart` |
| Personalized feed (language/interests/district) | ✅ | `content_providers.dart:504-522` | `feedProvider` | `getFeed(languages:,interests:,district:)` | `GET /feed?languages=&interests=&district=` | feed-service `FeedService:44-62` | `articles` | — | — |
| Category feed | ✅ | `features/home/pages/category_feed_page.dart` | `feedProvider(categorySlug:)` | `getFeed(categorySlug:)` | `GET /feed?categoryId=` | feed-service | `categories` | — | — |
| Breaking news feed | ✅ | `shared/widgets/notifications/breaking_news_banner.dart` | `breakingNewsProvider` | `getBreakingArticles` | `GET /feed/breaking` | feed-service | `articles` (is_breaking=true) | — | — |
| Trending feed | ✅ | `content_providers.dart` | `trendingProvider` | `getTrendingArticles` | `GET /feed/trending` | feed-service | `articles` | — | — |
| Video feed | ✅ | `shared/widgets/media/video_player_widget.dart` | feedProvider with `type=video` filter | `getFeed(categorySlug:'video')` | `GET /feed?categoryId=` | feed-service (EXISTS subquery on media_assets) | `media_assets` | — | — |
| Load more (infinite scroll) | ✅ | `content_providers.dart:430-488` | `feedProvider.loadMore` | `getFeed(cursor:)` | `GET /feed?cursor=` | feed-service | — | — | `feed_notifier_test.dart` |
| Hidden articles excluded from feeds | ✅ | — | feedProvider (server-side) | — | all feed endpoints | feed-service `feed.repository.ts` — `NOT EXISTS hidden_articles` | `hidden_articles` | auth (user) | `feed_notifier_test.dart` |
| `isLiked` restored on feed reload | ✅ | `shared/widgets/feed/page_turn_feed.dart` | `feedProvider` | `getFeed` | `GET /feed` | feed-service LEFT JOIN `article_reactions` | `article_reactions` | optional auth | `feed_notifier_test.dart` |

---

## 2. Article Detail

| Feature | Status | Flutter file | Provider | Repository | API endpoint | Backend | DB table | Auth rule | Test |
|---|---|---|---|---|---|---|---|---|---|
| Article detail view | ✅ | `features/article/pages/story_detail_page.dart` | `articleDetailProvider` | `getArticleById` | `GET /articles/:id` | content-service ArticlesController | `articles` | public | `phase5_article_detail_test.dart` |
| View tracking | ✅ | `content_providers.dart` → `recordArticleRead` | `articleDetailProvider` | `recordArticleRead` | `POST /articles/:id/views` | content-service | `article_views` | optional auth | — |
| Share tracking | ✅ | `content_providers.dart` → `recordArticleShared` | — | `recordArticleShared` | `POST /articles/:id/shares` | shares controller | `article_shares` | optional auth | — |
| Article like (persist) | ✅ | `shared/widgets/feed/page_turn_feed.dart` | `feedProvider.toggleReaction` | `likeArticle` / `unlikeArticle` | `POST/DELETE /articles/:id/reactions` | content-service ReactionsController | `article_reactions` | user/editor/admin | `feed_notifier_test.dart` |
| `isLiked` in article detail | ✅ | `story_detail_page.dart` | `articleDetailProvider` | `getArticleById` | `GET /articles/:id` | content-service LEFT JOIN `article_reactions` using `req.user?.sub` | `article_reactions` | optional auth | — |
| Optimistic like rollback | ✅ | `content_providers.dart:568-590` | `feedProvider.toggleReaction` | likeArticle (failure) | — | — | — | — | `feed_notifier_test.dart` |
| Related articles | ✅ | `story_detail_page.dart` | `articleDetailProvider` | `getRelatedArticles` | `GET /articles/:id/related` | content-service | `articles` | public | — |
| Media gallery | ✅ | `shared/widgets/media/image_viewer.dart` | — | — | inline in article | — | `media_assets` | public | — |
| Video player | ✅ | `shared/widgets/media/video_player_widget.dart` | — | — | video_url from article | — | `media_assets` | public | — |
| Article corrections | ✅ | `story_detail_page.dart` | articleDetailProvider | correctionText from payload | — | content-service (corrections field) | `articles.corrections` | — | — |
| Report article | ✅ | `features/article/pages/story_detail_page.dart` | `articleDetailProvider.reportArticle` | `reportArticle` | `POST /articles/:id/reports` | content-service | `article_reports` | auth required | — |
| Bookmark from detail | ✅ | `shared/widgets/actions/bookmark_button.dart` | `bookmarksProvider` | `BookmarksRepository.toggle` | `POST/DELETE /users/me/bookmarks/:id` | user-service | `user_bookmarks` | auth required | `bookmarks_repository_impl_test.dart` |

---

## 3. Search

| Feature | Status | Flutter file | Provider | Repository | API endpoint | Backend | DB table | Auth rule | Test |
|---|---|---|---|---|---|---|---|---|---|
| Full-text search | ✅ | `features/search/pages/search_page.dart` | `searchProvider` | `searchArticles(q:)` | `GET /search?q=` | content-service SearchController | `articles` (FTS) | public | — |
| Search filters (category/date) | ✅ | `features/search/widgets/search_filters_chip.dart` | searchProvider | `searchArticles(filters:)` | `GET /search?q=&category=` | content-service | — | public | — |
| Search suggestions | ✅ | `content_providers.dart` | searchProvider | `getSearchSuggestions` | `GET /search/suggestions?q=` | content-service | — | public | — |
| Recent searches (local) | ✅ | `features/search/pages/search_page.dart:28,39,78` | — | SharedPreferences | — | — | — | — | — |
| Trending topics | ✅ | `features/search/widgets/trending_topics_section.dart` | searchProvider | `getTrendingTopics` | `GET /search/trending` | content-service | — | public | — |
| Race-condition guard | ✅ | `content_providers.dart:986,1069,1078` | searchProvider._searchRequestId | — | — | — | — | — | — |

---

## 4. Bookmarks & Offline

| Feature | Status | Flutter file | Provider | Repository | API endpoint | Backend | DB table | Auth rule | Test |
|---|---|---|---|---|---|---|---|---|---|
| Bookmark toggle | ✅ | `shared/widgets/actions/bookmark_button.dart` | `bookmarksProvider` | `BookmarksRepositoryImpl.toggle` | `POST/DELETE /users/me/bookmarks/:id` | user-service BookmarksController | `user_bookmarks` | auth (owner) | `bookmarks_repository_impl_test.dart` |
| Bookmarks list | ✅ | `features/bookmarks/pages/bookmarks_page.dart` | `bookmarksProvider` | `BookmarksRepositoryImpl.list` | `GET /users/me/bookmarks` | user-service | `user_bookmarks` | auth (owner) | `bookmarks_repository_impl_test.dart` |
| Offline cache (SQLite) | ✅ | `core/database/database_service.dart` | `databaseServiceProvider` | `BookmarksRepositoryImpl._dbService` | — | — | `articles` (SQLite local) | — | `database_service_test.dart` |
| Offline bookmark reading | ✅ | `core/features/content/data/bookmarks_repository_impl.dart` | `bookmarksProvider` | SQLite read fallback | — | — | local SQLite | — | `bookmarks_repository_impl_test.dart` |
| Bookmark unique constraint | ✅ | user-service migration `006_add_bookmark_unique_constraint.sql` | — | — | — | user-service | `user_bookmarks.UNIQUE(user_id,article_id)` | — | — |

---

## 5. Comments

| Feature | Status | Flutter file | Provider | Repository | API endpoint | Backend | DB table | Auth rule | Test |
|---|---|---|---|---|---|---|---|---|---|
| List comments | ✅ | `features/article/pages/comments_page.dart` | `commentsProvider` | `getComments` | `GET /articles/:id/comments` | content-service CommentsController | `comments` | public | `notifications_notifier_test.dart` |
| Post comment | ✅ | `features/comments/widgets/comment_input.dart` | commentsProvider | `postComment` | `POST /articles/:id/comments` | content-service | `comments` | auth required | — |
| Post reply | ✅ | `features/article/pages/comments_page.dart` | commentsProvider | `postReply` | `POST /articles/:id/comments/:id/replies` | content-service | `comments` (parent_id) | auth required | — |
| Edit comment | ✅ | `features/article/pages/comments_page.dart` | commentsProvider | `editComment` | `PATCH /articles/:id/comments/:id` | content-service | `comments` | auth (owner) | — |
| Delete comment | ✅ | `features/article/pages/comments_page.dart` | commentsProvider | `deleteComment` | `DELETE /articles/:id/comments/:id` | content-service | `comments` | auth (owner/admin) | — |
| Comment reactions | ✅ | `shared/widgets/comments/comment_widget.dart` | commentsProvider | `toggleCommentReaction` | `POST /articles/:id/comments/:id/reactions` | content-service | `comment_reactions` | auth required | — |
| Report comment | ✅ | `features/article/pages/comments_page.dart` | commentsProvider | `reportComment` | `POST /articles/:id/comments/:id/reports` | content-service | `comment_reports` | auth required | — |
| Comment pagination | ✅ | `content_providers.dart:1761` | commentsProvider | cursor-based | `GET /articles/:id/comments?cursor=` | content-service | — | — | — |
| Optimistic reactions | ✅ | `content_providers.dart:1662-1680` | commentsProvider | toggleCommentReaction | — | — | — | — | — |

---

## 6. Notifications

| Feature | Status | Flutter file | Provider | Repository | API endpoint | Backend | DB table | Auth rule | Test |
|---|---|---|---|---|---|---|---|---|---|
| Notifications list | ✅ | `features/notifications/pages/notifications_page.dart` | `notificationsProvider` | `getNotifications` | `GET /notifications` | notification-service | `notifications` | auth required | `notifications_notifier_test.dart` |
| Mark single read | ✅ | `notifications_page.dart:121` | notificationsProvider | `markNotificationRead` | `PATCH /notifications/:id/read` | notification-service | `notifications` | auth (owner) | `notifications_notifier_test.dart` |
| Mark all read | ✅ | `notifications_page.dart:29` | notificationsProvider.markAllRead | `markAllNotificationsRead` | `POST /notifications/read-all` | notification-service | `notifications` | auth required | `notifications_notifier_test.dart` |
| Unread count | ✅ | `notifications_page.dart:19` | `unreadNotificationsCountProvider` | `getUnreadNotificationsCount` | `GET /notifications/unread-count` | notification-service | `notifications` | auth required | `notifications_notifier_test.dart` |
| Push token registration | ✅ | `core/notification/device_token_registrar.dart:14,27` | — | — | `POST /users/me/device-tokens` | user-service DeviceTokensController | `user_push_tokens` | auth required | `mobile_services_test.dart` |
| Token refresh handling | ✅ | `mobile_services.dart:131-133` | DeviceTokenRegistrar | onTokenRefresh | `POST /users/me/device-tokens` | user-service | `user_push_tokens` | auth required | — |
| Deep link from notification | ✅ | `mobile_services.dart:141-155` | _openedArticleIds | articleIdFromData | — | — | — | — | `mobile_services_test.dart` |
| Breaking news banner | ✅ | `shared/widgets/notifications/breaking_news_banner.dart` | `breakingNewsProvider` | getBreakingArticles | `GET /feed/breaking` | feed-service | — | public | — |
| Notification deduplication | ✅ | notification-service migration `003_notification_deduplication.sql` | — | — | — | notification-service | `notifications.UNIQUE` | — | — |

---

## 7. Polls

| Feature | Status | Flutter file | Provider | Repository | API endpoint | Backend | DB table | Auth rule | Test |
|---|---|---|---|---|---|---|---|---|---|
| Poll display | ✅ | `features/polls/presentation/widgets/poll_card.dart` | `pollProvider` | `ApiPollRepository.getPoll` | `GET /polls/:id` | content-service PollsController | `polls` | public | — |
| Vote on poll | ✅ | `features/polls/presentation/pages/poll_page.dart` | `pollProvider.vote` | `ApiPollRepository.vote` | `POST /polls/:id/votes` | content-service | `poll_votes` | auth required | — |
| Duplicate-vote prevention | ✅ | content-service PollsService → ConflictException | — | — | `409 on re-vote` | content-service | `poll_votes.UNIQUE(user_id,poll_id)` | auth required | — |
| Vote results display | ✅ | `poll_card.dart` | pollProvider | getPoll (results in payload) | `GET /polls/:id` | content-service | `polls` | public | — |

---

## 8. Profile & Settings

| Feature | Status | Flutter file | Provider | Repository | API endpoint | Backend | DB table | Auth rule | Test |
|---|---|---|---|---|---|---|---|---|---|
| Profile view | ✅ | `features/profile/pages/profile_page.dart` | `authStateProvider` | `AuthRepositoryImpl.getProfile` | `GET /users/me` | user-service UsersController | `users` | auth required | `auth_notifier_test.dart` |
| Language preference | ✅ | `core/storage/storage_providers.dart:156-161` | `preferencesStorageProvider` | SharedPreferences → setLanguageCode | `PATCH /users/me` (synced) | user-service | `users.language` | auth required | — |
| District selection | ✅ | `features/onboarding/pages/district_selection_page.dart` | `preferencesStorageProvider` | SharedPreferences → setDistrict | `PATCH /users/me` (synced) | user-service | `users.district` | auth required | — |
| Interests selection | ✅ | `features/onboarding/pages/interests_selection_page.dart` | `preferencesStorageProvider` | SharedPreferences → setInterests | `PATCH /users/me` (synced) | user-service | `users.interests` | auth required | — |
| Theme (dark/light/system) | ✅ | `features/settings/pages/settings_page.dart` | `themeProvider` | SharedPreferences → setThemeMode | — (local only) | — | — | — | — |
| Personalization sync | ✅ | `core/features/auth/presentation/providers/personalization_sync_service.dart` | `personalizationSyncProvider` | `updateProfile` | `PATCH /users/me` | user-service | `users` | auth required | — |
| Read history | ✅ | `features/profile/pages/reading_history_page.dart` | `readHistoryProvider` | `getReadHistory` | `GET /users/me/read-history` | feed-service | `feed_reads` | auth required | — |
| Mute source | ✅ | `content_providers.dart:1444,1449` | feedProvider | `muteSource`/`unmuteSource` | `POST/DELETE /users/me/muted-sources/:id` | user-service | `muted_sources` | auth required | — |

---

## 9. Hidden Stories / Not Interested

| Feature | Status | Flutter file | Provider | Repository | API endpoint | Backend | DB table | Auth rule | Test |
|---|---|---|---|---|---|---|---|---|---|
| "Not interested" UI action | ✅ | `shared/widgets/feed/story_action_sheet.dart:95-105` | `feedProvider.hideStory` | `hideArticle` | `POST /users/me/hidden-articles/:id` | user-service HiddenArticlesController | `hidden_articles` | auth required | `feed_notifier_test.dart` |
| Optimistic removal | ✅ | `content_providers.dart:616-635` | `feedProvider.hideStory` | `hideArticle` | — | — | — | — | `feed_notifier_test.dart` |
| Undo snackbar | ✅ | `shared/widgets/feed/page_turn_feed.dart:265-271` | `feedProvider.unhideStory` | `unhideArticle` | `DELETE /users/me/hidden-articles/:id` | user-service | `hidden_articles` | auth required | `feed_notifier_test.dart` |
| Rollback on failure | ✅ | `content_providers.dart:625-635` | feedProvider | — | — | — | — | — | `feed_notifier_test.dart` |
| Screen-reader announcement | ✅ | `page_turn_feed.dart:263` | `_announce()` | — | — | — | — | — | — |
| Feed filter (all feeds) | ✅ | — | server-side | — | all `/feed/*` endpoints | `feed.repository.ts` NOT EXISTS subquery | `hidden_articles` | auth (owner) | backend jest suite |
| Localized in 9 languages | ✅ | `lib/l10n/*.arb` | — | — | — | — | — | — | — |
| Idempotent hide/unhide | ✅ | user-service HiddenArticlesService | — | — | — | ON CONFLICT DO NOTHING / 204 | — | auth (owner) | — |

---

## 10. Auth

| Feature | Status | Flutter file | Provider | Repository | API endpoint | Backend | DB table | Auth rule | Test |
|---|---|---|---|---|---|---|---|---|---|
| Email OTP login | ✅ | `features/auth/pages/login_page.dart` + `otp_page.dart` | `authStateProvider` | `AuthRepositoryImpl` | `POST /auth/otp/send` + `POST /auth/otp/verify` | auth-service | `users`, `otp_codes` | public | `auth_notifier_test.dart` |
| JWT access + refresh tokens | ✅ | `core/network/interceptors.dart` | `tokenStorageProvider` | TokenStorage | `POST /auth/refresh` | auth-service | `user_sessions` | public | `refresh_token_interceptor_test.dart` |
| Logout | ✅ | `features/profile/pages/profile_page.dart` | `authStateProvider.logout` | `AuthRepositoryImpl.logout` | `POST /auth/logout` | auth-service | `user_sessions` | auth required | `auth_notifier_test.dart` |
| Guest mode | ✅ | `core/router/app_router.dart:130` | `authStateProvider.isAuthenticated` | — | — | — | — | — | — |

---

## 11. Onboarding

| Feature | Status | Flutter file | Provider | Repository | API endpoint | Backend | DB table | Auth rule | Test |
|---|---|---|---|---|---|---|---|---|---|
| Language selection | ✅ | `features/onboarding/pages/language_selection_page.dart` | preferencesStorageProvider | SharedPreferences | `PATCH /users/me` (post-auth) | user-service | `users.language` | post-login | — |
| District selection | ✅ | `features/onboarding/pages/district_selection_page.dart` | preferencesStorageProvider | SharedPreferences | `PATCH /users/me` | user-service | `users.district` | post-login | — |
| Interests selection | ✅ | `features/onboarding/pages/interests_selection_page.dart` | preferencesStorageProvider | SharedPreferences | `PATCH /users/me` | user-service | `users.interests` | post-login | — |
| Notification permissions | ✅ | `features/onboarding/pages/notification_permissions_page.dart` | preferencesStorageProvider | SharedPreferences | — | — | — | — | — |
| Onboarding resume path | ✅ | `core/storage/storage_providers.dart:260-267` | preferencesStorageProvider | onboardingResumePath | — | — | — | — | — |

---

## 12. NexVaani Differentiation — Phase 1 (Trust · Why · Local Impact)

| Feature | Status | Flutter file | Provider | Repository | API endpoint | Backend | DB table | Auth rule | Test |
|---|---|---|---|---|---|---|---|---|---|
| Trust Card (detail sheet) | ✅ | `shared/widgets/article/trust_card_sheet.dart` | `articleDetailProvider` | `getArticleById(?includeTrust=true)` | `GET /articles/:id?includeTrust=true` | content-service ArticlesController | `publishers`, `article_source_links`, `article_verification_audit` | public read | `phase1_trust_indicator_test.dart` |
| Trust indicator (feed card) | ✅ | `shared/widgets/article/trust_indicator.dart` | feedProvider | `getFeed` → `GET /feed` | `GET /feed` | feed-service projects `verificationState` | `articles.verification_state` (015) | guest-safe | `phase1_trust_indicator_test.dart` |
| Why This Story (action sheet) | ✅ | `shared/widgets/article/why_this_story_sheet.dart` | feedProvider | `FeedReason` on preview | `GET /feed` (`feedReason` per article) | feed-service `computeFeedReason` | *(computed, not persisted)* | guest-safe | `phase1_why_this_story_test.dart` |
| Show fewer like this | ✅ | `why_this_story_sheet.dart` | preferencesStorageProvider | `PATCH /users/me/preferences` | `suppressedInterests` on next `GET /feed` | feed-service + user-service | `users.suppressed_category_slugs` | auth for sync | `personalization_sync_service_test.dart` |
| Feed refresh after Show fewer | ✅ | `why_this_story_sheet.dart` | `feedProvider.notifier.refresh()` | — | — | — | — | — | — |
| Local Impact section | ✅ | `shared/widgets/article/local_impact_section.dart` | `articleDetailProvider` | `getArticleById(?includeImpact=true)` | `GET /articles/:id?includeImpact=true` | content-service LocalImpactsModule | `local_impacts`, `local_impact_locations` | public read | `phase1_local_impact_test.dart` |
| Differentiation analytics | ✅ | `core/analytics/differentiation_analytics.dart` | `differentiationAnalyticsProvider` | fire-and-forget POST | `POST /events/differentiation` | analytics-service | `differentiation_events` | user/editor/admin | `differentiation-events.spec.ts` |
| Feed via feed-service (not /articles) | ✅ | `api_content_repository.dart` | feedProvider | `GET /feed` | `GET /feed` | feed-service | — | guest-safe | `api_content_repository_feed_personalization_test.dart` |
| Hyperlocal prefs on feed | ✅ | `content_providers.dart` | `_savedPersonalization` | `mandalId`, `localityId`, names | `GET /feed?mandalId=&localityId=` | feed-service | `users.mandal_id`, `users.locality_id` | guest-safe | — |
| Localized in 9 languages | ✅ | `lib/l10n/*.arb` | — | — | — | — | — | — | — |
