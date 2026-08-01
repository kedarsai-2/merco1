import '../../../error/failures.dart';
import '../../../error/typedefs.dart';
import '../../../../shared/models/article_preview.dart';
import '../../../../shared/models/comment_preview.dart';
import '../domain/entities/content_entities.dart';
import '../domain/repositories/content_repository.dart';
import 'sample_content_catalog.dart';

class LocalContentRepository implements ContentRepository {
  @override
  ResultFuture<List<CategoryItem>> getCategories() async {
    return Right(SampleContentCatalog.categories);
  }

  @override
  ResultFuture<List<ArticlePreview>> getFeed({
    String? categorySlug,
    int limit = 20,
    String? cursor,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    var articles = SampleContentCatalog.allArticles;
    if (categorySlug != null && categorySlug != 'all') {
      articles = articles.where((a) => a.categorySlug == categorySlug).toList();
    }
    var offset = int.tryParse(cursor ?? '0');
    if (offset == null) {
      final cursorTime = DateTime.tryParse(cursor ?? '');
      offset = cursorTime == null
          ? 0
          : articles.indexWhere(
              (article) => article.publishedAt?.isBefore(cursorTime) ?? false,
            );
      if (offset < 0) offset = articles.length;
    }
    final previews = articles
        .skip(offset)
        .take(limit)
        .map(SampleContentCatalog.toPreview)
        .toList();
    return Right(previews);
  }

  @override
  ResultFuture<ArticleDetail> getArticleById(String id) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    final article = SampleContentCatalog.findById(id);
    if (article == null) {
      return const Left(Failure.notFound(message: 'Article not found'));
    }
    return Right(article);
  }

  @override
  ResultFuture<List<ArticlePreview>> searchArticles(String query) async {
    await Future<void>.delayed(const Duration(milliseconds: 350));
    final q = query.toLowerCase().trim();
    if (q.isEmpty) return const Right([]);
    final results = SampleContentCatalog.allArticles
        .where((a) =>
            a.title.toLowerCase().contains(q) ||
            (a.excerpt?.toLowerCase().contains(q) ?? false) ||
            a.categoryName.toLowerCase().contains(q))
        .map(SampleContentCatalog.toPreview)
        .toList();
    return Right(results);
  }

  @override
  ResultFuture<List<String>> getSearchSuggestions(String query) async {
    final q = query.toLowerCase().trim();
    if (q.length < 2) return const Right([]);
    final suggestions = SampleContentCatalog.allArticles
        .map((a) => a.title)
        .where((t) => t.toLowerCase().contains(q))
        .take(5)
        .toList();
    return Right(suggestions);
  }

  @override
  ResultFuture<List<CommentPreview>> getComments(String articleId) async {
    return Right(SampleContentCatalog.commentsFor(articleId));
  }

  @override
  ResultFuture<CommentPreview> postComment(
      String articleId, String body) async {
    final comment = CommentPreview(
      id: 'local-${DateTime.now().millisecondsSinceEpoch}',
      authorName: 'You',
      body: body,
      createdAt: DateTime.now(),
    );
    return Right(comment);
  }

  @override
  ResultFuture<List<NotificationItem>> getNotifications() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return Right(SampleContentCatalog.notifications);
  }

  @override
  ResultFuture<void> markNotificationRead(String id) async {
    return const Right(null);
  }

  @override
  Future<void> recordArticleRead(String articleId,
      {int readDurationSeconds = 0}) async {}

  @override
  String? getBreakingHeadline() {
    final breaking =
        SampleContentCatalog.allArticles.where((a) => a.isBreaking).toList();
    return breaking.isEmpty ? null : breaking.first.title;
  }
}
