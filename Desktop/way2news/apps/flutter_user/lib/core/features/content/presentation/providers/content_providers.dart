import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../network/dio_client.dart';
import '../../../../storage/storage_providers.dart';
import '../../../../../shared/models/article_preview.dart';
import '../../../../../shared/models/comment_preview.dart';
import '../../data/api_content_repository.dart';
import '../../data/bookmarks_repository_impl.dart';
import '../../data/fallback_content_repository.dart';
import '../../data/local_content_repository.dart';
import '../../domain/entities/content_entities.dart';
import '../../domain/repositories/content_repository.dart';
import '../../../../../core/error/failures.dart';
import '../../../../../core/error/failure_user_message.dart';
import '../../../auth/presentation/providers/auth_providers.dart';

final contentRepositoryProvider = Provider<ContentRepository>((ref) {
  // Real-backend-first, offline-second. Reads degrade gracefully; writes
  // surface their errors so the UI never loses user intent.
  return FallbackContentRepository(
    ApiContentRepository(ref.watch(dioProvider)),
    LocalContentRepository(),
    allowSampleFallback: const bool.fromEnvironment('INTEGRATION_TEST_MODE') ||
        const bool.fromEnvironment('ALLOW_SAMPLE_CONTENT_FALLBACK'),
  );
});

/// User ID provider — resolves from secure storage.
final bookmarksRepositoryProvider = Provider<BookmarksRepository>((ref) {
  return BookmarksRepositoryImpl(
    ref.watch(sharedPreferencesProvider),
    ref.watch(dioProvider),
    ref.watch(contentRepositoryProvider),
  );
});

// ─── Bookmarks ───────────────────────────────────────────────────────────────

final bookmarkedIdsProvider =
    StateNotifierProvider<BookmarkedIdsNotifier, Set<String>>((ref) {
  return BookmarkedIdsNotifier(ref.watch(bookmarksRepositoryProvider));
});

class BookmarkedIdsNotifier extends StateNotifier<Set<String>> {
  BookmarkedIdsNotifier(this._repo) : super(_repo.getBookmarkedIds());
  final BookmarksRepository _repo;

  Future<void> toggle(String articleId) async {
    await _repo.toggleBookmark(articleId);
    state = _repo.getBookmarkedIds();
  }

  Future<void> clearAll() async {
    for (final id in state.toList()) {
      await _repo.toggleBookmark(id);
    }
    state = const <String>{};
  }

  bool isBookmarked(String id) => state.contains(id);
}

// ─── Feed ────────────────────────────────────────────────────────────────────

const _unsetCursor = Object();
const _unsetFeedIssue = Object();

enum FeedIssueKind {
  offline,
  timeout,
  server,
  error,
}

class FeedIssue {
  const FeedIssue({
    required this.kind,
    required this.message,
  });

  final FeedIssueKind kind;
  final String message;

  factory FeedIssue.fromFailure(Failure failure) {
    final message = failure.userMessage;
    if (failure is NetworkFailure &&
        (failure.message ?? '').toLowerCase().contains('timed out')) {
      return FeedIssue(kind: FeedIssueKind.timeout, message: message);
    }
    if (failure is NetworkFailure) {
      return FeedIssue(kind: FeedIssueKind.offline, message: message);
    }
    if (failure is ServerFailure) {
      return FeedIssue(kind: FeedIssueKind.server, message: message);
    }
    return FeedIssue(kind: FeedIssueKind.error, message: message);
  }

  String get label {
    return switch (kind) {
      FeedIssueKind.offline => 'Offline',
      FeedIssueKind.timeout => 'API timeout',
      FeedIssueKind.server => 'Server unavailable',
      FeedIssueKind.error => 'API unavailable',
    };
  }
}

class FeedState {
  const FeedState({
    this.articles = const [],
    this.categories = const [],
    this.selectedCategorySlug = 'all',
    this.isLoading = false,
    this.isRefreshing = false,
    this.isLoadingMore = false,
    this.hasMore = true,
    this.nextCursor,
    this.error,
    this.issue,
    this.isFallbackContent = false,
    this.breakingHeadline,
  });

  static const pageSize = 20;

  final List<ArticlePreview> articles;
  final List<CategoryItem> categories;
  final String selectedCategorySlug;
  final bool isLoading;
  final bool isRefreshing;
  final bool isLoadingMore;
  final bool hasMore;
  final String? nextCursor;
  final String? error;
  final FeedIssue? issue;
  final bool isFallbackContent;
  final String? breakingHeadline;

