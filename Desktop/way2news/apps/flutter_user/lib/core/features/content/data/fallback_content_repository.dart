import 'dart:async';

import '../../../error/failures.dart';
import '../../../error/typedefs.dart';
import '../../../../shared/models/article_preview.dart';
import '../../../../shared/models/comment_preview.dart';
import '../domain/entities/content_entities.dart';
import '../domain/repositories/content_repository.dart';
import 'local_content_repository.dart';
import 'api_content_repository.dart';

/// Network-first wrapper. Local sample content can be enabled explicitly for
/// development and integration baselines, but production reads must not present
/// sample articles as live news.
///
/// UI screens consume this through `contentRepositoryProvider` so they get the
/// same surface and clear error states when the API is unreachable.
class FallbackContentRepository implements ContentRepository {
  FallbackContentRepository(
    this._api,
    this._local, {
    bool allowSampleFallback = false,
  }) : _allowSampleFallback = allowSampleFallback;

  final ApiContentRepository _api;
  final LocalContentRepository _local;
  final bool _allowSampleFallback;

  static const Duration _readFallbackTimeout = Duration(milliseconds: 1500);

  bool _shouldFallback(Failure f) =>
      f is NetworkFailure || f is ServerFailure || f is UnknownFailure;

  Future<FallbackRead<T>> _readWithFallbackStatus<T>(
    ResultFuture<T> apiRead,
    ResultFuture<T> Function() localRead,
  ) async {
    final result = await apiRead.timeout(
      _readFallbackTimeout,
      onTimeout: () => Left<Failure, T>(
        Failure.network(message: 'Network request timed out'),
      ),
    );
    return result.fold((f) async {
      if (!_allowSampleFallback || !_shouldFallback(f)) {
        return FallbackRead(Left<Failure, T>(f), fallbackCause: f);
      }
      final localResult = await localRead();
      return localResult.fold(
        (_) => FallbackRead(Left<Failure, T>(f), fallbackCause: f),
        (value) => FallbackRead(Right<Failure, T>(value), fallbackCause: f),
      );
    }, (value) async => FallbackRead(Right<Failure, T>(value)));
  }

  @override
  ResultFuture<List<CategoryItem>> getCategories() =>
      getCategoriesWithFallbackStatus().then((read) => read.result);

  Future<FallbackRead<List<CategoryItem>>> getCategoriesWithFallbackStatus() =>
      _readWithFallbackStatus(_api.getCategories(), _local.getCategories);

  @override
  ResultFuture<List<ArticlePreview>> getFeed({
    String? categorySlug,
    int limit = 20,
    String? cursor,
  }) =>
      getFeedWithFallbackStatus(
        categorySlug: categorySlug,
        limit: limit,
        cursor: cursor,
      ).then((read) => read.result);

  Future<FallbackRead<List<ArticlePreview>>> getFeedWithFallbackStatus({
    String? categorySlug,
    int limit = 20,
    String? cursor,
  }) =>
      _readWithFallbackStatus(
        _api.getFeed(
          categorySlug: categorySlug,
          limit: limit,
          cursor: cursor,
        ),
        () => _local.getFeed(
          categorySlug: categorySlug,
          limit: limit,
          cursor: cursor,
        ),
      );

  @override
  ResultFuture<ArticleDetail> getArticleById(String id) =>
      getArticleByIdWithFallbackStatus(id).then((read) => read.result);

  Future<FallbackRead<ArticleDetail>> getArticleByIdWithFallbackStatus(
    String id,
  ) =>
      _readWithFallbackStatus(
        _api.getArticleById(id),
        () => _local.getArticleById(id),
      );

  @override
  ResultFuture<List<ArticlePreview>> searchArticles(String query) =>
      _readWithFallbackStatus(
        _api.searchArticles(query),
        () => _local.searchArticles(query),
      ).then((read) => read.result);

  @override
  ResultFuture<List<String>> getSearchSuggestions(String query) =>
      _readWithFallbackStatus(
        _api.getSearchSuggestions(query),
        () => _local.getSearchSuggestions(query),
      ).then((read) => read.result);

  @override
  ResultFuture<List<CommentPreview>> getComments(String articleId) =>
      _readWithFallbackStatus(
        _api.getComments(articleId),
        () => _local.getComments(articleId),
      ).then((read) => read.result);

  @override
  ResultFuture<CommentPreview> postComment(
      String articleId, String body) async {
    // Writes must hit the network — never silently succeed offline.
    return _api.postComment(articleId, body);
  }

  @override
  ResultFuture<List<NotificationItem>> getNotifications() =>
      _readWithFallbackStatus(_api.getNotifications(), _local.getNotifications)
          .then((read) => read.result);

  @override
  ResultFuture<void> markNotificationRead(String id) =>
      _api.markNotificationRead(id);

  @override
  Future<void> recordArticleRead(String articleId,
          {int readDurationSeconds = 0}) =>
      _api.recordArticleRead(articleId,
          readDurationSeconds: readDurationSeconds);

  @override
  String? getBreakingHeadline() => _api.getBreakingHeadline();
}

class FallbackRead<T> {
  const FallbackRead(this.result, {this.fallbackCause});

  final Either<Failure, T> result;
  final Failure? fallbackCause;

  bool get usedFallback => fallbackCause != null && result.isRight;
}
