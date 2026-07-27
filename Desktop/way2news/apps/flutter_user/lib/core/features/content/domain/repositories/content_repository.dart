import '../../../../error/typedefs.dart';
import '../entities/content_entities.dart';
import '../../../../../shared/models/article_preview.dart';
import '../../../../../shared/models/comment_preview.dart';

abstract interface class ContentRepository {
  ResultFuture<List<CategoryItem>> getCategories();

  ResultFuture<List<ArticlePreview>> getFeed({
    String? categorySlug,
    int limit = 20,
    String? cursor,
  });

  ResultFuture<ArticleDetail> getArticleById(String id);

  ResultFuture<List<ArticlePreview>> searchArticles(String query);

  ResultFuture<List<String>> getSearchSuggestions(String query);

  ResultFuture<List<CommentPreview>> getComments(String articleId);

  ResultFuture<CommentPreview> postComment(String articleId, String body);

  ResultFuture<List<NotificationItem>> getNotifications();

  ResultFuture<void> markNotificationRead(String id);

  /// Records that the current user opened [articleId] (best-effort).
  Future<void> recordArticleRead(String articleId,
      {int readDurationSeconds = 0});

  String? getBreakingHeadline();
}

abstract interface class BookmarksRepository {
  Set<String> getBookmarkedIds();
  Future<void> toggleBookmark(String articleId);
  bool isBookmarked(String articleId);
  ResultFuture<List<ArticlePreview>> getBookmarkedArticles();
}
