import 'package:flutter_user/core/error/failures.dart';
import 'package:flutter_user/core/error/typedefs.dart';
import 'package:flutter_user/core/features/content/domain/entities/content_entities.dart';
import 'package:flutter_user/core/features/content/domain/repositories/content_repository.dart';
import 'package:flutter_user/shared/models/article_preview.dart';
import 'package:flutter_user/shared/models/comment_preview.dart';

class FakeContentRepository implements ContentRepository {
  FakeContentRepository({
    this.categories = const [],
    this.feedPages = const [],
    this.breakingHeadline,
    this.feedError,
    this.categoriesError,
    this.articleError,
    this.articleDetails = const {},
    this.searchResults = const [],
    this.searchResultsByQuery = const {},
    this.searchSuggestions = const [],
    this.searchSuggestionsByQuery = const {},
    this.searchError,
    this.searchErrorsByQuery = const {},
    this.searchDelay = Duration.zero,
    this.searchDelaysByQuery = const {},
    this.commentPostError,
    this.notifications = const [],
    this.notificationsError,
    this.markNotificationError,
    this.markNotificationErrorsById = const {},
    this.markAllNotificationsError,
    this.unreadCount,
    this.unreadCountError,
    this.markReadDelay = Duration.zero,
    this.likeArticleError,
    this.unlikeArticleError,
    this.hideArticleError,
    this.unhideArticleError,
  });

  /// Records article ids passed to [likeArticle], in call order.
  final List<String> likedArticleIds = [];

  /// Records article ids passed to [unlikeArticle], in call order.
  final List<String> unlikedArticleIds = [];

  /// Records article ids passed to [hideArticle], in call order.
  final List<String> hiddenArticleIds = [];

  /// Records article ids passed to [unhideArticle], in call order.
  final List<String> unhiddenArticleIds = [];

  /// When set, [likeArticle] returns this failure instead of succeeding.
  final Failure? likeArticleError;

  /// When set, [unlikeArticle] returns this failure instead of succeeding.
  final Failure? unlikeArticleError;

  /// When set, [hideArticle] returns this failure instead of succeeding.
  final Failure? hideArticleError;

  /// When set, [unhideArticle] returns this failure instead of succeeding.
  final Failure? unhideArticleError;

  final List<CategoryItem> categories;
  final List<List<ArticlePreview>> feedPages;
  final String? breakingHeadline;
  final Failure? feedError;
  final Failure? categoriesError;
  final Failure? articleError;
  final Map<String, ArticleDetail> articleDetails;
  final List<ArticlePreview> searchResults;
  final Map<String, List<ArticlePreview>> searchResultsByQuery;
  final List<String> searchSuggestions;
  final Map<String, List<String>> searchSuggestionsByQuery;
  final Failure? searchError;
  final Map<String, Failure> searchErrorsByQuery;
  final Duration searchDelay;
  final Map<String, Duration> searchDelaysByQuery;
  final Failure? commentPostError;
  final List<NotificationItem> notifications;
  final Failure? notificationsError;

  /// Mutable (not final) so tests can simulate "the server recovered" —
  /// e.g. clearing it between a failed markRead and a retry — without
  /// constructing a whole new repository/notifier.
  Failure? markNotificationError;
  final Map<String, Failure> markNotificationErrorsById;
  final Failure? markAllNotificationsError;
  final int? unreadCount;
  final Failure? unreadCountError;

  /// Artificial delay before markNotificationRead resolves — widens the
  /// window for widget tests to observe an optimistic UI update before the
  /// (fake) server confirms or rejects it.
  final Duration markReadDelay;

  final List<String> markReadCalls = [];
  int markAllReadCallCount = 0;
  int unreadCountCallCount = 0;
  int notificationsCallCount = 0;

  int _feedCallCount = 0;
  int get feedCallCount => _feedCallCount;

  String? lastCategorySlug;
  String? lastCursor;
  int? lastLimit;
  List<String>? lastLanguages;
  List<String>? lastInterests;
  String? lastDistrict;
  List<String>? lastSuppressedInterests;

  @override
  ResultFuture<List<CategoryItem>> getCategories() async {
    if (categoriesError != null) return Left(categoriesError!);
    return Right(categories);
  }

