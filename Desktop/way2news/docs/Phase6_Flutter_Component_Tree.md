# Phase 6 — Flutter Component Tree
## Way2News Mobile Apps

---

## 1. Architecture Pattern

Both mobile apps use a **feature-first, clean-architecture** structure:

```
lib/
├── core/          # Infrastructure, shared utilities
├── features/      # Feature modules (each self-contained)
│   ├── <feature>/
│   │   ├── data/       # Data layer: models, repositories, datasources
│   │   ├── domain/     # Business logic: entities, usecases
│   │   └── presentation/# UI layer: widgets, screens, viewmodels
│   └── ...
├── shared/         # Shared widgets, themes, constants
└── utils/          # Helpers, extensions, validators
```

---

## 2. User Mobile App — Full Component Tree

```
App
│
├── MultiBlocProvider
│   ├── AuthBloc (auth state)
│   ├── FeedBloc (feed state)
│   ├── ArticleBloc (article detail state)
│   ├── NotificationBloc (notifications)
│   └── ThemeBloc (dark/light mode)
│
├── AppRouter (GoRouter)
│   │
│   ├── /home              → HomeScreen
│   │   ├── AppBar
│   │   │   ├── BreakingNewsBanner
│   │   │   │   ├── BreakingHeadlineText
│   │   │   │   └── DismissButton
│   │   │   └── ProfileAvatar
│   │   │
│   │   ├── StickyCategoryTabs
│   │   │   ├── CategoryTabChip (All)
│   │   │   ├── CategoryTabChip (Politics)
│   │   │   ├── CategoryTabChip (Sports)
│   │   │   └── ... (12 total)
│   │   │       └── ScrollableTabRow
│   │   │
│   │   ├── FeedListView (CustomScrollView)
│   │   │   ├── RefreshIndicator
│   │   │   │   └── SliverFillRemaining (skeleton on pull)
│   │   │   │
│   │   │   └── SliverList
│   │   │       └── ArticleCard (repeated)
│   │   │           ├── CachedNetworkImage
│   │   │           ├── ArticleHeadlineText
│   │   │           ├── ArticleSummaryText
│   │   │           ├── CategoryBadge
│   │   │           ├── LocationText
│   │   │           ├── TimeAgoText
│   │   │           └── ReporterAvatar
│   │   │
│   │   └── BottomNavigationBar
│   │       ├── HomeNavItem
│   │       ├── SearchNavItem
│   │       ├── BookmarkNavItem
│   │       └── ProfileNavItem
│   │
│   ├── /article/:id       → ArticleDetailScreen
│   │   ├── CustomScrollView
│   │   │   ├── SliverAppBar
│   │   │   │   ├── BackButton
│   │   │   │   └── ShareButton
│   │   │   │
│   │   │   ├── HeroImage (CachedNetworkImage)
│   │   │   │
│   │   │   ├── Headline (28sp, bold)
│   │   │   ├── Summary (16sp, secondary)
│   │   │   ├── MetadataRow
│   │   │   │   ├── CategoryBadge
│   │   │   │   ├── LocationText
│   │   │   │   ├── PublishedTime
│   │   │   │   └── ReporterInfoRow
│   │   │   │       ├── ReporterAvatar
│   │   │   │       └── ReporterNameText
│   │   │   │
│   │   │   ├── ArticleBodyText
│   │   │   │   ├── ParagraphText (dynamic font size)
│   │   │   │   ├── InlineImage (optional)
│   │   │   │   └── ImageCaptionText
│   │   │   │
│   │   │   ├── RelatedArticlesSection
│   │   │   │   └── HorizontalArticleList
│   │   │   │       └── RelatedArticleCard
│   │   │   │
│   │   │   └── CommentsSection
│   │   │       ├── CommentCountHeader
│   │   │       └── CommentList
│   │   │           └── CommentTile
│   │   │               ├── CommentAvatar
│   │   │               ├── CommentAuthorText
│   │   │               ├── CommentTimeText
│   │   │               ├── CommentBodyText
│   │   │               ├── LikeButton
│   │   │               └── ReplyButton
│   │   │
│   │   └── StickyBottomBar
│   │       ├── BookmarkButton
│   │       ├── CommentButton
│   │       ├── ShareButton
│   │       ├── FontSizeButton
│   │       └── TtsButton
│   │
│   ├── /search            → SearchScreen
│   │   ├── SearchAppBar
│   │   │   ├── SearchTextField
│   │   │   │   ├── PrefixIcon (search)
│   │   │   │   ├── InputField
│   │   │   │   └── ClearButton
│   │   │   └── BackButton
│   │   │
│   │   ├── SearchFiltersRow
│   │   │   ├── CategoryFilterChip (toggleable)
│   │   │   ├── DateFilterChip
│   │   │   └── DistrictFilterChip
│   │   │
│   │   ├── SearchSuggestionList
│   │   │   └── SuggestionTile
│   │   │       ├── SuggestionText
│   │   │       └── HighlightedMatch
│   │   │
│   │   └── SearchResultsView
│   │       ├── ResultCountText
│   │       └── ArticleCard (same as feed)
│   │
│   ├── /bookmarks         → BookmarkScreen
│   │   ├── AppBar ("Bookmarks")
│   │   └── BookmarkListView
│   │       └── BookmarkedArticleCard
│   │           ├── CachedNetworkImage
│   │           ├── ArticleHeadlineText
│   │           ├── PublishedTimeText
│   │           └── RemoveBookmarkButton
│   │
│   └── /profile           → ProfileScreen
│       ├── ProfileHeader
│       │   ├── AvatarCircle
│       │   ├── NameText
│       │   └── DistrictText
│       │
│       ├── StatsRow
│       │   ├── ReadCount
│       │   ├── BookmarkCount
│       │   └── FollowingCount
│       │
│       ├── SettingsListView
│       │   ├── LanguagePreferenceTile
│       │   ├── NotificationSettingsTile
│       │   ├── ReadingHistoryTile
│       │   ├── DarkModeSwitchTile
│       │   ├── FontSizeTile
│       │   └── AboutTile
│       │
│       └── LogoutButton
```

