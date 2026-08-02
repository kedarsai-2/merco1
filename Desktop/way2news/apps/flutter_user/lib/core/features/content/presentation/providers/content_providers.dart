import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../database/database_service.dart';
import '../../../../network/dio_client.dart';
import '../../../../network/network_info.dart';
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
    ref.watch(databaseServiceProvider),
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

  Future<void> toggle(
    String articleId, {
    ArticlePreview? preview,
    ArticleDetail? detail,
  }) async {
    await _repo.toggleBookmark(articleId, preview: preview, detail: detail);
    state = _repo.getBookmarkedIds();
  }

  Future<void> clearAll() async {
    for (final id in state.toList()) {
      await _repo.toggleBookmark(id);
    }
    state = const <String>{};
  }

  bool isBookmarked(String id) => state.contains(id);

  /// Full cached content for a saved article — reads local storage only,
  /// never the network.
  Future<ArticleDetail?> getCachedArticle(String id) =>
      _repo.getCachedArticle(id);

  /// Refreshes the cached content for an already-saved article without
  /// resetting when it was originally saved.
  Future<void> refreshCache(ArticleDetail detail) => _repo.refreshCache(detail);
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
    final personalization = _savedPersonalization();
    if (content is FallbackContentRepository) {
      return content.getFeedWithFallbackStatus(
        categorySlug: categorySlug,
        limit: limit,
        cursor: cursor,
        languages: personalization.languages,
        interests: personalization.interests,
        district: personalization.district,
        mandalId: personalization.mandalId,
        localityId: personalization.localityId,
        mandalName: personalization.mandalName,
        localityName: personalization.localityName,
        suppressedInterests: personalization.suppressedInterests,
      );
    }
    return content
        .getFeed(
          categorySlug: categorySlug,
          limit: limit,
          cursor: cursor,
          languages: personalization.languages,
          interests: personalization.interests,
          district: personalization.district,
          mandalId: personalization.mandalId,
          localityId: personalization.localityId,
          mandalName: personalization.mandalName,
          localityName: personalization.localityName,
          suppressedInterests: personalization.suppressedInterests,
        )
        .then((result) => FallbackRead(result));
  }

  /// The device's saved onboarding personalization, read fresh on every feed
  /// request so a change in Settings takes effect on the next load/refresh
  /// without needing to reconstruct the notifier.
  ///
  /// Safe default: if preferences storage isn't available for any reason,
  /// this returns no filters at all rather than failing the feed load — an
  /// unfiltered feed is always a valid fallback.
  ({
    List<String>? languages,
    List<String>? interests,
    String? district,
    String? mandalId,
    String? localityId,
    String? mandalName,
    String? localityName,
    List<String>? suppressedInterests,
  }) _savedPersonalization() {
    try {
      final prefs = _ref.read(preferencesStorageProvider);
      final interests = prefs.interests;
      final district = prefs.district;
      final suppressed = prefs.suppressedCategories;
      return (
        languages: [prefs.languageCode],
        interests: interests.isEmpty ? null : interests.toList(),
        district: district,
        mandalId: prefs.mandalId,
        localityId: prefs.localityId,
        mandalName: prefs.mandalName,
        localityName: prefs.localityName,
        suppressedInterests:
            suppressed.isEmpty ? null : suppressed.toList(),
      );
    } catch (_) {
      return (
        languages: null,
        interests: null,
        district: null,
        mandalId: null,
        localityId: null,
        mandalName: null,
        localityName: null,
        suppressedInterests: null,
      );
    }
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

  /// Optimistically flips the like on [articleId] and persists it to the
  /// backend (`POST`/`DELETE /articles/:id/reactions`). On failure the local
  /// state is rolled back so the UI never reports a like the server rejected.
  Future<void> toggleReaction(String articleId, bool isLiked) async {
    final index = state.articles.indexWhere((a) => a.id == articleId);
    if (index == -1) return;
    final original = state.articles[index];
    // No-op if already in the requested state (avoids double-counting).
    if (original.isLiked == isLiked) return;

    state = state.copyWith(articles: _applyReaction(articleId, isLiked));

    final result = isLiked
        ? await _content.likeArticle(articleId)
        : await _content.unlikeArticle(articleId);
    if (!mounted) return;
    result.fold(
      (_) {
        // Roll back to the pre-tap like state/count for just this article.
        final i = state.articles.indexWhere((a) => a.id == articleId);
        if (i == -1) return;
        final rolled = [...state.articles];
        rolled[i] = rolled[i].copyWith(
          isLiked: original.isLiked,
          likeCount: original.likeCount,
        );
        state = state.copyWith(articles: rolled);
      },
      (_) {},
    );
  }

  List<ArticlePreview> _applyReaction(String articleId, bool isLiked) {
    return state.articles.map((article) {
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
    }).toList();
  }

  /// Optimistically removes [articleId] from the feed and persists the hide
  /// to the backend. On backend failure the article is restored to its
  /// original position. The caller is responsible for showing an Undo snackbar
  /// and calling [unhideStory] if the user taps it.
  Future<void> hideStory(String articleId) async {
    final index = state.articles.indexWhere((a) => a.id == articleId);
    if (index == -1) return;
    final original = state.articles[index];

    final updated = [...state.articles];
    updated.removeAt(index);
    state = state.copyWith(articles: updated);

    final result = await _content.hideArticle(articleId);
    if (!mounted) return;
    result.fold(
      (_) {
        final restored = [...state.articles];
        restored.insert(index.clamp(0, restored.length), original);
        state = state.copyWith(articles: restored);
      },
      (_) {},
    );
  }

  /// Re-inserts [article] at [originalIndex] and calls the backend to undo the
  /// hide. Guards against duplicate insertion (race condition: Undo tapped
  /// after a backend-triggered rollback already restored the article).
  Future<void> unhideStory(ArticlePreview article, int originalIndex) async {
    if (state.articles.any((a) => a.id == article.id)) return;

    final insertAt = originalIndex.clamp(0, state.articles.length);
    final restored = [...state.articles]..insert(insertAt, article);
    state = state.copyWith(articles: restored);

    final result = await _content.unhideArticle(article.id);
    if (!mounted) return;
    result.fold(
      (_) {
        final rolled = [...state.articles];
        rolled.removeWhere((a) => a.id == article.id);
        state = state.copyWith(articles: rolled);
      },
      (_) {},
    );
  }

  Future<_PersonalizedFeedPage> _fetchPersonalizedFeed(
    String userId, [
    String? cursor,
  ]) async {
    try {
      final personalization = _savedPersonalization();
      final response = await _dio.get<Map<String, dynamic>>(
        '/feed',
        queryParameters: {
          'userId': userId,
          'limit': FeedState.pageSize.toString(),
          if (cursor != null) 'cursor': cursor,
          if (personalization.languages != null &&
              personalization.languages!.isNotEmpty)
            'languages': personalization.languages!.join(','),
          if (personalization.interests != null &&
              personalization.interests!.isNotEmpty)
            'interests': personalization.interests!
                .map((i) => i.toLowerCase())
                .join(','),
          if (personalization.district != null &&
              personalization.district!.isNotEmpty)
            'district': personalization.district,
          if (personalization.mandalId != null &&
              personalization.mandalId!.isNotEmpty)
            'mandalId': personalization.mandalId,
          if (personalization.localityId != null &&
              personalization.localityId!.isNotEmpty)
            'localityId': personalization.localityId,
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
    ref.watch(networkInfoProvider),
  );
});

class ArticleDetailNotifier extends StateNotifier<ArticleDetailState> {
  ArticleDetailNotifier(
    this._id,
    this._content,
    this._bookmarks,
    this._networkInfo,
  ) : super(const ArticleDetailState(isLoading: true)) {
    load();
  }

  final String _id;
  final ContentRepository _content;
  final BookmarkedIdsNotifier _bookmarks;
  final NetworkInfo _networkInfo;

  /// Opening a saved article must never require a successful API request:
  /// while offline, this reads the local cache directly and never attempts
  /// the network at all (no timeout wait); while online, it prefers fresh
  /// content but falls back to the cache on failure, and refreshes the
  /// cache on success for anything already bookmarked (content stays
  /// current without ever clearing the saved status).
  Future<void> load() async {
    state = state.copyWith(
      isLoading: true,
      error: null,
      issue: null,
      isFallbackContent: false,
    );

    final online = await _networkInfo.isConnected;
    final cached = await _bookmarks.getCachedArticle(_id);
    // This notifier is a family member that watches the repository, bookmark,
    // and connectivity providers, so a sign-in/sign-out (or any rebuild of
    // `dioProvider`) disposes it mid-load. Assigning `state` after that throws
    // a StateError out of an async gap where nothing can catch it.
    if (!mounted) return;

    if (!online) {
      if (cached != null) {
        state = state.copyWith(
          isLoading: false,
          article: cached,
          error: null,
          issue: null,
          isFallbackContent: false,
        );
      } else {
        state = state.copyWith(
          isLoading: false,
          article: null,
          error: 'This saved story hasn\'t been downloaded yet. Connect to '
              'the internet to load it.',
          issue: const FeedIssue(
            kind: FeedIssueKind.offline,
            message: 'This saved story hasn\'t been downloaded yet. '
                'Connect to the internet to load it.',
          ),
          isFallbackContent: false,
        );
      }
      return;
    }

    final read = await _getArticleWithStatus();
    if (!mounted) return;
    read.result.fold(
      (f) {
        if (cached != null) {
          state = state.copyWith(
            isLoading: false,
            article: cached,
            error: null,
            issue: FeedIssue.fromFailure(f),
            isFallbackContent: true,
          );
          return;
        }
        state = state.copyWith(
          isLoading: false,
          error: f.userMessage,
          issue: FeedIssue.fromFailure(f),
          isFallbackContent: false,
        );
      },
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
        // Keep an already-saved story's offline copy current (requirement:
        // updates refresh cached content without clearing saved status).
        // ignore: unawaited_futures
        _bookmarks.refreshCache(article);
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

  Future<void> toggleBookmark() =>
      _bookmarks.toggle(_id, detail: state.article);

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
    this.unreadCount = 0,
  });

  final List<NotificationItem> items;
  final bool isLoading;
  final NotificationsIssue? issue;
  final Set<String> readSyncingIds;
  final Set<String> readFailedIds;

  /// Authoritative unread count from the backend (see
  /// `ContentRepository.getUnreadNotificationsCount`) — adjusted optimistically
  /// alongside [items] by [NotificationsNotifier.markRead]/[markAllRead], and
  /// rolled back together with [items] if the server call fails.
  final int unreadCount;

  String? get error => issue?.message;

  NotificationsState copyWith({
    List<NotificationItem>? items,
    bool? isLoading,
    NotificationsIssue? issue,
    Set<String>? readSyncingIds,
    Set<String>? readFailedIds,
    int? unreadCount,
    bool clearIssue = false,
  }) {
    return NotificationsState(
      items: items ?? this.items,
      isLoading: isLoading ?? this.isLoading,
      issue: clearIssue ? null : issue ?? this.issue,
      readSyncingIds: readSyncingIds ?? this.readSyncingIds,
      readFailedIds: readFailedIds ?? this.readFailedIds,
      unreadCount: unreadCount ?? this.unreadCount,
    );
  }
}

final notificationsProvider =
    StateNotifierProvider<NotificationsNotifier, NotificationsState>((ref) {
  return NotificationsNotifier(
    ref.watch(contentRepositoryProvider),
    networkInfo: ref.watch(networkInfoProvider),
  );
});

final unreadNotificationsCountProvider = Provider<int>((ref) {
  final authenticated = ref.watch(
    authStateProvider.select((state) => state.isAuthenticated),
  );
  if (!authenticated) return 0;
  return ref.watch(
    notificationsProvider.select((state) => state.unreadCount),
  );
});

class NotificationsNotifier extends StateNotifier<NotificationsState> {
  NotificationsNotifier(
    this._content, {
    required NetworkInfo networkInfo,
  })  : _networkInfo = networkInfo,
        super(const NotificationsState(isLoading: true)) {
    load();
    _connectivitySubscription =
        _networkInfo.connectionStream.listen(_onConnectivityChanged);
  }

  final ContentRepository _content;
  final NetworkInfo _networkInfo;
  StreamSubscription<bool>? _connectivitySubscription;
  bool _wasOnline = true;
  int _requestId = 0;

  @override
  void dispose() {
    _connectivitySubscription?.cancel();
    super.dispose();
  }

  /// Reconnect sync: when connectivity flips from offline to online, refresh
  /// from the server (the source of truth) and retry any mark-read calls that
  /// previously failed while offline.
  void _onConnectivityChanged(bool online) {
    final justReconnected = online && !_wasOnline;
    _wasOnline = online;
    if (!justReconnected) return;
    unawaited(_resync());
  }

  Future<void> _resync() async {
    await load();
    if (!mounted) return;
    for (final id in state.readFailedIds.toList()) {
      if (!mounted) return;
      await markRead(id);
    }
  }

  Future<void> load() async {
    final requestId = ++_requestId;
    state = state.copyWith(isLoading: true, clearIssue: true);
    // Both requests are started before either is awaited, so they run
    // concurrently rather than sequentially.
    final itemsFuture = _content.getNotifications();
    final countFuture = _content.getUnreadNotificationsCount();
    final itemsResult = await itemsFuture;
    final countResult = await countFuture;
    if (!mounted || requestId != _requestId) return;
    itemsResult.fold(
      (failure) => state = state.copyWith(
        isLoading: false,
        issue: NotificationsIssue.fromFailure(failure),
      ),
      (items) => state = state.copyWith(
        items: items,
        isLoading: false,
        // Fall back to a local count only if the dedicated endpoint failed —
        // the list call itself succeeded, so this is still a real count, just
        // not backend-authoritative.
        unreadCount: countResult.fold(
          (_) => items.where((item) => !item.isRead).length,
          (count) => count,
        ),
        clearIssue: true,
      ),
    );
  }

  /// Flips [id] to read immediately (optimistic), then confirms with the
  /// server. On failure, the item and unread count are rolled back and [id]
  /// is added to `readFailedIds` for retry (surfaced in the UI, and retried
  /// automatically on reconnect).
  Future<bool> markRead(String id) async {
    if (state.readSyncingIds.contains(id)) return false;
    final index = state.items.indexWhere((item) => item.id == id);
    if (index == -1) return false;
    final original = state.items[index];
    if (original.isRead) return true;

    final optimisticItems = [...state.items];
    optimisticItems[index] = original.copyWith(isRead: true);
    state = state.copyWith(
      items: optimisticItems,
      unreadCount: (state.unreadCount - 1).clamp(0, 1 << 31),
      readSyncingIds: {...state.readSyncingIds, id},
      readFailedIds: state.readFailedIds.difference({id}),
      clearIssue: true,
    );

    final result = await _content.markNotificationRead(id);
    if (!mounted) return false;
    return result.fold(
      (failure) {
        final rolledBack = [...state.items];
        final rollbackIndex = rolledBack.indexWhere((item) => item.id == id);
        if (rollbackIndex != -1) {
          rolledBack[rollbackIndex] = original;
        }
        state = state.copyWith(
          items: rolledBack,
          unreadCount: state.unreadCount + 1,
          readSyncingIds: state.readSyncingIds.difference({id}),
          readFailedIds: {...state.readFailedIds, id},
          issue: NotificationsIssue.fromFailure(failure),
        );
        return false;
      },
      (_) {
        state = state.copyWith(
          readSyncingIds: state.readSyncingIds.difference({id}),
          readFailedIds: state.readFailedIds.difference({id}),
          clearIssue: true,
        );
        return true;
      },
    );
  }

  /// Flips every currently-unread item to read immediately (optimistic), then
  /// confirms with a single batch server call. On failure, all of them are
  /// rolled back together.
  Future<bool> markAllRead() async {
    final unreadIds =
        state.items.where((item) => !item.isRead).map((i) => i.id).toSet();
    if (unreadIds.isEmpty) return true;

    final original = state.items;
    state = state.copyWith(
      items: state.items
          .map((item) =>
              unreadIds.contains(item.id) ? item.copyWith(isRead: true) : item)
          .toList(),
      unreadCount: 0,
      readSyncingIds: {...state.readSyncingIds, ...unreadIds},
      readFailedIds: state.readFailedIds.difference(unreadIds),
      clearIssue: true,
    );

    final result = await _content.markAllNotificationsRead();
    if (!mounted) return false;
    return result.fold(
      (failure) {
        state = state.copyWith(
          items: original,
          unreadCount: unreadIds.length,
          readSyncingIds: state.readSyncingIds.difference(unreadIds),
          readFailedIds: {...state.readFailedIds, ...unreadIds},
          issue: NotificationsIssue.fromFailure(failure),
        );
        return false;
      },
      (_) {
        state = state.copyWith(
          readSyncingIds: state.readSyncingIds.difference(unreadIds),
          readFailedIds: state.readFailedIds.difference(unreadIds),
          clearIssue: true,
        );
        return true;
      },
    );
  }
}

// ─── Related articles ────────────────────────────────────────────────────────

final relatedArticlesProvider =
    FutureProvider.family<List<ArticlePreview>, String>((ref, articleId) async {
  final result =
      await ref.read(contentRepositoryProvider).getRelatedArticles(articleId);
  return result.fold((_) => [], (articles) => articles);
});

// ─── Muted sources ───────────────────────────────────────────────────────────

final mutedSourcesProvider =
    StateNotifierProvider<MutedSourcesNotifier, Set<String>>((ref) {
  return MutedSourcesNotifier(ref.watch(contentRepositoryProvider));
});

class MutedSourcesNotifier extends StateNotifier<Set<String>> {
  MutedSourcesNotifier(this._repo) : super(const {}) {
    _load();
  }
  final ContentRepository _repo;

  Future<void> _load() async {
    final result = await _repo.getMutedSources();
    if (!mounted) return;
    result.fold((_) {}, (sources) => state = sources.toSet());
  }

  Future<void> mute(String sourceId) async {
    state = {...state, sourceId};
    await _repo.muteSource(sourceId);
  }

  Future<void> unmute(String sourceId) async {
    state = state.where((s) => s != sourceId).toSet();
    await _repo.unmuteSource(sourceId);
  }

  bool isMuted(String sourceId) => state.contains(sourceId);
}

// ─── Comments ────────────────────────────────────────────────────────────────

class CommentsState {
  const CommentsState({
    this.comments = const [],
    this.isLoading = false,
    this.isPosting = false,
    this.error,
    this.hasMore = false,
    this.nextCursor,
    this.expandedReplies = const {},
    this.replyLoading = const {},
  });

  final List<CommentPreview> comments;
  final bool isLoading;
  final bool isPosting;
  final String? error;
  final bool hasMore;
  final String? nextCursor;

  /// Comment IDs whose reply threads are currently expanded in the UI.
  final Set<String> expandedReplies;

  /// Comment IDs whose replies are currently being fetched.
  final Set<String> replyLoading;

  CommentsState copyWith({
    List<CommentPreview>? comments,
    bool? isLoading,
    bool? isPosting,
    String? error,
    bool? hasMore,
    Object? nextCursor = _unsetCursor,
    Set<String>? expandedReplies,
    Set<String>? replyLoading,
    bool clearError = false,
  }) {
    return CommentsState(
      comments: comments ?? this.comments,
      isLoading: isLoading ?? this.isLoading,
      isPosting: isPosting ?? this.isPosting,
      error: clearError ? null : error ?? this.error,
      hasMore: hasMore ?? this.hasMore,
      nextCursor: identical(nextCursor, _unsetCursor)
          ? this.nextCursor
          : nextCursor as String?,
      expandedReplies: expandedReplies ?? this.expandedReplies,
      replyLoading: replyLoading ?? this.replyLoading,
    );
  }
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

  static const _pageSize = 20;

  Future<void> load() async {
    state = state.copyWith(isLoading: true, clearError: true);
    final result = await _content.getComments(_articleId);
    // Same disposal hazard as ArticleDetailNotifier: this is a family member
    // watching contentRepositoryProvider, so an auth change mid-load disposes
    // it and a later `state =` would throw into an uncatchable async gap.
    if (!mounted) return;
    result.fold(
      (f) => state = CommentsState(error: f.userMessage),
      (comments) {
        final top = comments.where((c) => c.parentId == null).toList();
        state = CommentsState(
          comments: top,
          hasMore: top.length >= _pageSize,
          nextCursor: _cursorAfter(top),
        );
      },
    );
  }

  Future<void> loadMore() async {
    if (state.isLoading || !state.hasMore) return;
    final result = await _content.getComments(_articleId);
    if (!mounted) return;
    result.fold((_) {}, (comments) {
      final existingIds = state.comments.map((c) => c.id).toSet();
      final incoming = comments
          .where((c) => c.parentId == null && !existingIds.contains(c.id))
          .toList();
      state = state.copyWith(
        comments: [...state.comments, ...incoming],
        hasMore: incoming.length >= _pageSize,
        nextCursor: _cursorAfter([...state.comments, ...incoming]),
      );
    });
  }

  Future<bool> post(String body) async {
    if (state.isPosting) return false;
    state = state.copyWith(isPosting: true, clearError: true);
    final result = await _content.postComment(_articleId, body);
    if (!mounted) return false;
    return result.fold(
      (f) {
        state = state.copyWith(isPosting: false, error: f.userMessage);
        return false;
      },
      (comment) {
        state = state.copyWith(
          isPosting: false,
          comments: [comment, ...state.comments],
          clearError: true,
        );
        return true;
      },
    );
  }

  /// Loads (and expands) the reply thread for [commentId]. Replies are stored
  /// inline in [CommentsState.comments] carrying their `parentId`, and the UI
  /// renders them under the parent when it is in [expandedReplies].
  Future<void> loadReplies(String commentId) async {
    // Toggle collapse when already expanded.
    if (state.expandedReplies.contains(commentId)) {
      state = state.copyWith(
        expandedReplies: state.expandedReplies.difference({commentId}),
      );
      return;
    }

    final alreadyLoaded = state.comments.any((c) => c.parentId == commentId);
    if (alreadyLoaded) {
      state = state.copyWith(
        expandedReplies: {...state.expandedReplies, commentId},
      );
      return;
    }

    state = state.copyWith(
      replyLoading: {...state.replyLoading, commentId},
    );
    final result = await _content.getReplies(_articleId, commentId);
    if (!mounted) return;
    result.fold(
      (f) => state = state.copyWith(
        replyLoading: state.replyLoading.difference({commentId}),
        error: f.userMessage,
      ),
      (replies) {
        final parentIndex = state.comments.indexWhere((c) => c.id == commentId);
        final comments = [...state.comments];
        if (parentIndex != -1) {
          comments.insertAll(parentIndex + 1, replies);
        } else {
          comments.addAll(replies);
        }
        state = state.copyWith(
          comments: comments,
          expandedReplies: {...state.expandedReplies, commentId},
          replyLoading: state.replyLoading.difference({commentId}),
        );
      },
    );
  }

  Future<bool> postReply(String parentCommentId, String body) async {
    final result = await _content.postReply(_articleId, parentCommentId, body);
    if (!mounted) return false;
    return result.fold(
      (f) {
        state = state.copyWith(error: f.userMessage);
        return false;
      },
      (reply) {
        final parentIndex =
            state.comments.indexWhere((c) => c.id == parentCommentId);
        final comments = [...state.comments];
        if (parentIndex != -1) {
          comments[parentIndex] = comments[parentIndex].copyWith(
            replyCount: comments[parentIndex].replyCount + 1,
          );
          comments.insert(parentIndex + 1, reply);
        }
        state = state.copyWith(
          comments: comments,
          expandedReplies: {...state.expandedReplies, parentCommentId},
          clearError: true,
        );
        return true;
      },
    );
  }

  /// Optimistically toggles the like on [commentId], reverting on failure.
  Future<void> toggleReaction(String commentId) async {
    final index = state.comments.indexWhere((c) => c.id == commentId);
    if (index == -1) return;
    final original = state.comments[index];
    final optimistic = original.copyWith(
      isLiked: !original.isLiked,
      likeCount: (original.likeCount + (original.isLiked ? -1 : 1))
          .clamp(0, 1 << 31)
          .toInt(),
    );
    state = state.copyWith(comments: _replaceAt(index, optimistic));

    final result = await _content.toggleCommentReaction(_articleId, commentId);
    if (!mounted) return;
    result.fold(
      (_) {
        final i = state.comments.indexWhere((c) => c.id == commentId);
        if (i != -1) state = state.copyWith(comments: _replaceAt(i, original));
      },
      (updated) {
        final i = state.comments.indexWhere((c) => c.id == commentId);
        if (i != -1) {
          state = state.copyWith(
            comments: _replaceAt(
              i,
              state.comments[i].copyWith(
                isLiked: updated.isLiked,
                likeCount: updated.likeCount,
              ),
            ),
          );
        }
      },
    );
  }

  Future<bool> editComment(String commentId, String newBody) async {
    final result = await _content.editComment(_articleId, commentId, newBody);
    if (!mounted) return false;
    return result.fold(
      (f) {
        state = state.copyWith(error: f.userMessage);
        return false;
      },
      (updated) {
        final i = state.comments.indexWhere((c) => c.id == commentId);
        if (i != -1) {
          state = state.copyWith(
            comments: _replaceAt(
              i,
              state.comments[i].copyWith(body: updated.body, isEdited: true),
            ),
            clearError: true,
          );
        }
        return true;
      },
    );
  }

  Future<bool> deleteComment(String commentId) async {
    final original = state.comments;
    // Optimistically drop the comment (and any of its loaded replies).
    state = state.copyWith(
      comments: state.comments
          .where((c) => c.id != commentId && c.parentId != commentId)
          .toList(),
      expandedReplies: state.expandedReplies.difference({commentId}),
      clearError: true,
    );
    final result = await _content.deleteComment(_articleId, commentId);
    if (!mounted) return false;
    return result.fold(
      (f) {
        state = state.copyWith(comments: original, error: f.userMessage);
        return false;
      },
      (_) => true,
    );
  }

  Future<bool> reportComment(String commentId, String reason) async {
    final result = await _content.reportComment(_articleId, commentId, reason);
    if (!mounted) return false;
    return result.fold(
      (f) {
        state = state.copyWith(error: f.userMessage);
        return false;
      },
      (_) => true,
    );
  }

  List<CommentPreview> _replaceAt(int index, CommentPreview comment) {
    final comments = [...state.comments];
    comments[index] = comment;
    return comments;
  }

  String? _cursorAfter(List<CommentPreview> comments) {
    if (comments.isEmpty) return null;
    return comments.last.createdAt.toUtc().toIso8601String();
  }
}