  @override
  ResultFuture<List<ArticlePreview>> getFeed({
    String? categorySlug,
    int limit = 20,
    String? cursor,
    List<String>? languages,
    List<String>? interests,
    String? district,
    String? mandalId,
    String? localityId,
    String? mandalName,
    String? localityName,
    List<String>? suppressedInterests,
  }) async {
    _feedCallCount++;
    lastCategorySlug = categorySlug;
    lastCursor = cursor;
    lastLimit = limit;
    lastLanguages = languages;
    lastInterests = interests;
    lastDistrict = district;
    lastSuppressedInterests = suppressedInterests;
    if (feedError != null) return Left(feedError!);

    int page = 0;
    if (cursor != null && cursor != '0') {
      page = _feedCallCount - 1;
    } else if (categorySlug != null && categorySlug != 'all') {
      page = feedPages.length > 1 ? 1 : 0;
    }

    if (page >= feedPages.length) return const Right([]);
    return Right(feedPages[page]);
  }

  final List<String> getArticleByIdCalls = [];

  @override
  ResultFuture<ArticleDetail> getArticleById(String id) async {
    getArticleByIdCalls.add(id);
    if (articleError != null) return Left(articleError!);
    final article = articleDetails[id];
    return article == null
        ? const Left(Failure.notFound(message: 'not found'))
        : Right(article);
  }

  @override
  ResultFuture<List<ArticlePreview>> searchArticles(String query) async {
    final delay = searchDelaysByQuery[query] ?? searchDelay;
    if (delay > Duration.zero) {
      await Future<void>.delayed(delay);
    }
    final error = searchErrorsByQuery[query] ?? searchError;
    return error == null
        ? Right(searchResultsByQuery[query] ?? searchResults)
        : Left(error);
  }

  @override
  ResultFuture<List<String>> getSearchSuggestions(String query) async =>
      Right(searchSuggestionsByQuery[query] ?? searchSuggestions);

  @override
  ResultFuture<List<CommentPreview>> getComments(String articleId) async =>
      const Right([]);

  @override
  ResultFuture<CommentPreview> postComment(
          String articleId, String body) async =>
      commentPostError == null
          ? Right(CommentPreview(
              id: 'c1',
              authorName: 'You',
              body: body,
              createdAt: DateTime.now(),
            ))
          : Left(commentPostError!);

  @override
  ResultFuture<List<CommentPreview>> getReplies(
          String articleId, String commentId) async =>
      const Right([]);

  @override
  ResultFuture<CommentPreview> postReply(
          String articleId, String parentCommentId, String body) async =>
      Right(CommentPreview(
        id: 'r1',
        authorName: 'You',
        body: body,
        createdAt: DateTime.now(),
        parentId: parentCommentId,
      ));

  @override
  ResultFuture<CommentPreview> editComment(
          String articleId, String commentId, String newBody) async =>
      Right(CommentPreview(
        id: commentId,
        authorName: 'You',
        body: newBody,
        createdAt: DateTime.now(),
        isEdited: true,
      ));

  @override
  ResultFuture<void> deleteComment(String articleId, String commentId) async =>
      const Right(null);

  @override
  ResultFuture<CommentPreview> toggleCommentReaction(
          String articleId, String commentId) async =>
      Right(CommentPreview(
        id: commentId,
        authorName: 'You',
        body: '',
        createdAt: DateTime.now(),
      ));

  @override
  ResultFuture<void> likeArticle(String articleId) async {
    likedArticleIds.add(articleId);
    final error = likeArticleError;
    return error != null ? Left(error) : const Right(null);
  }

  @override
  ResultFuture<void> unlikeArticle(String articleId) async {
    unlikedArticleIds.add(articleId);
    final error = unlikeArticleError;
    return error != null ? Left(error) : const Right(null);
  }

  @override
  ResultFuture<void> hideArticle(String articleId) async {
    hiddenArticleIds.add(articleId);
    final error = hideArticleError;
    return error != null ? Left(error) : const Right(null);
  }

  @override
  ResultFuture<void> unhideArticle(String articleId) async {
    unhiddenArticleIds.add(articleId);
    final error = unhideArticleError;
    return error != null ? Left(error) : const Right(null);
  }

  @override
  ResultFuture<void> reportComment(
          String articleId, String commentId, String reason) async =>
      const Right(null);

  @override
  ResultFuture<void> reportArticle(String articleId, String reason) async =>
      const Right(null);

  @override
  ResultFuture<List<ArticlePreview>> getRelatedArticles(
          String articleId) async =>
      const Right([]);

  @override
  ResultFuture<List<String>> getMutedSources() async => const Right([]);

  @override
  ResultFuture<void> muteSource(String sourceId) async => const Right(null);

  @override
  ResultFuture<void> unmuteSource(String sourceId) async => const Right(null);

  @override
  ResultFuture<List<NotificationItem>> getNotifications() async {
    notificationsCallCount++;
    return notificationsError == null
        ? Right(notifications)
        : Left(notificationsError!);
  }

