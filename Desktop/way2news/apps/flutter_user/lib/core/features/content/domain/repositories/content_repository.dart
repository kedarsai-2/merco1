import '../../../../error/typedefs.dart';
import '../entities/content_entities.dart';
import '../../../../../shared/models/article_preview.dart';
import '../../../../../shared/models/comment_preview.dart';

abstract interface class ContentRepository {
  ResultFuture<List<CategoryItem>> getCategories();

  /// [languages], [interests], [district], hyperlocal ids, and
  /// [suppressedInterests] carry the caller's saved personalization (see
  /// `PersonalizationSyncService` / `PreferencesStorage`) through to the
  /// backend feed filters. All are optional — omitting them returns the
  /// unfiltered feed. [suppressedInterests] powers "Show fewer like this".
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
  });

  ResultFuture<ArticleDetail> getArticleById(String id);

  ResultFuture<List<ArticlePreview>> searchArticles(String query);

  ResultFuture<List<String>> getSearchSuggestions(String query);

  ResultFuture<List<CommentPreview>> getComments(String articleId);

  ResultFuture<CommentPreview> postComment(String articleId, String body);

  ResultFuture<List<CommentPreview>> getReplies(
      String articleId, String commentId);

  ResultFuture<CommentPreview> postReply(
      String articleId, String parentCommentId, String body);

  ResultFuture<CommentPreview> editComment(
      String articleId, String commentId, String newBody);

  ResultFuture<void> deleteComment(String articleId, String commentId);

  ResultFuture<CommentPreview> toggleCommentReaction(
      String articleId, String commentId);

  /// Persists a like on [articleId] to the backend
  /// (`POST /articles/:id/reactions`). Idempotent server-side. A write —
  /// it surfaces its failure so the UI can roll back an optimistic like.
  ResultFuture<void> likeArticle(String articleId);

  /// Removes the current user's like on [articleId]
  /// (`DELETE /articles/:id/reactions`). Idempotent server-side.
  ResultFuture<void> unlikeArticle(String articleId);

  /// Hides [articleId] from all feeds for the current user
  /// (`POST /users/me/hidden-articles/:id`). Idempotent server-side.
  ResultFuture<void> hideArticle(String articleId);

  /// Undoes a previous hide of [articleId]
  /// (`DELETE /users/me/hidden-articles/:id`). Idempotent server-side.
  ResultFuture<void> unhideArticle(String articleId);

  ResultFuture<void> reportComment(
      String articleId, String commentId, String reason);

  ResultFuture<void> reportArticle(String articleId, String reason);

  ResultFuture<List<ArticlePreview>> getRelatedArticles(String articleId);

  ResultFuture<List<String>> getMutedSources();

  ResultFuture<void> muteSource(String sourceId);

  ResultFuture<void> unmuteSource(String sourceId);

  ResultFuture<List<NotificationItem>> getNotifications();

  ResultFuture<void> markNotificationRead(String id);

  /// Marks every currently-unread notification as read. Returns the number
  /// of notifications updated.
  ResultFuture<int> markAllNotificationsRead();

  /// The authoritative unread count from the backend — not derived from
  /// whatever page of notifications happens to be loaded locally.
  ResultFuture<int> getUnreadNotificationsCount();

  /// Records that the current user opened [articleId] (best-effort).
  Future<void> recordArticleRead(String articleId,
      {int readDurationSeconds = 0});

  /// Records that the current user shared [articleId] (best-effort) —
  /// mirrors [recordArticleRead]; never blocks or surfaces errors to the
  /// share sheet.
  Future<void> recordArticleShare(String articleId);

  String? getBreakingHeadline();
}

abstract interface class BookmarksRepository {
  Set<String> getBookmarkedIds();

  /// Toggles the bookmark for [articleId]. When saving (not removing),
  /// pass whichever full content is already in memory — [detail] (from the
  /// article-detail screen) is preferred over [preview] (from a feed card) —
  /// so the complete story is cached for offline reading immediately,
  /// without waiting on a network round trip. If neither is supplied, a
  /// best-effort network fetch is attempted before falling back to an
  /// ID-only save that can be hydrated later (see [getCachedArticle]).
  Future<void> toggleBookmark(
    String articleId, {
    ArticlePreview? preview,
    ArticleDetail? detail,
  });

  bool isBookmarked(String articleId);
  ResultFuture<List<ArticlePreview>> getBookmarkedArticles();

  /// Full cached content for a saved article, read entirely from local
  /// storage — this never makes a network request. Returns `null` when
  /// nothing usable is cached (a legacy ID-only bookmark, a hydration that
  /// hasn't happened yet, or a corrupt/unreadable row).
  Future<ArticleDetail?> getCachedArticle(String id);

  /// Updates the cached content for an already-saved article (e.g. after a
  /// fresh network fetch) without resetting when it was originally saved.
  /// A no-op if [detail] isn't currently bookmarked.
  Future<void> refreshCache(ArticleDetail detail);
}
