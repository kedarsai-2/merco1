import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../constants/app_constants.dart';
import '../../../database/database_service.dart';
import '../../../error/typedefs.dart';
import '../../../../features/content/domain/models/article_model.dart';
import '../../../../shared/models/article_preview.dart';
import '../domain/entities/content_entities.dart';
import '../domain/repositories/content_repository.dart';

/// Bookmarks are two things kept in sync: the set of saved article ids
/// (SharedPreferences, unchanged from before — this keeps "is X saved"
/// backward compatible with any pre-existing installs) and a full-content
/// offline cache per id (sqflite, via [DatabaseService]) so a saved story is
/// actually readable without a network connection, not just remembered by
/// id. See docs/audit/PHASE7_ALERTS_SAVED_STORIES_CONTRACT_GAPS.md for the
/// gap this closes.
class BookmarksRepositoryImpl implements BookmarksRepository {
  BookmarksRepositoryImpl(
    this._prefs,
    this._dio,
    this._content,
    this._database,
  );

  final SharedPreferences _prefs;
  final Dio _dio;
  final ContentRepository _content;
  final DatabaseService _database;
  static const _key = 'bookmarked_article_ids';

  @override
  Set<String> getBookmarkedIds() {
    return _prefs.getStringList(_key)?.toSet() ?? {};
  }

  @override
  Future<void> toggleBookmark(
    String articleId, {
    ArticlePreview? preview,
    ArticleDetail? detail,
  }) async {
    final ids = getBookmarkedIds().toList();
    final wasBookmarked = ids.contains(articleId);

    if (wasBookmarked) {
      ids.remove(articleId);
    } else {
      ids.add(articleId);
    }
    await _prefs.setStringList(_key, ids);

    if (wasBookmarked) {
      await _deleteCached(articleId);
      await _syncRemoveBookmark(articleId);
    } else {
      await _persistFullContent(articleId, preview: preview, detail: detail);
      await _syncAddBookmark(articleId);
    }
  }

  /// Caches the fullest content available so the save is immediately usable
  /// offline. Never throws — a cache-write failure must not undo the
  /// bookmark itself (the id is already saved above).
  Future<void> _persistFullContent(
    String articleId, {
    ArticlePreview? preview,
    ArticleDetail? detail,
  }) async {
    final language = _currentLanguage();
    try {
      if (detail != null) {
        await _database.insertArticle(
          Article.fromArticleDetail(detail, language: language),
        );
        return;
      }
      if (preview != null && (preview.content ?? '').isNotEmpty) {
        await _database.insertArticle(
          Article.fromArticlePreview(preview, language: language),
        );
        return;
      }
      // Nothing usable in memory — try once to hydrate over the network so
      // even a bare "save" tap from a partial preview ends up fully cached.
      final result = await _content.getArticleById(articleId);
      await result.fold(
        (_) async {
          // Leaves this bookmark ID-only for now; getCachedArticle will
          // return null and the UI shows a clear "needs connection" state
          // rather than fabricating content. A later successful load
          // hydrates it (see getBookmarkedArticles / ArticleDetailNotifier).
        },
        (fetched) => _database.insertArticle(
          Article.fromArticleDetail(fetched, language: language),
        ),
      );
    } catch (_) {
      // Best-effort — the bookmark id itself is already saved above.
    }
  }

  Future<void> _deleteCached(String articleId) async {
    try {
      await _database.deleteArticle(articleId);
    } catch (_) {
      // Best-effort — the id is already removed from the bookmark set above.
    }
  }

  String _currentLanguage() =>
      _prefs.getString(AppConstants.languageKey) ?? 'en';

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

    final out = <ArticlePreview>[];
    for (final id in ids) {
      final cached = await getCachedArticle(id);
      if (cached != null) {
        out.add(_previewOf(cached));
        continue;
      }
      // Not cached yet (legacy ID-only bookmark, or hydration never
      // succeeded) — try to hydrate now; silently skip if that also fails,
      // matching this list's existing "best-effort preview" contract.
      final result = await _content.getArticleById(id);
      await result.fold((_) async {}, (detail) async {
        try {
          await _database.insertArticle(
            Article.fromArticleDetail(detail, language: _currentLanguage()),
          );
        } catch (_) {
          // Preview can still be shown even if caching failed.
        }
        out.add(_previewOf(detail));
      });
    }
    return Right(out);
  }

  @override
  Future<ArticleDetail?> getCachedArticle(String id) async {
    try {
      final article = await _database.getArticle(id);
      return article?.toArticleDetail();
    } catch (_) {
      // Corrupt/unreadable row, or the database itself is unavailable —
      // treat identically to "not cached" rather than crashing the caller.
      return null;
    }
  }

  @override
  Future<void> refreshCache(ArticleDetail detail) async {
    if (!isBookmarked(detail.id)) return;
    try {
      final existing = await _database.getArticle(detail.id);
      await _database.insertArticle(
        Article.fromArticleDetail(
          detail,
          language: existing?.language ?? _currentLanguage(),
          // Preserve the original save time — a refresh is a content
          // update, not a re-save.
          savedAt: existing?.savedAt,
        ),
      );
    } catch (_) {
      // Best-effort — the existing cached copy (if any) remains as-is.
    }
  }

  ArticlePreview _previewOf(ArticleDetail detail) {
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
      isBreaking: detail.isBreaking,
      isFeatured: detail.isFeatured,
      isBookmarked: true,
      aiSummary: detail.aiSummary,
    );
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