---

## 3. Reporter App — Full Component Tree

```
ReporterApp
│
├── MultiBlocProvider
│   ├── AuthBloc
│   ├── ReporterBloc
│   ├── ArticleBloc
│   └── MediaBloc
│
├── AppRouter
│   │
│   ├── /login             → LoginScreen
│   │   ├── EmployeeIdField
│   │   ├── PasswordField
│   │   └── LoginButton
│   │
│   ├── /dashboard         → DashboardScreen
│   │   ├── DashboardHeader
│   │   │   ├── WelcomeText
│   │   │   └── StatsRow (articles, earnings)
│   │   │
│   │   ├── AssignmentsSection
│   │   │   ├── SectionHeader ("Assignments")
│   │   │   └── AssignmentCard (repeated)
│   │   │       ├── AssignmentTitleText
│   │   │       ├── LocationText
│   │   │       ├── DueTimeText
│   │   │       ├── AcceptButton
│   │   │       └── DeclineButton
│   │   │
│   │   ├── PendingSection
│   │   │   ├── SectionHeader ("Pending Review")
│   │   │   └── PendingArticleCard
│   │   │       ├── HeadlineText
│   │   │       ├── StatusBadge (pending)
│   │   │       ├── SubmittedTimeText
│   │   │       └── ViewStatusButton
│   │   │
│   │   └── FloatingActionButton (+ Create Article)
│   │
│   ├── /create            → ArticleEditorScreen
│   │   ├── AppBar
│   │   │   ├── BackButton
│   │   │   ├── SaveDraftButton
│   │   │   └── SubmitButton
│   │   │
│   │   ├── HeadlineField
│   │   │   ├── HeadlineTextField
│   │   │   ├── CharacterCount (0/100)
│   │   │   └── AIHeadlineSuggestionChip
│   │   │
│   │   ├── ContentEditor
│   │   │   ├── Toolbar
│   │   │   │   ├── BoldButton
│   │   │   │   ├── ItalicButton
│   │   │   │   ├── HeadingButton
│   │   │   │   ├── LinkButton
│   │   │   │   └── ImageButton
│   │   │   └── MarkdownTextField
│   │   │
│   │   ├── MediaUploadSection
│   │   │   ├── MediaGrid
│   │   │   │   └── MediaThumbnail (repeated)
│   │   │   │       ├── ThumbnailImage
│   │   │   │       └── RemoveButton
│   │   │   ├── AddPhotoButton
│   │   │   ├── AddVideoButton
│   │   │   ├── AddAudioButton
│   │   │   └── UploadProgressIndicator
│   │   │
│   │   ├── AIAssistancePanel
│   │   │   ├── GrammarCheckCard
│   │   │   │   ├── ScoreCircle (0-100)
│   │   │   │   ├── SuggestionList
│   │   │   │   │   └── GrammarSuggestionTile
│   │   │   │   └── ApplyAllButton
│   │   │   │
│   │   │   ├── SummaryCard
│   │   │   │   ├── Label ("Generated Summary")
│   │   │   │   ├── SummaryText
│   │   │   │   └── EditSummaryButton
│   │   │   │
│   │   │   ├── TagsCard
│   │   │   │   ├── Label ("Suggested Tags")
│   │   │   │   ├── TagChipList
│   │   │   │   └── AddCustomTagField
│   │   │   │
│   │   │   └── CategorySuggestionCard
│   │   │       ├── CategoryBadge (primary)
│   │   │       ├── MatchPercentage
│   │   │       └── CategorySelector
│   │   │
│   │   └── LocationSection
│   │       ├── AutoLocationText
│   │       └── ChangeDistrictButton
│   │
│   └── /analytics          → AnalyticsScreen
│       ├── PeriodSelector (Week / Month)
│       ├── StatsGrid
│       │   ├── TotalViewsStat
│       │   ├── AvgReadTimeStat
│       │   ├── EngagementRateStat
│       │   └── EarningsStat
│       └── ArticlePerformanceList
│           └── PerformanceRow
│               ├── HeadlineText
│               ├── PublishedDate
│               ├── ViewCount
│               └── EngagementBar
```

