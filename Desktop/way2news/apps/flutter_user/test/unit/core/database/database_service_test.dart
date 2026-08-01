import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:flutter_user/core/database/database_service.dart';
import 'package:flutter_user/features/content/domain/models/article_model.dart';

Article _article(String id, {DateTime? savedAt}) {
  return Article(
    id: id,
    headline: 'Headline $id',
    excerpt: 'Excerpt $id',
    content: 'Full body for $id',
    category: 'Districts',
    location: 'Guntur',
    publishedAt: DateTime(2026, 7, 27),
    author: 'Local Desk',
    sourceName: 'NexVaani',
    sourceUrl: 'https://nexvaani.example/$id',
    language: 'te',
    savedAt: savedAt,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  group('DatabaseService — CRUD and duplicate prevention', () {
    late DatabaseService db;

    setUp(() {
      db = DatabaseService(databasePath: inMemoryDatabasePath);
    });

    test('insertArticle then getArticle round-trips every new field', () async {
      final savedAt = DateTime(2026, 7, 28, 9);
      await db.insertArticle(_article('a1', savedAt: savedAt));

      final result = await db.getArticle('a1');

      expect(result, isNotNull);
      expect(result!.headline, 'Headline a1');
      expect(result.content, 'Full body for a1');
      expect(result.sourceName, 'NexVaani');
      expect(result.sourceUrl, 'https://nexvaani.example/a1');
      expect(result.language, 'te');
      expect(result.savedAt, savedAt);
    });

    test('getArticle returns null for an id that was never inserted', () async {
      expect(await db.getArticle('missing'), isNull);
    });

    test(
        'inserting the same id twice replaces rather than duplicating (ConflictAlgorithm.replace)',
        () async {
      await db.insertArticle(_article('dup'));
      await db.insertArticle(
        _article('dup').copyWith(headline: 'Updated headline'),
      );

      final all = await db.getArticles(limit: 100);
      final matches = all.where((a) => a.id == 'dup').toList();

      expect(matches, hasLength(1));
      expect(matches.single.headline, 'Updated headline');
    });

    test('deleteArticle removes the row', () async {
      await db.insertArticle(_article('to-delete'));
      expect(await db.getArticle('to-delete'), isNotNull);

      await db.deleteArticle('to-delete');

      expect(await db.getArticle('to-delete'), isNull);
    });
  });

  group('DatabaseService — schema upgrade (v1 → v2)', () {
    late String path;

    setUp(() {
      path = p.join(
        Directory.systemTemp.path,
        'nexvaani_upgrade_test_${DateTime.now().microsecondsSinceEpoch}.db',
      );
    });

    tearDown(() async {
      final file = File(path);
      if (file.existsSync()) file.deleteSync();
    });

    test(
        'a pre-existing v1 database gains the new columns without losing existing rows',
        () async {
      // Simulate an installed app's existing v1 database (the exact shape
      // DatabaseService._onCreate produced before this change).
      final v1 = await databaseFactory.openDatabase(
        path,
        options: OpenDatabaseOptions(
          version: 1,
          onCreate: (db, version) async {
            await db.execute('''
              CREATE TABLE articles(
                id TEXT PRIMARY KEY,
                headline TEXT NOT NULL,
                excerpt TEXT,
                content TEXT,
                imageUrl TEXT,
                category TEXT NOT NULL,
                location TEXT NOT NULL,
                publishedAt INTEGER NOT NULL,
                author TEXT,
                authorAvatarUrl TEXT,
                isBookmarked INTEGER DEFAULT 0,
                isRead INTEGER DEFAULT 0,
                createdAt INTEGER DEFAULT (strftime('%%s', 'now')),
                lastAccessed INTEGER DEFAULT 0,
                syncStatus TEXT DEFAULT 'synced'
              )
            ''');
          },
        ),
      );
      await v1.insert('articles', {
        'id': 'legacy-1',
        'headline': 'Legacy headline',
        'excerpt': 'Legacy excerpt',
        'content': 'Legacy content',
        'imageUrl': null,
        'category': 'Districts',
        'location': 'Guntur',
        'publishedAt': DateTime(2026, 1, 1).millisecondsSinceEpoch,
        'author': 'Old Author',
        'isBookmarked': 1,
        'isRead': 0,
        // The pre-fix Article.toJson() always supplied this explicitly
        // (DateTime.now().millisecondsSinceEpoch) — every real legacy row
        // has it. The column's own SQL DEFAULT is a separate, unrelated
        // quirk (strftime yields TEXT, not INTEGER) that the app never
        // actually relies on, since it always writes this column itself.
        'createdAt': DateTime(2025, 12, 1).millisecondsSinceEpoch,
        'lastAccessed': 0,
        'syncStatus': 'synced',
      });
      await v1.close();

      // Now open the SAME file through the real DatabaseService (v2) —
      // this is exactly what happens on an app upgrade.
      final upgraded = DatabaseService(databasePath: path);
      final row = await upgraded.getArticle('legacy-1');

      expect(row, isNotNull);
      expect(row!.headline, 'Legacy headline');
      expect(row.content, 'Legacy content');
      // New columns are present and safely null for a pre-existing row.
      expect(row.sourceName, isNull);
      expect(row.sourceUrl, isNull);
      expect(row.language, isNull);
      expect(row.savedAt, isNull);

      // The upgraded database is fully writable with the new columns.
      await upgraded.insertArticle(_article('post-upgrade'));
      expect(await upgraded.getArticle('post-upgrade'), isNotNull);
    });
  });
}
