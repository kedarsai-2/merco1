import 'dart:async';

import '../../../constants/api_constants.dart';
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
    Duration? readTimeout,
  })  : _allowSampleFallback = allowSampleFallback,
        _readTimeout = readTimeout ??
            (allowSampleFallback ? sampleSwapTimeout : liveReadTimeout);

  final ApiContentRepository _api;
  final LocalContentRepository _local;
  final bool _allowSampleFallback;
  final Duration _readTimeout;

  /// How long to wait before *swapping in sample content*. Deliberately
  /// short: when sample fallback is enabled (integration/demo builds) the
  /// point is to stop staring at a spinner and show the local catalog fast.
  static const Duration sampleSwapTimeout = Duration(milliseconds: 1500);

  /// How long a real read may take before it is reported as a timeout.
  ///
  /// Must track the transport-level budget (`ApiConstants.receiveTimeout`)
  /// rather than [sampleSwapTimeout]: with sample fallback disabled — i.e.
  /// every production build — a shorter ceiling here does not degrade to
  /// cached content, it hard-fails the read. Capping production reads at
  /// 1.5s turned every request slower than that (routine on mobile data and
  /// on the first TLS handshake after a cold start) into a user-visible
  /// "API timeout" even though the response was on its way.
  static const Duration liveReadTimeout = ApiConstants.receiveTimeout;

  bool _shouldFallback(Failure f) =>
      f is NetworkFailure || f is ServerFailure || f is UnknownFailure;

  Future<FallbackRead<T>> _readWithFallbackStatus<T>(
    ResultFuture<T> apiRead,
    ResultFuture<T> Function() localRead,
  ) async {
    final result = await apiRead.timeout(
      _readTimeout,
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
    List<String>? languages,
    List<String>? interests,
    String? district,
    String? mandalId,
    String? localityId,
    String? mandalName,
    String? localityName,
    List<String>? suppressedInterests,
  }) =>
      getFeedWithFallbackStatus(
        categorySlug: categorySlug,
        limit: limit,
        cursor: cursor,
        languages: languages,
        interests: interests,
        district: district,
        mandalId: mandalId,
        localityId: localityId,
        mandalName: mandalName,
        localityName: localityName,
        suppressedInterests: suppressedInterests,
      ).then((read) => read.result);

  Future<FallbackRead<List<ArticlePreview>>> getFeedWithFallbackStatus({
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
  }) =>
      _readWithFallbackStatus(
        _api.getFeed(
          categorySlug: categorySlug,
          limit: limit,
          cursor: cursor,
          languages: languages,
          interests: interests,
          district: district,
          mandalId: mandalId,
          localityId: localityId,
          mandalName: mandalName,
          localityName: localityName,
          suppressedInterests: suppressedInterests,
        ),
        () => _local.getFeed(
          categorySlug: categorySlug,
          limit: limit,
          cursor: cursor,
          languages: languages,
          interests: interests,
          district: district,
          mandalId: mandalId,
          localityId: localityId,
          mandalName: mandalName,
          localityName: localityName,
          suppressedInterests: suppressedInterests,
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
  ResultFuture<List<CommentPreview>> getReplies(
          String articleId, String commentId) =>
      _readWithFallbackStatus(
        _api.getReplies(articleId, commentId),
        () => _local.getReplies(articleId, commentId),
      ).then((read) => read.result);

  @override
  ResultFuture<CommentPreview> postReply(
          String articleId, String parentCommentId, String body) =>
      _api.postReply(articleId, parentCommentId, body);

  @override
  ResultFuture<CommentPreview> editComment(
          String articleId, String commentId, String newBody) =>
      _api.editComment(articleId, commentId, newBody);

  @override
  ResultFuture<void> deleteComment(String articleId, String commentId) =>
      _api.deleteComment(articleId, commentId);

  @override
  ResultFuture<CommentPreview> toggleCommentReaction(
          String articleId, String commentId) =>
      _api.toggleCommentReaction(articleId, commentId);

  @override
  ResultFuture<void> likeArticle(String articleId) =>
      _api.likeArticle(articleId);

  @override
  ResultFuture<void> unlikeArticle(String articleId) =>
      _api.unlikeArticle(articleId);

  @override
  ResultFuture<void> hideArticle(String articleId) =>
      _api.hideArticle(articleId);

  @override
  ResultFuture<void> unhideArticle(String articleId) =>
      _api.unhideArticle(articleId);

  @override
  ResultFuture<void> reportComment(
          String articleId, String commentId, String reason) =>
      _api.reportComment(articleId, commentId, reason);

  @override
  ResultFuture<void> reportArticle(String articleId, String reason) =>
      _api.reportArticle(articleId, reason);

  @override
  ResultFuture<List<ArticlePreview>> getRelatedArticles(String articleId) =>
      _readWithFallbackStatus(
        _api.getRelatedArticles(articleId),
        () => _local.getRelatedArticles(articleId),
      ).then((read) => read.result);

  @override
  ResultFuture<List<String>> getMutedSources() => _readWithFallbackStatus(
        _api.getMutedSources(),
        _local.getMutedSources,
      ).then((read) => read.result);

  @override
  ResultFuture<void> muteSource(String sourceId) => _api.muteSource(sourceId);

  @override
  ResultFuture<void> unmuteSource(String sourceId) =>
      _api.unmuteSource(sourceId);

  @override
  ResultFuture<List<NotificationItem>> getNotifications() =>
      _readWithFallbackStatus(_api.getNotifications(), _local.getNotifications)
          .then((read) => read.result);

  @override
  ResultFuture<void> markNotificationRead(String id) =>
      _api.markNotificationRead(id);

  @override
  ResultFuture<int> markAllNotificationsRead() =>
      _api.markAllNotificationsRead();

  @override
  ResultFuture<int> getUnreadNotificationsCount() => _readWithFallbackStatus(
        _api.getUnreadNotificationsCount(),
        _local.getUnreadNotificationsCount,
      ).then((read) => read.result);

  @override
  Future<void> recordArticleRead(String articleId,
          {int readDurationSeconds = 0}) =>
      _api.recordArticleRead(articleId,
          readDurationSeconds: readDurationSeconds);

  @override
  Future<void> recordArticleShare(String articleId) =>
      _api.recordArticleShare(articleId);

  @override
  String? getBreakingHeadline() => _api.getBreakingHeadline();
}

class FallbackRead<T> {
  const FallbackRead(this.result, {this.fallbackCause});

  final Either<Failure, T> result;
  final Failure? fallbackCause;

  bool get usedFallback => fallbackCause != null && result.isRight;
}