  FeedState copyWith({
    List<ArticlePreview>? articles,
    List<CategoryItem>? categories,
    String? selectedCategorySlug,
    bool? isLoading,
    bool? isRefreshing,
    bool? isLoadingMore,
    bool? hasMore,
    Object? nextCursor = _unsetCursor,
    String? error,
    Object? issue = _unsetFeedIssue,
    bool? isFallbackContent,
    String? breakingHeadline,
  }) {
    return FeedState(
      articles: articles ?? this.articles,
      categories: categories ?? this.categories,
      selectedCategorySlug: selectedCategorySlug ?? this.selectedCategorySlug,
      isLoading: isLoading ?? this.isLoading,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      hasMore: hasMore ?? this.hasMore,
      nextCursor: identical(nextCursor, _unsetCursor)
          ? this.nextCursor
          : nextCursor as String?,
      error: error,
      issue:
          identical(issue, _unsetFeedIssue) ? this.issue : issue as FeedIssue?,
      isFallbackContent: isFallbackContent ?? this.isFallbackContent,
      breakingHeadline: breakingHeadline ?? this.breakingHeadline,
    );
  }
}

final feedProvider = StateNotifierProvider<FeedNotifier, FeedState>((ref) {
  // Watch authState so FeedNotifier rebuilds reactively when login/logout changes userId.
  final authState = ref.watch(authStateProvider);
  return FeedNotifier(
    ref,
    ref.watch(contentRepositoryProvider),
    ref.watch(bookmarkedIdsProvider.notifier),
    ref.watch(dioProvider),
    authState.user?.id,
  );
});

class FeedNotifier extends StateNotifier<FeedState> {
  FeedNotifier(
      this._ref, this._content, this._bookmarks, this._dio, this._userId)
      : super(const FeedState(isLoading: true)) {
    Future.microtask(load);
  }

  final Ref _ref;
  final ContentRepository _content;
  final BookmarkedIdsNotifier _bookmarks;
  final Dio _dio;
  final String? _userId;
  int _loadRequestId = 0;

  bool _isCurrentRequest(int requestId) =>
      mounted && requestId == _loadRequestId;

  Future<void> load() async {
    final requestId = ++_loadRequestId;
    if (!_isCurrentRequest(requestId)) return;
    state = state.copyWith(
      isLoading: true,
      error: null,
      issue: null,
      isFallbackContent: false,
    );
    final userId = _userId;
    final categoriesFuture = _getCategoriesWithStatus();
    final personalizedFeedFuture =
        userId != null ? _fetchPersonalizedFeed(userId) : null;
    final feedFuture = userId == null
        ? _getFeedWithStatus(
            categorySlug: state.selectedCategorySlug == 'all'
                ? null
                : state.selectedCategorySlug,
            limit: FeedState.pageSize,
          )
        : null;

    List<ArticlePreview> articles;
    String? nextCursor;
    String? feedError;
    Failure? feedFallbackCause;

    if (personalizedFeedFuture != null) {
      // Authenticated: use feed-service for personalized feed
      final page = await personalizedFeedFuture;
      articles = page.articles;
      nextCursor = page.nextCursor;
      feedError = page.error;
    } else {
      // Guest: use content-service public feed
      final feedRead = await feedFuture!;
      articles = feedRead.result.fold((failure) {
        feedError = failure.userMessage;
        return [];
      }, (list) => list);
      nextCursor = _cursorAfter(articles);
      if (feedRead.usedFallback) {
        feedError = null;
        feedFallbackCause = feedRead.fallbackCause;
      }
    }

    final categoriesRead = await categoriesFuture;
    if (!_isCurrentRequest(requestId)) return;
    final feedIssue = feedFallbackCause == null
        ? null
        : FeedIssue.fromFailure(feedFallbackCause);
    final categoryIssue = categoriesRead.fallbackCause == null
        ? null
        : FeedIssue.fromFailure(categoriesRead.fallbackCause!);
    final issue = feedIssue ?? categoryIssue;
    final isFallbackContent =
        issue != null && feedError == null && articles.isNotEmpty;
    final articlesWithBookmarks = _withBookmarks(articles);
    final breakingHeadline = articlesWithBookmarks.any((a) => a.isBreaking)
        ? articlesWithBookmarks
            .firstWhere(
              (a) => a.isBreaking,
              orElse: () => articlesWithBookmarks.first,
            )
            .title
        : _content.getBreakingHeadline();
    categoriesRead.result.fold(
      (f) => state = state.copyWith(
        isLoading: false,
        error: f.userMessage,
        issue: FeedIssue.fromFailure(f),
        isFallbackContent: false,
      ),
      (categories) => state = state.copyWith(
        isLoading: false,
        categories: categories,
        articles: articlesWithBookmarks,
        hasMore: feedError == null &&
            articlesWithBookmarks.length == FeedState.pageSize &&
            nextCursor != null,
        nextCursor: nextCursor,
        error: feedError,
        issue: feedError == null ? issue : null,
        isFallbackContent: isFallbackContent,
        breakingHeadline: breakingHeadline,
      ),
    );
  }

