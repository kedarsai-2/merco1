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
  });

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
  final Failure? markNotificationError;
  final Map<String, Failure> markNotificationErrorsById;

  int _feedCallCount = 0;
  int get feedCallCount => _feedCallCount;

  String? lastCategorySlug;
  String? lastCursor;
  int? lastLimit;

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
  }) async {
    _feedCallCount++;
    lastCategorySlug = categorySlug;
    lastCursor = cursor;
    lastLimit = limit;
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

  @override
  ResultFuture<ArticleDetail> getArticleById(String id) async {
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
  ResultFuture<List<NotificationItem>> getNotifications() async =>
      notificationsError == null
          ? Right(notifications)
          : Left(notificationsError!);

  @override
  ResultFuture<void> markNotificationRead(String id) async =>
      (markNotificationErrorsById[id] ?? markNotificationError) == null
          ? const Right(null)
          : Left(markNotificationErrorsById[id] ?? markNotificationError!);

  @override
  Future<void> recordArticleRead(String articleId,
      {int readDurationSeconds = 0}) async {}

  @override
  String? getBreakingHeadline() => breakingHeadline;
}

class FakeBookmarksRepository implements BookmarksRepository {
  FakeBookmarksRepository([Iterable<String> initialIds = const []])
      : _ids = {...initialIds};

  final Set<String> _ids;

  @override
  Set<String> getBookmarkedIds() => _ids;

  @override
  Future<void> toggleBookmark(String articleId) async {
    if (_ids.contains(articleId)) {
      _ids.remove(articleId);
    } else {
      _ids.add(articleId);
    }
  }

  @override
  bool isBookmarked(String articleId) => _ids.contains(articleId);

  @override
  ResultFuture<List<ArticlePreview>> getBookmarkedArticles() async =>
      const Right([]);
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