---

## 4. Admin/Editor Dashboard (React)

```
App
│
├── BrowserRouter
│   ├── /login             → LoginPage
│   ├── /dashboard         → EditorDashboardPage
│   ├── /admin/users       → UserManagementPage
│   ├── /admin/analytics   → AnalyticsPage
│   └── /admin/settings    → SettingsPage
│
├── DashboardLayout
│   ├── Sidebar
│   │   ├── Logo
│   │   ├── Nav: Review Queue
│   │   ├── Nav: Scheduled
│   │   ├── Nav: Analytics
│   │   └── Nav: Settings
│   │
│   ├── Header
│   │   ├── NotificationBell (with count)
│   │   └── ProfileMenu
│   │
│   └── MainContent
│       └── Outlet
│
├── ReviewQueuePage
│   ├── FilterBar
│   │   ├── StatusFilter (All/Pending/Approved/Rejected)
│   │   ├── CategoryFilter
│   │   └── DateRangePicker
│   │
│   ├── ArticleTable
│   │   ├── TableHeader
│   │   │   ├── CheckboxColumn
│   │   │   ├── ThumbnailColumn
│   │   │   ├── HeadlineColumn
│   │   │   ├── ReporterColumn
│   │   │   ├── CategoryColumn
│   │   │   ├── StatusColumn
│   │   │   └── ActionsColumn
│   │   │
│   │   └── ArticleRow (repeated)
│   │       ├── Checkbox
│   │       ├── ThumbnailImage
│   │       ├── HeadlineCell
│   │       ├── ReporterCell
│   │       ├── CategoryBadge
│   │       ├── StatusBadge
│   │       └── ActionButtons
│   │           ├── ApproveButton
│   │           ├── RejectButton
│   │           └── EditButton
│   │
│   └── BulkActionsBar
│       ├── SelectAllCheckbox
│       ├── BulkApproveButton
│       └── BulkRejectButton
│
├── ArticleReviewModal
│   ├── ArticlePreview
│   │   ├── HeroImage
│   │   ├── HeadlineText
│   │   └── BodyPreview
│   │
│   ├── AIGeneratedPanel
│   │   ├── QualityScoreRing (0-100)
│   │   ├── GrammarIssuesList
│   │   ├── TagsList
│   │   └── CategorySuggestion
│   │
│   ├── ReporterCard
│   │   ├── Avatar
│   │   ├── Name
│   │   └── ApprovalRate
│   │
│   └── ActionButtons
│       ├── ApproveButton
│       │   └── [on click → SchedulePublishDialog]
│       │       ├── PublishNowButton
│       │       └── ScheduleDateTimePicker
│       │
│       ├── RequestChangesButton
│       │   └── [opens → ChangeRequestForm]
│       │       ├── ReasonTextArea
│       │       └── SendButton
│       │
│       └── RejectButton
│           └── [opens → RejectForm]
│               ├── ReasonTextArea (required)
│               └── ConfirmRejectButton
│
├── ImageCropperModal
│   ├── ImageCanvas
│   │   ├── CropOverlay
│   │   │   ├── Handle (top-left)
│   │   │   ├── Handle (top-right)
│   │   │   ├── Handle (bottom-left)
│   │   │   └── Handle (bottom-right)
│   │   └── AspectRatioSelector
│   │       ├── FreeButton
│   │       ├── 16:9Button
│   │       └── 4:3Button
│   │
│   └── ActionBar
│       ├── ResetButton
│       └── ApplyCropButton
```

---

## 5. Shared Widget Library