  Future<void> refresh() async {
    final requestId = ++_loadRequestId;
    if (!_isCurrentRequest(requestId)) return;
    state = state.copyWith(
      isRefreshing: true,
      error: null,
      issue: null,
      isFallbackContent: false,
    );
    final userId = _userId;
    List<ArticlePreview> articles;
    String? nextCursor;
    String? feedError;
    FeedIssue? issue;

    if (userId != null && state.selectedCategorySlug == 'all') {
      final page = await _fetchPersonalizedFeed(userId);
      articles = page.articles;
      nextCursor = page.nextCursor;
      feedError = page.error;
    } else {
      final read = await _getFeedWithStatus(
        categorySlug: state.selectedCategorySlug == 'all'
            ? null
            : state.selectedCategorySlug,
        limit: FeedState.pageSize,
      );
      articles = read.result.fold((failure) {
        feedError = failure.userMessage;
        issue = FeedIssue.fromFailure(failure);
        return [];
      }, (list) => list);
      if (read.usedFallback) {
        feedError = null;
        issue = FeedIssue.fromFailure(read.fallbackCause!);
      }
      nextCursor = _cursorAfter(articles);
    }

    if (!_isCurrentRequest(requestId)) return;
    if (feedError != null) {
      state = state.copyWith(
        isRefreshing: false,
        error: feedError,
        issue: issue,
        isFallbackContent: false,
      );
      return;
    }
    state = state.copyWith(
      isRefreshing: false,
      articles: _withBookmarks(articles),
      hasMore: articles.length == FeedState.pageSize && nextCursor != null,
      nextCursor: nextCursor,
      error: null,
      issue: issue,
      isFallbackContent: issue != null && articles.isNotEmpty,
    );
  }

  Future<void> selectCategory(String slug) async {
    final requestId = ++_loadRequestId;
    if (!_isCurrentRequest(requestId)) return;
    state = state.copyWith(
      selectedCategorySlug: slug,
      isLoading: true,
      hasMore: true,
      nextCursor: null,
      error: null,
      issue: null,
      isFallbackContent: false,
    );
    final userId = _userId;
    List<ArticlePreview> articles;
    String? nextCursor;
    String? feedError;
    FeedIssue? issue;

    if (userId != null && slug == 'all') {
      final page = await _fetchPersonalizedFeed(userId);
      articles = page.articles;
      nextCursor = page.nextCursor;
      feedError = page.error;
    } else {
      final read = await _getFeedWithStatus(
        categorySlug: slug == 'all' ? null : slug,
        limit: FeedState.pageSize,
      );
      articles = read.result.fold((failure) {
        feedError = failure.userMessage;
        issue = FeedIssue.fromFailure(failure);
        return [];
      }, (list) => list);
      if (read.usedFallback) {
        feedError = null;
        issue = FeedIssue.fromFailure(read.fallbackCause!);
      }
      nextCursor = _cursorAfter(articles);
    }

    if (!_isCurrentRequest(requestId)) return;
    state = state.copyWith(
      isLoading: false,
      articles: _withBookmarks(articles),
      hasMore: feedError == null &&
          articles.length == FeedState.pageSize &&
          nextCursor != null,
      nextCursor: nextCursor,
      error: feedError,
      issue: feedError == null ? issue : null,
      isFallbackContent:
          feedError == null && issue != null && articles.isNotEmpty,
    );
  }

