import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../error/typedefs.dart';
import '../../../../shared/models/article_preview.dart';
import '../domain/repositories/content_repository.dart';
import 'sample_content_catalog.dart';

class BookmarksRepositoryImpl implements BookmarksRepository {
  BookmarksRepositoryImpl(this._prefs, this._dio, [this._content]);

  final SharedPreferences _prefs;
  final Dio _dio;
  final ContentRepository? _content;
  static const _key = 'bookmarked_article_ids';

  @override
  Set<String> getBookmarkedIds() {
    return _prefs.getStringList(_key)?.toSet() ?? {};
  }

  @override
  Future<void> toggleBookmark(String articleId) async {
    final ids = getBookmarkedIds().toList();
    final wasBookmarked = ids.contains(articleId);

    if (wasBookmarked) {
      ids.remove(articleId);
    } else {
      ids.add(articleId);
    }
    await _prefs.setStringList(_key, ids);
    if (wasBookmarked) {
      await _syncRemoveBookmark(articleId);
    } else {
      await _syncAddBookmark(articleId);
    }
  }

  Future<void> _syncAddBookmark(String articleId) async {
    try {
      await _dio.post('/users/me/bookmarks', data: {'articleId': articleId});
    } catch (_) {
      // Best-effort sync — local state already updated
    }
  }

  Future<void> _syncRemoveBookmark(String articleId) async {
    try {
      await _dio.delete('/users/me/bookmarks/$articleId');
    } catch (_) {
      // Best-effort sync — local state already updated
    }
  }

  @override
  bool isBookmarked(String articleId) => getBookmarkedIds().contains(articleId);

  @override
  ResultFuture<List<ArticlePreview>> getBookmarkedArticles() async {
    final ids = getBookmarkedIds();
    if (ids.isEmpty) return const Right([]);

    final content = _content;
    if (content == null) {
      final articles = SampleContentCatalog.allArticles
          .where((a) => ids.contains(a.id))
          .map((a) => SampleContentCatalog.toPreview(a, isBookmarked: true))
          .toList();
      return Right(articles);
    }

    final out = <ArticlePreview>[];
    for (final id in ids) {
      final result = await content.getArticleById(id);
      result.fold((_) {}, (detail) {
        out.add(SampleContentCatalog.toPreview(detail, isBookmarked: true));
      });
    }
    return Right(out);
  }

  /// Syncs server bookmarks to local on login.
  Future<void> syncServerBookmarks() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/users/me/bookmarks',
        queryParameters: {'limit': '500'},
      );
      final Map? raw = response.data;
      if (raw == null) return;
      final rawBookmarks = raw['bookmarks'];
      if (rawBookmarks is! List) return;
      final bookmarksList = rawBookmarks;

      final bookmarks = <String>{};
      for (final b in bookmarksList) {
        if (b is Map) {
          final id = b['articleId']?.toString();
          if (id != null) bookmarks.add(id);
        }
      }

      final localIds = getBookmarkedIds();
      final merged = {...localIds, ...bookmarks};
      await _prefs.setStringList(_key, merged.toList());
    } catch (_) {
      // Best-effort — local bookmarks remain available
    }
  }
}
