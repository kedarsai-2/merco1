import '../../../error/failures.dart';
import '../../../error/typedefs.dart';
import '../../../../shared/models/article_preview.dart';
import '../../../../shared/models/comment_preview.dart';
import '../domain/entities/content_entities.dart';
import '../domain/repositories/content_repository.dart';
import 'local_content_repository.dart';
import 'api_content_repository.dart';

/// Production wrapper: tries the network-backed repository first, falls back
/// to the local sample catalog on any [Failure] (offline, 5xx, timeout, etc.).
///
/// UI screens consume this through `contentRepositoryProvider` so they get the
/// same surface — but reads gracefully degrade when the API is unreachable.
class FallbackContentRepository implements ContentRepository {
  FallbackContentRepository(this._api, this._local);

  final ApiContentRepository _api;
  final LocalContentRepository _local;

  static const Set<Type> _networkFailureTypes = {
    NetworkFailure,
    ServerFailure,
    UnknownFailure,
  };

  bool _shouldFallback(Failure f) =>
      _networkFailureTypes.contains(f.runtimeType);

  @override
  ResultFuture<List<CategoryItem>> getCategories() async {
    final result = await _api.getCategories();
    return result.fold((f) async {
      if (!_shouldFallback(f)) return Left(f);
      return _local.getCategories();
    }, (list) async => Right(list));
  }

  @override
  ResultFuture<List<ArticlePreview>> getFeed({
    String? categorySlug,
    int limit = 20,
    String? cursor,
  }) async {
    final result = await _api.getFeed(
      categorySlug: categorySlug,
      limit: limit,
      cursor: cursor,
    );
    return result.fold((f) async {
      if (!_shouldFallback(f)) return Left(f);
      return _local.getFeed(
        categorySlug: categorySlug,
        limit: limit,
        cursor: cursor,
      );
    }, (list) async => Right(list));
  }

  @override
  ResultFuture<ArticleDetail> getArticleById(String id) async {
    final result = await _api.getArticleById(id);
    return result.fold((f) async {
      if (!_shouldFallback(f)) return Left(f);
      return _local.getArticleById(id);
    }, (detail) async => Right(detail));
  }

  @override
  ResultFuture<List<ArticlePreview>> searchArticles(String query) async {
    final result = await _api.searchArticles(query);
    return result.fold((f) async {
      if (!_shouldFallback(f)) return Left(f);
      return _local.searchArticles(query);
    }, (list) async => Right(list));
  }

  @override
  ResultFuture<List<String>> getSearchSuggestions(String query) async {
    final result = await _api.getSearchSuggestions(query);
    return result.fold((f) async {
      if (!_shouldFallback(f)) return Left(f);
      return _local.getSearchSuggestions(query);
    }, (list) async => Right(list));
  }

  @override
  ResultFuture<List<CommentPreview>> getComments(String articleId) async {
    final result = await _api.getComments(articleId);
    return result.fold((f) async {
      if (!_shouldFallback(f)) return Left(f);
      return _local.getComments(articleId);
    }, (list) async => Right(list));
  }

  @override
  ResultFuture<CommentPreview> postComment(
      String articleId, String body) async {
    // Writes must hit the network — never silently succeed offline.
    return _api.postComment(articleId, body);
  }

  @override
  ResultFuture<List<NotificationItem>> getNotifications() async {
    final result = await _api.getNotifications();
    return result.fold((f) async {
      if (!_shouldFallback(f)) return Left(f);
      return _local.getNotifications();
    }, (list) async => Right(list));
  }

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