  Future<void> loadMore() async {
    if (state.isLoading ||
        state.isRefreshing ||
        state.isLoadingMore ||
        !state.hasMore) {
      return;
    }

    final requestId = ++_loadRequestId;
    if (!_isCurrentRequest(requestId)) return;
    state = state.copyWith(isLoadingMore: true, error: null, issue: null);
    final userId = _userId;
    List<ArticlePreview> incoming;
    String? nextCursor;
    String? feedError;
    FeedIssue? issue;

    if (userId != null && state.selectedCategorySlug == 'all') {
      final page = await _fetchPersonalizedFeed(userId, state.nextCursor);
      incoming = page.articles;
      nextCursor = page.nextCursor;
      feedError = page.error;
    } else {
      final read = await _getFeedWithStatus(
        categorySlug: state.selectedCategorySlug == 'all'
            ? null
            : state.selectedCategorySlug,
        limit: FeedState.pageSize,
        cursor: state.nextCursor,
      );
      incoming = read.result.fold((failure) {
        feedError = failure.userMessage;
        issue = FeedIssue.fromFailure(failure);
        return [];
      }, (list) => list);
      if (read.usedFallback) {
        feedError = null;
        issue = FeedIssue.fromFailure(read.fallbackCause!);
      }
      nextCursor = _cursorAfter(incoming);
    }

    if (!_isCurrentRequest(requestId)) return;
    if (feedError != null) {
      state = state.copyWith(
        isLoadingMore: false,
        error: feedError,
        issue: issue,
      );
      return;
    }
    final existingIds = state.articles.map((a) => a.id).toSet();
    final unique = incoming.where((a) => !existingIds.contains(a.id)).toList();
    state = state.copyWith(
      isLoadingMore: false,
      articles: _withBookmarks([...state.articles, ...unique]),
      hasMore: unique.isNotEmpty &&
          incoming.length == FeedState.pageSize &&
          nextCursor != null,
      nextCursor: nextCursor,
      error: null,
      issue: issue,
      isFallbackContent:
          state.isFallbackContent || (issue != null && incoming.isNotEmpty),
    );
  }

  Future<FallbackRead<List<CategoryItem>>> _getCategoriesWithStatus() {
    final content = _content;
    if (content is FallbackContentRepository) {
      return content.getCategoriesWithFallbackStatus();
    }
    return content.getCategories().then((result) => FallbackRead(result));
  }

  Future<FallbackRead<List<ArticlePreview>>> _getFeedWithStatus({
    String? categorySlug,
    int limit = 20,
    String? cursor,
  }) {
    final content = _content;
    if (content is FallbackContentRepository) {
      return content.getFeedWithFallbackStatus(
        categorySlug: categorySlug,
        limit: limit,
        cursor: cursor,
      );
    }
    return content
        .getFeed(categorySlug: categorySlug, limit: limit, cursor: cursor)
        .then((result) => FallbackRead(result));
  }

  /// Pre-fetch full story bodies for adjacent pages in the page-turn feed.
  void prefetchAround(int index) {
    for (final offset in [-1, 0, 1]) {
      final i = index + offset;
      if (i < 0 || i >= state.articles.length) continue;
      final article = state.articles[i];
      if (article.content == null || article.content!.isEmpty) {
        _ref.read(feedStoryBodyProvider(article.id).future);
      }
    }
  }

  void toggleReaction(String articleId, bool isLiked) {
    state = state.copyWith(
      articles: state.articles.map((article) {
        if (article.id != articleId) return article;
        final delta = isLiked && !article.isLiked
            ? 1
            : !isLiked && article.isLiked
                ? -1
                : 0;
        return article.copyWith(
          isLiked: isLiked,
          likeCount: (article.likeCount + delta).clamp(0, 1 << 31).toInt(),
        );
      }).toList(),
    );
  }