```
shared/
│
├── widgets/
│   │
│   ├── article_card.dart          # User + search list item
│   ├── article_card_horizontal.dart  # Related articles horizontal
│   ├── category_badge.dart        # Category chip with colour
│   ├── breaking_banner.dart       # Breaking news top bar
│   ├── category_tab.dart          # Sticky category tab
│   ├── skeleton_card.dart         # Feed loading placeholder
│   ├── skeleton_list.dart         # List loading placeholder
│   ├── loading_indicator.dart     # Standard spinner
│   ├── error_state.dart           # Error with retry
│   ├── empty_state.dart           # Empty list placeholder
│   ├── pull_to_refresh.dart       # Custom pull refresh
│   ├── time_ago_text.dart         # "2h ago" formatting
│   ├── location_text.dart         # "📍 Guntur" formatting
│   ├── avatar.dart                # Circular user avatar
│   ├── bottom_nav_bar.dart        # 4-tab bottom navigation
│   ├── notification_badge.dart    # Red badge overlay
│   ├── comment_tile.dart          # Single comment row
│   ├── bookmark_card.dart         # Saved article card
│   └── media_thumbnail.dart       # Image/video thumbnail
│
├── constants/
│   ├── colors.dart               # App colour constants
│   ├── typography.dart           # TextStyles
│   ├── spacing.dart              # 8px-grid constants
│   ├── assets.dart               # Image/icon paths
│   └── routes.dart               # Named route constants
│
└── extensions/
    ├── string_extensions.dart    # .capitalize(), .truncate()
    ├── date_extensions.dart      # .timeAgo(), .formatDate()
    ├── num_extensions.dart       # .compact(), .formatCount()
    └── context_extensions.dart   # .showSnack(), .showBottomSheet()
```

---

## 6. State Management

### 6.1 User App — Bloc Pattern

```dart
// Feed state
class FeedState extends Equatable {
  final FeedStatus status;  // initial, loading, success, failure
  final List<Article> articles;
  final bool hasReachedMax;
  final int currentPage;

  const FeedState({
    this.status = FeedStatus.initial,
    this.articles = const [],
    this.hasReachedMax = false,
    this.currentPage = 0,
  });
}

// Events
class FeedEvent {}
class LoadFeedEvent extends FeedEvent {}
class LoadMoreFeedEvent extends FeedEvent {}
class RefreshFeedEvent extends FeedEvent {}
class CategoryChangedEvent extends FeedEvent {
  final String categorySlug;
}
```

### 6.2 Repository Pattern

```dart
abstract class ArticleRepository {
  Future<List<Article>> getFeed({
    required int page,
    required int limit,
    String? categorySlug,
    String? districtId,
  });

  Future<Article> getArticle(String id);
  Future<List<Article>> search(String query, SearchFilters filters);
  Future<void> bookmark(String articleId);
  Future<void> unbookmark(String articleId);
  Future<List<Article>> getBookmarks();
}

class ArticleRepositoryImpl implements ArticleRepository {
  final ArticleRemoteDataSource remote;
  final ArticleLocalDataSource local;

  @override
  Future<List<Article>> getFeed(...) async {
    // Try cache first
    final cached = await local.getCachedFeed();
    if (cached != null && cached.isNotEmpty) return cached;

    // Fetch from API
    final articles = await remote.getFeed(page, limit, categorySlug, districtId);
    await local.cacheFeed(articles);
    return articles;
  }
}
```

### 6.3 Observer Pattern for Events

```
[Article Published]
  ├── FeedBloc → refresh feed
  ├── NotificationBloc → show push
  ├── BookmarkBloc → invalidate local cache
  └── SearchBloc → update search index
```

---

## 7. Navigation Architecture

### 7.1 GoRouter Configuration

```dart
final GoRouter _router = GoRouter(
  initialLocation: '/home',
  routes: [
    GoRoute(
      path: '/home',
      builder: (_, __) => const HomeScreen(),
    ),
    GoRoute(
      path: '/article/:id',
      builder: (_, state) => ArticleDetailScreen(
        articleId: state.pathParameters['id']!,
      ),
    ),
    GoRoute(
      path: '/search',
      builder: (_, __) => const SearchScreen(),
    ),
    GoRoute(
      path: '/bookmarks',
      builder: (_, __) => const BookmarkScreen(),
    ),
    GoRoute(
      path: '/profile',
      builder: (_, __) => const ProfileScreen(),
    ),
  ],
);
```

### 7.2 Deep Linking

| Deep Link | Destination |
|---|---|
| `way2news://article/abc123` | Article detail screen |
| `way2news://category/politics` | Home with politics filter |
| `way2news://search?q=irrigation` | Search with query pre-filled |
| `https://way2news.app/article/abc123` | App or web fallback |

---

*End of Phase 6 — next: Phase 7 Backend Architecture*