  @override
  ResultFuture<void> markNotificationRead(String id) async {
    markReadCalls.add(id);
    if (markReadDelay > Duration.zero) {
      await Future<void>.delayed(markReadDelay);
    }
    final error = markNotificationErrorsById[id] ?? markNotificationError;
    return error == null ? const Right(null) : Left(error);
  }

  @override
  ResultFuture<int> markAllNotificationsRead() async {
    markAllReadCallCount++;
    if (markAllNotificationsError != null) {
      return Left(markAllNotificationsError!);
    }
    return Right(notifications.where((n) => !n.isRead).length);
  }

  @override
  ResultFuture<int> getUnreadNotificationsCount() async {
    unreadCountCallCount++;
    if (unreadCountError != null) return Left(unreadCountError!);
    return Right(unreadCount ?? notifications.where((n) => !n.isRead).length);
  }

  @override
  Future<void> recordArticleRead(String articleId,
      {int readDurationSeconds = 0}) async {}

  @override
  Future<void> recordArticleShare(String articleId) async {}

  @override
  String? getBreakingHeadline() => breakingHeadline;
}

/// In-memory stand-in for BookmarksRepositoryImpl. [cachedContent] pre-seeds
/// the offline cache the same way a real, previously-hydrated sqflite row
/// would — pass an id with no entry to simulate a legacy ID-only bookmark.
class FakeBookmarksRepository implements BookmarksRepository {
  FakeBookmarksRepository([
    Iterable<String> initialIds = const [],
    Map<String, ArticleDetail> cachedContent = const {},
  ])  : _ids = {...initialIds},
        _cache = {...cachedContent};

  final Set<String> _ids;
  final Map<String, ArticleDetail> _cache;

  final List<String> toggleCalls = [];
  final List<String> refreshCacheCalls = [];

  @override
  Set<String> getBookmarkedIds() => _ids;

  @override
  Future<void> toggleBookmark(
    String articleId, {
    ArticlePreview? preview,
    ArticleDetail? detail,
  }) async {
    toggleCalls.add(articleId);
    final wasBookmarked = _ids.contains(articleId);
    if (wasBookmarked) {
      _ids.remove(articleId);
      // Mirrors the real implementation: unsaving deletes the cached copy.
      _cache.remove(articleId);
      return;
    }
    _ids.add(articleId);
    if (detail != null) {
      _cache[articleId] = detail;
    } else if (preview != null && (preview.content ?? '').isNotEmpty) {
      _cache[articleId] = _detailFromPreview(preview);
    }
    // else: left uncached — an ID-only save, same as the real repository
    // when neither preview nor detail carry usable content.
  }

  @override
  bool isBookmarked(String articleId) => _ids.contains(articleId);

  @override
  ResultFuture<List<ArticlePreview>> getBookmarkedArticles() async => Right(
        _ids
            .where(_cache.containsKey)
            .map((id) => _previewFromDetail(_cache[id]!))
            .toList(),
      );

  @override
  Future<ArticleDetail?> getCachedArticle(String id) async => _cache[id];

  @override
  Future<void> refreshCache(ArticleDetail detail) async {
    refreshCacheCalls.add(detail.id);
    if (_ids.contains(detail.id)) {
      _cache[detail.id] = detail;
    }
  }

  ArticleDetail _detailFromPreview(ArticlePreview preview) {
    return ArticleDetail(
      id: preview.id,
      title: preview.title,
      slug: preview.id,
      excerpt: preview.excerpt,
      content: preview.content ?? '',
      categoryId: preview.categorySlug,
      categoryName: preview.categoryName,
      categorySlug: preview.categorySlug,
      regionName: preview.locationName,
      imageUrl: preview.imageUrl,
      authorName: preview.authorName,
      publishedAt: preview.publishedAt,
    );
  }

  ArticlePreview _previewFromDetail(ArticleDetail detail) {
    return ArticlePreview(
      id: detail.id,
      title: detail.title,
      excerpt: detail.excerpt,
      content: detail.content,
      imageUrl: detail.imageUrl,
      categoryName: detail.categoryName,
      categorySlug: detail.categorySlug,
      locationName: detail.regionName,
      publishedAt: detail.publishedAt,
      authorName: detail.authorName,
      isBookmarked: true,
    );
  }
}

ArticlePreview preview({
  required String id,
  String title = 'Headline',
  String slug = 'politics',
}) {
  return ArticlePreview(
    id: id,
    title: title,
    categoryName: 'Politics',
    categorySlug: slug,
    publishedAt: DateTime(2026, 7, 7),
  );
}

List<ArticlePreview> page(int start, int count) {
  return List.generate(
    count,
    (i) => preview(id: 'art-${start + i}', title: 'Story ${start + i}'),
  );
}