  Future<_PersonalizedFeedPage> _fetchPersonalizedFeed(
    String userId, [
    String? cursor,
  ]) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/feed',
        queryParameters: {
          'userId': userId,
          'limit': FeedState.pageSize.toString(),
          if (cursor != null) 'cursor': cursor,
        },
      );
      return _PersonalizedFeedPage(
        articles: _extractArticles(response.data),
        nextCursor: _extractNextCursor(response.data),
      );
    } catch (_) {
      return const _PersonalizedFeedPage(
        articles: [],
        error: 'Could not load personalized stories. Try again.',
      );
    }
  }

  String? _extractNextCursor(dynamic data) {
    if (data is! Map) return null;
    final direct = data['nextCursor'] ?? data['next_cursor'];
    if (direct != null && direct.toString().isNotEmpty) {
      return direct.toString();
    }
    final nested = data['data'];
    if (nested is Map) {
      final value = nested['nextCursor'] ?? nested['next_cursor'];
      if (value != null && value.toString().isNotEmpty) {
        return value.toString();
      }
    }
    return null;
  }

  String? _cursorAfter(List<ArticlePreview> articles) {
    if (articles.isEmpty) return null;
    return articles.last.publishedAt?.toUtc().toIso8601String();
  }

  List<ArticlePreview> _extractArticles(dynamic data) {
    if (data is List) {
      return data
          .whereType<Map<String, dynamic>>()
          .map((a) => ArticlePreview(
                id: a['id']?.toString() ?? '',
                title: a['title']?.toString() ?? '',
                excerpt: a['excerpt']?.toString(),
                content: a['content']?.toString() ?? '',
                imageUrl: a['imageUrl']?.toString(),
                categoryName: a['categoryName']?.toString() ?? '',
                categorySlug: a['categorySlug']?.toString() ?? '',
                locationName: a['regionName']?.toString() ?? '',
                publishedAt:
                    DateTime.tryParse(a['publishedAt']?.toString() ?? ''),
                authorName: a['authorName']?.toString() ?? '',
                authorAvatarUrl: a['authorAvatarUrl']?.toString(),
                isBreaking: a['breaking'] == true,
                isFeatured: a['featured'] == true,
                isBookmarked: false,
                likeCount: int.tryParse(a['likeCount']?.toString() ?? '') ?? 0,
                commentCount:
                    int.tryParse(a['commentCount']?.toString() ?? '') ?? 0,
                isLiked: false,
                aiSummary: a['aiSummary']?.toString(),
              ))
          .toList();
    }
    if (data is Map && data['articles'] is List) {
      return _extractArticles(data['articles']);
    }
    return [];
  }

  List<ArticlePreview> _withBookmarks(List<ArticlePreview> articles) {
    return articles
        .map((a) => a.copyWith(isBookmarked: _bookmarks.isBookmarked(a.id)))
        .toList();
  }
}

class _PersonalizedFeedPage {
  const _PersonalizedFeedPage({
    required this.articles,
    this.nextCursor,
    this.error,
  });

  final List<ArticlePreview> articles;
  final String? nextCursor;
  final String? error;
}

/// Lazy-loaded story body for feed pages missing inline content.
final feedStoryBodyProvider =
    FutureProvider.family<String?, String>((ref, articleId) async {
  final fromFeed = ref.watch(
    feedProvider.select((feed) {
      for (final article in feed.articles) {
        if (article.id == articleId) return article.content;
      }
      return null;
    }),
  );
  if (fromFeed != null && fromFeed.isNotEmpty) return fromFeed;

  final result =
      await ref.read(contentRepositoryProvider).getArticleById(articleId);
  return result.fold((_) => null, (detail) => detail.content);
});

// ─── Article detail ──────────────────────────────────────────────────────────

class ArticleDetailState {
  const ArticleDetailState({
    this.article,
    this.isLoading = false,
    this.error,
    this.issue,
    this.isFallbackContent = false,
    this.isLiked = false,
  });

  final ArticleDetail? article;
  final bool isLoading;
  final String? error;
  final FeedIssue? issue;
  final bool isFallbackContent;
  final bool isLiked;

  ArticleDetailState copyWith({
    ArticleDetail? article,
    bool? isLoading,
    String? error,
    Object? issue = _unsetFeedIssue,
    bool? isFallbackContent,
    bool? isLiked,
  }) {
    return ArticleDetailState(
      article: article ?? this.article,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      issue:
          identical(issue, _unsetFeedIssue) ? this.issue : issue as FeedIssue?,
      isFallbackContent: isFallbackContent ?? this.isFallbackContent,
      isLiked: isLiked ?? this.isLiked,
    );
  }
}

final articleDetailProvider = StateNotifierProvider.family<
    ArticleDetailNotifier, ArticleDetailState, String>((ref, id) {
  return ArticleDetailNotifier(
    id,
    ref.watch(contentRepositoryProvider),
    ref.watch(bookmarkedIdsProvider.notifier),
  );
});

class ArticleDetailNotifier extends StateNotifier<ArticleDetailState> {
  ArticleDetailNotifier(this._id, this._content, this._bookmarks)
      : super(const ArticleDetailState(isLoading: true)) {
    load();
  }

  final String _id;
  final ContentRepository _content;
  final BookmarkedIdsNotifier _bookmarks;

  Future<void> load() async {
    state = state.copyWith(
      isLoading: true,
      error: null,
      issue: null,
      isFallbackContent: false,
    );
    final read = await _getArticleWithStatus();
    read.result.fold(
      (f) => state = state.copyWith(
        isLoading: false,
        error: f.userMessage,
        issue: FeedIssue.fromFailure(f),
        isFallbackContent: false,
      ),
      (article) {
        final issue = read.fallbackCause == null
            ? null
            : FeedIssue.fromFailure(read.fallbackCause!);
        state = state.copyWith(
          isLoading: false,
          article: article,
          error: null,
          issue: issue,
          isFallbackContent: issue != null,
        );
        // Best-effort read tracking for /users/me/history (non-blocking).
        // ignore: unawaited_futures
        _content.recordArticleRead(article.id);
      },
    );
  }

