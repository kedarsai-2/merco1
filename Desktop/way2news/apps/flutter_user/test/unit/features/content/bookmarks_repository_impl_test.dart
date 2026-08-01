import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:flutter_user/core/database/database_service.dart';
import 'package:flutter_user/core/error/failures.dart';
import 'package:flutter_user/core/features/content/data/bookmarks_repository_impl.dart';
import 'package:flutter_user/core/features/content/domain/entities/content_entities.dart';
import 'package:flutter_user/shared/models/article_preview.dart';

import '../../../helpers/fake_content_repository.dart';

ArticleDetail _detail(String id, {String title = 'Title', String? excerpt}) {
  return ArticleDetail(
    id: id,
    title: title,
    slug: id,
    excerpt: excerpt ?? 'Excerpt for $id',
    content: 'Full story body for $id',
    categoryId: 'districts',
    categoryName: 'Districts',
    categorySlug: 'districts',
    regionName: 'Guntur',
    imageUrl: 'https://img.example/$id.jpg',
    authorName: 'Local Desk',
    sourceName: 'NexVaani',
    sourceUrl: 'https://nexvaani.example/$id',
    publishedAt: DateTime(2026, 7, 27),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  late SharedPreferences prefs;
  late DatabaseService database;

  Future<BookmarksRepositoryImpl> makeRepository({
    FakeContentRepository? content,
  }) async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    database = DatabaseService(databasePath: inMemoryDatabasePath);
    return BookmarksRepositoryImpl(
      prefs,
      Dio(),
      content ?? FakeContentRepository(),
      database,
    );
  }

  group('save (toggleBookmark on) persists complete offline content', () {
    test('saving with a full ArticleDetail caches every required field',
        () async {
      final repo = await makeRepository();

      await repo.toggleBookmark('story-1', detail: _detail('story-1'));

      expect(repo.isBookmarked('story-1'), isTrue);
      final cached = await repo.getCachedArticle('story-1');
      expect(cached, isNotNull);
      expect(cached!.title, 'Title');
      expect(cached.content, 'Full story body for story-1');
      expect(cached.excerpt, 'Excerpt for story-1');
      expect(cached.regionName, 'Guntur');
      expect(cached.authorName, 'Local Desk');
      expect(cached.sourceName, 'NexVaani');
      expect(cached.categoryName, 'Districts');
      expect(cached.publishedAt, DateTime(2026, 7, 27));

      // The offline-cache row itself carries language and saved time —
      // read the underlying row directly to check those (ArticleDetail
      // doesn't model them).
      final row = await database.getArticle('story-1');
      expect(row!.language, isNotNull);
      expect(row.savedAt, isNotNull);
    });

    test('saving with only an ArticlePreview (has content) caches from it',
        () async {
      final repo = await makeRepository();
      const preview = ArticlePreview(
        id: 'story-2',
        title: 'Preview title',
        excerpt: 'Preview excerpt',
        content: 'Preview full body',
        categoryName: 'Sports',
        categorySlug: 'sports',
      );

      await repo.toggleBookmark('story-2', preview: preview);

      final cached = await repo.getCachedArticle('story-2');
      expect(cached!.title, 'Preview title');
      expect(cached.content, 'Preview full body');
    });

    test(
        'saving with neither preview nor detail falls back to a network hydration attempt',
        () async {
      final content = FakeContentRepository(
        articleDetails: {'story-3': _detail('story-3', title: 'Hydrated')},
      );
      final repo = await makeRepository(content: content);

      await repo.toggleBookmark('story-3');

      expect(content.getArticleByIdCalls, ['story-3']);
      final cached = await repo.getCachedArticle('story-3');
      expect(cached!.title, 'Hydrated');
    });

    test(
        'saving offline (no data, no network) still records the bookmark, ID-only, for later hydration',
        () async {
      final content = FakeContentRepository(
        articleError: const Failure.network(message: 'offline'),
      );
      final repo = await makeRepository(content: content);

      await repo.toggleBookmark('story-4');

      expect(repo.isBookmarked('story-4'), isTrue);
      expect(await repo.getCachedArticle('story-4'), isNull);
    });
  });

  group('duplicate saves', () {
    test('re-caching the same id via refreshCache never creates a second row',
        () async {
      final repo = await makeRepository();
      await repo.toggleBookmark('story-5', detail: _detail('story-5'));

      await repo.refreshCache(_detail('story-5', title: 'Updated once'));
      await repo.refreshCache(_detail('story-5', title: 'Updated twice'));

      final all = await database.getArticles(limit: 100);
      expect(all.where((a) => a.id == 'story-5'), hasLength(1));
      expect((await repo.getCachedArticle('story-5'))!.title, 'Updated twice');
    });
  });

  group('update synchronization (refreshCache)', () {
    test('refreshing content preserves the original savedAt timestamp',
        () async {
      final repo = await makeRepository();
      await repo.toggleBookmark('story-6', detail: _detail('story-6'));
      final originalSavedAt = (await database.getArticle('story-6'))!.savedAt;
      expect(originalSavedAt, isNotNull);

      await Future<void>.delayed(const Duration(milliseconds: 5));
      await repo.refreshCache(_detail('story-6', title: 'Fresh content'));

      final refreshed = await database.getArticle('story-6');
      expect(refreshed!.headline, 'Fresh content');
      expect(refreshed.savedAt, originalSavedAt);
    });

    test('refreshCache is a no-op for an id that was never bookmarked',
        () async {
      final repo = await makeRepository();

      await repo.refreshCache(_detail('never-saved'));

      expect(await repo.getCachedArticle('never-saved'), isNull);
    });
  });

  group('unsaving removes offline data', () {
    test('toggling off deletes both the id and the cached content', () async {
      final repo = await makeRepository();
      await repo.toggleBookmark('story-7', detail: _detail('story-7'));
      expect(await repo.getCachedArticle('story-7'), isNotNull);

      await repo.toggleBookmark('story-7');

      expect(repo.isBookmarked('story-7'), isFalse);
      expect(await repo.getCachedArticle('story-7'), isNull);
    });
  });

  group('missing / corrupt cached data', () {
    test('getCachedArticle returns null (not a throw) for an unreadable row',
        () async {
      final repo = await makeRepository();
      // Write a row whose publishedAt is not the integer epoch millis
      // Article.fromJson expects — simulates on-disk corruption or a
      // future incompatible write. SQLite's type affinity happily stores
      // it (declared INTEGER, but dynamically typed), so this fails only
      // when our own parser reads it back, which is exactly what we're
      // testing stays safe.
      final rawDb = await database.database;
      await rawDb.insert(
        'articles',
        {
          'id': 'corrupt-1',
          'headline': 'Corrupt row',
          'category': 'Districts',
          'location': 'Guntur',
          'publishedAt': 'not-a-timestamp',
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

      final cached = await repo.getCachedArticle('corrupt-1');

      expect(cached, isNull);
    });
  });

  group('failed hydration', () {
    test(
        'a legacy ID-only bookmark with no network available stays uncached, not fabricated',
        () async {
      SharedPreferences.setMockInitialValues({
        'bookmarked_article_ids': ['legacy-1'],
      });
      prefs = await SharedPreferences.getInstance();
      database = DatabaseService(databasePath: inMemoryDatabasePath);
      final content = FakeContentRepository(
        articleError: const Failure.network(message: 'offline'),
      );
      final repo = BookmarksRepositoryImpl(prefs, Dio(), content, database);

      expect(repo.isBookmarked('legacy-1'), isTrue);
      expect(await repo.getCachedArticle('legacy-1'), isNull);

      final result = await repo.getBookmarkedArticles();
      result.fold(
        (_) => fail('expected a (possibly empty) success list'),
        (articles) => expect(articles, isEmpty),
      );
    });
  });

  group(
      'getBookmarkedArticles — cache-first, hydrates legacy ids when possible',
      () {
    test('a cached id is returned without any network call', () async {
      final content = FakeContentRepository();
      final repo = await makeRepository(content: content);
      await repo.toggleBookmark('story-8', detail: _detail('story-8'));

      final result = await repo.getBookmarkedArticles();

      expect(content.getArticleByIdCalls, isEmpty);
      result.fold(
        (_) => fail('expected success'),
        (articles) => expect(articles.single.id, 'story-8'),
      );
    });

    test('an uncached (legacy) id is hydrated from the network and then cached',
        () async {
      SharedPreferences.setMockInitialValues({
        'bookmarked_article_ids': ['legacy-2'],
      });
      prefs = await SharedPreferences.getInstance();
      database = DatabaseService(databasePath: inMemoryDatabasePath);
      final content = FakeContentRepository(
        articleDetails: {'legacy-2': _detail('legacy-2', title: 'Hydrated!')},
      );
      final repo = BookmarksRepositoryImpl(prefs, Dio(), content, database);

      final result = await repo.getBookmarkedArticles();

      result.fold(
        (_) => fail('expected success'),
        (articles) => expect(articles.single.title, 'Hydrated!'),
      );
      expect(await repo.getCachedArticle('legacy-2'), isNotNull);
    });
  });
}