  Future<FallbackRead<ArticleDetail>> _getArticleWithStatus() {
    final content = _content;
    if (content is FallbackContentRepository) {
      return content.getArticleByIdWithFallbackStatus(_id);
    }
    return content.getArticleById(_id).then((result) => FallbackRead(result));
  }

  Future<void> toggleBookmark() => _bookmarks.toggle(_id);

  bool get isBookmarked => _bookmarks.isBookmarked(_id);

  void toggleLike() => state = state.copyWith(isLiked: !state.isLiked);
}

// ─── Search ──────────────────────────────────────────────────────────────────

enum SearchViewState {
  initialDiscovery,
  focusedInput,
  typingDebouncing,
  loading,
  results,
  noResults,
  offline,
  error,
}

class SearchState {
  const SearchState({
    this.query = '',
    this.results = const [],
    this.suggestions = const [],
    this.categories = const [],
    this.viewState = SearchViewState.initialDiscovery,
    this.isSearching = false,
    this.hasSearched = false,
    this.error,
    this.savedScrollOffset = 0,
  });

  final String query;
  final List<ArticlePreview> results;
  final List<String> suggestions;
  final List<CategoryItem> categories;
  final SearchViewState viewState;
  final bool isSearching;
  final bool hasSearched;
  final String? error;
  final double savedScrollOffset;

  SearchState copyWith({
    String? query,
    List<ArticlePreview>? results,
    List<String>? suggestions,
    List<CategoryItem>? categories,
    SearchViewState? viewState,
    bool? isSearching,
    bool? hasSearched,
    String? error,
    double? savedScrollOffset,
  }) {
    return SearchState(
      query: query ?? this.query,
      results: results ?? this.results,
      suggestions: suggestions ?? this.suggestions,
      categories: categories ?? this.categories,
      viewState: viewState ?? this.viewState,
      isSearching: isSearching ?? this.isSearching,
      hasSearched: hasSearched ?? this.hasSearched,
      error: error,
      savedScrollOffset: savedScrollOffset ?? this.savedScrollOffset,
    );
  }
}

final searchProvider =
    StateNotifierProvider<SearchNotifier, SearchState>((ref) {
  return SearchNotifier(
    ref.watch(contentRepositoryProvider),
    ref.watch(bookmarkedIdsProvider.notifier),
  );
});

class SearchNotifier extends StateNotifier<SearchState> {
  SearchNotifier(this._content, this._bookmarks) : super(const SearchState());
  final ContentRepository _content;
  final BookmarkedIdsNotifier _bookmarks;
  int _suggestionRequestId = 0;
  int _searchRequestId = 0;
  Timer? _debounceTimer;

  Future<void> loadDiscovery() async {
    final current = state;
    if (current.categories.isNotEmpty) return;
    final result = await _content.getCategories();
    if (!mounted) return;
    result.fold(
      (_) {},
      (categories) => state = state.copyWith(categories: categories),
    );
  }

  void focusInput() {
    if (state.query.trim().isEmpty && !state.hasSearched) {
      state = state.copyWith(viewState: SearchViewState.focusedInput);
    }
  }

  void updateQuery(String query) {
    _debounceTimer?.cancel();
    final requestId = ++_suggestionRequestId;
    final q = query.trim();
    if (q.isEmpty) {
      state = state.copyWith(
        query: '',
        suggestions: const [],
        results: const [],
        viewState: SearchViewState.focusedInput,
        isSearching: false,
        hasSearched: false,
        error: null,
      );
      return;
    }
    state = state.copyWith(
      query: query,
      suggestions: const [],
      viewState: SearchViewState.typingDebouncing,
      isSearching: false,
      error: null,
    );
    _debounceTimer = Timer(const Duration(milliseconds: 350), () {
      _loadSuggestionsAndSearch(q, requestId);
    });
  }

  Future<void> _loadSuggestionsAndSearch(String query, int requestId) async {
    if (query.length >= 2) {
      final result = await _content.getSearchSuggestions(query);
      if (!mounted || requestId != _suggestionRequestId) return;
      result.fold(
        (_) {},
        (suggestions) => state = state.copyWith(suggestions: suggestions),
      );
    }
    await search(query);
  }

  Future<void> updateQueryNow(String query) async {
    _debounceTimer?.cancel();
    final requestId = ++_suggestionRequestId;
    state = state.copyWith(
      query: query,
      suggestions: const [],
      viewState: SearchViewState.typingDebouncing,
      error: null,
    );
    if (query.trim().length < 2) return;
    final result = await _content.getSearchSuggestions(query);
    if (!mounted || requestId != _suggestionRequestId) return;
    result.fold(
      (_) {},
      (suggestions) => state = state.copyWith(suggestions: suggestions),
    );
  }

  Future<void> search([String? query]) async {
    _debounceTimer?.cancel();
    final q = (query ?? state.query).trim();
    if (q.isEmpty) return;
    _suggestionRequestId++;
    final requestId = ++_searchRequestId;
    state = state.copyWith(
      query: q,
      isSearching: true,
      hasSearched: true,
      viewState: SearchViewState.loading,
      error: null,
    );
    final result = await _content.searchArticles(q);
    if (!mounted || requestId != _searchRequestId) return;
    result.fold(
      (f) => state = state.copyWith(
        query: q,
        results: const [],
        isSearching: false,
        hasSearched: true,
        viewState: f is NetworkFailure
            ? SearchViewState.offline
            : SearchViewState.error,
        error: f.userMessage,
      ),
      (results) {
        final mapped = results
            .map((a) => a.copyWith(isBookmarked: _bookmarks.isBookmarked(a.id)))
            .toList();
        state = state.copyWith(
          query: q,
          isSearching: false,
          hasSearched: true,
          results: mapped,
          viewState: mapped.isEmpty
              ? SearchViewState.noResults
              : SearchViewState.results,
          error: null,
        );
      },
    );
  }

  void clear() {
    _debounceTimer?.cancel();
    _suggestionRequestId++;
    _searchRequestId++;
    state = SearchState(categories: state.categories);
  }

  void saveScrollOffset(double offset) {
    state = state.copyWith(savedScrollOffset: offset);
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    super.dispose();
  }
}

// ─── Bookmarks list ──────────────────────────────────────────────────────────

final bookmarksListProvider = FutureProvider<List<ArticlePreview>>((ref) async {
  ref.watch(bookmarkedIdsProvider);
  final result =
      await ref.watch(bookmarksRepositoryProvider).getBookmarkedArticles();
  return result.fold((_) => <ArticlePreview>[], (list) => list);
});

// ─── Notifications ─────────────────────────────────────────────────────────────

enum NotificationsIssueKind {
  offline,
  error,
}

class NotificationsIssue {
  const NotificationsIssue({
    required this.kind,
    required this.message,
  });

  final NotificationsIssueKind kind;
  final String message;

  factory NotificationsIssue.fromFailure(Failure failure) {
    final msg = failure.map(
      server: (f) => f.message,
      network: (f) => f.message,
      unauthorized: (f) => f.message,
      forbidden: (f) => f.message,
      notFound: (f) => f.message,
      validation: (f) => f.message,
      conflict: (f) => f.message,
      rateLimit: (f) => f.message,
      cache: (f) => f.message,
      mfaRequired: (_) => null,
      refreshTokenExpired: (_) => null,
      unknown: (f) => f.message,
    );
    final isRaw = msg != null &&
        (msg.toLowerCase().contains('socket') ||
            msg.toLowerCase().contains('sql') ||
            msg.toLowerCase().contains('database') ||
            msg.toLowerCase().contains('exception') ||
            msg.toLowerCase().contains('internal'));
    return NotificationsIssue(
      kind: failure is NetworkFailure
          ? NotificationsIssueKind.offline
          : NotificationsIssueKind.error,
      message: (msg != null && !isRaw)
          ? msg
          : (failure is NetworkFailure
              ? 'Alerts need a connection. Try again when you are online.'
              : 'Alerts are unavailable. Please try again.'),
    );
  }
}

class NotificationsState {
  const NotificationsState({
    this.items = const [],
    this.isLoading = false,
    this.issue,
    this.readSyncingIds = const {},
    this.readFailedIds = const {},
  });

  final List<NotificationItem> items;
  final bool isLoading;
  final NotificationsIssue? issue;
  final Set<String> readSyncingIds;
  final Set<String> readFailedIds;

  String? get error => issue?.message;

  NotificationsState copyWith({
    List<NotificationItem>? items,
    bool? isLoading,
    NotificationsIssue? issue,
    Set<String>? readSyncingIds,
    Set<String>? readFailedIds,
    bool clearIssue = false,
  }) {
    return NotificationsState(
      items: items ?? this.items,
      isLoading: isLoading ?? this.isLoading,
      issue: clearIssue ? null : issue ?? this.issue,
      readSyncingIds: readSyncingIds ?? this.readSyncingIds,
      readFailedIds: readFailedIds ?? this.readFailedIds,
    );
  }
}

final notificationsProvider =
    StateNotifierProvider<NotificationsNotifier, NotificationsState>((ref) {
  return NotificationsNotifier(ref.watch(contentRepositoryProvider));
});

final unreadNotificationsCountProvider = Provider<int>((ref) {
  final authenticated = ref.watch(
    authStateProvider.select((state) => state.isAuthenticated),
  );
  if (!authenticated) return 0;
  return ref.watch(
    notificationsProvider.select(
      (state) => state.items.where((item) => !item.isRead).length,
    ),
  );
});

class NotificationsNotifier extends StateNotifier<NotificationsState> {
  NotificationsNotifier(this._content)
      : super(const NotificationsState(isLoading: true)) {
    load();
  }

  final ContentRepository _content;
  int _requestId = 0;

  Future<void> load() async {
    final requestId = ++_requestId;
    state = state.copyWith(isLoading: true, clearIssue: true);
    final result = await _content.getNotifications();
    if (!mounted || requestId != _requestId) return;
    result.fold(
      (failure) => state = state.copyWith(
        isLoading: false,
        issue: NotificationsIssue.fromFailure(failure),
      ),
      (items) => state = state.copyWith(
        items: items,
        isLoading: false,
        clearIssue: true,
      ),
    );
  }

  Future<bool> markRead(String id) async {
    if (state.readSyncingIds.contains(id)) return false;
    state = state.copyWith(
      readSyncingIds: {...state.readSyncingIds, id},
      readFailedIds: state.readFailedIds.difference({id}),
      clearIssue: true,
    );
    final result = await _content.markNotificationRead(id);
    if (!mounted) return false;
    return result.fold(
      (failure) {
        state = state.copyWith(
          readSyncingIds: state.readSyncingIds.difference({id}),
          readFailedIds: {...state.readFailedIds, id},
          issue: NotificationsIssue.fromFailure(failure),
        );
        return false;
      },
      (_) {
        state = state.copyWith(
          items: state.items
              .map((item) => item.id == id ? _asRead(item) : item)
              .toList(),
          readSyncingIds: state.readSyncingIds.difference({id}),
          readFailedIds: state.readFailedIds.difference({id}),
          clearIssue: true,
        );
        return true;
      },
    );
  }

  Future<bool> markAllRead() async {
    var allSynced = true;
    for (final item in state.items.where((item) => !item.isRead).toList()) {
      final synced = await markRead(item.id);
      allSynced = allSynced && synced;
    }
    return allSynced;
  }

  NotificationItem _asRead(NotificationItem item) {
    return NotificationItem(
      id: item.id,
      title: item.title,
      body: item.body,
      createdAt: item.createdAt,
      articleId: item.articleId,
      isRead: true,
      type: item.type,
    );
  }
}

// ─── Comments ────────────────────────────────────────────────────────────────

class CommentsState {
  const CommentsState({
    this.comments = const [],
    this.isLoading = false,
    this.isPosting = false,
    this.error,
  });

  final List<CommentPreview> comments;
  final bool isLoading;
  final bool isPosting;
  final String? error;
}

final commentsProvider =
    StateNotifierProvider.family<CommentsNotifier, CommentsState, String>(
        (ref, articleId) {
  return CommentsNotifier(
    articleId,
    ref.watch(contentRepositoryProvider),
  );
});

class CommentsNotifier extends StateNotifier<CommentsState> {
  CommentsNotifier(this._articleId, this._content)
      : super(const CommentsState(isLoading: true)) {
    load();
  }

  final String _articleId;
  final ContentRepository _content;

  Future<void> load() async {
    final result = await _content.getComments(_articleId);
    result.fold(
      (f) => state = CommentsState(error: f.userMessage),
      (comments) => state = CommentsState(comments: comments),
    );
  }

  Future<bool> post(String body) async {
    if (state.isPosting) return false;
    state = CommentsState(comments: state.comments, isPosting: true);
    final result = await _content.postComment(_articleId, body);
    return result.fold(
      (f) {
        state = CommentsState(
          comments: state.comments,
          error: f.userMessage,
        );
        return false;
      },
      (comment) {
        state = CommentsState(
          comments: [comment, ...state.comments],
        );
        return true;
      },
    );
  }
}
