import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/content/domain/models/article_model.dart';

class DatabaseService {
  /// [databasePath] overrides where the database file lives — tests pass
  /// `inMemoryDatabasePath` (or a unique temp file) for isolation; production
  /// always uses the default (null), which resolves via `getDatabasesPath()`.
  DatabaseService({String? databasePath})
      : _databasePathOverride = databasePath;

  final String? _databasePathOverride;

  static const String _databaseName = 'way2news.db';
  // v2 adds sourceName/sourceUrl/language/savedAt to `articles` so a bookmark
  // can carry the complete offline-reading snapshot (see
  // BookmarksRepositoryImpl) instead of just an id. `savedAt` is distinct
  // from `createdAt`/`lastAccessed` — it is set once, when the user bookmarks
  // the story, and preserved across later content refreshes.
  static const int _databaseVersion = 2;

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final path =
        _databasePathOverride ?? join(await getDatabasesPath(), _databaseName);
    return await openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // Create articles table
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
        sourceName TEXT,
        sourceUrl TEXT,
        language TEXT,
        isBookmarked INTEGER DEFAULT 0,
        isRead INTEGER DEFAULT 0,
        createdAt INTEGER DEFAULT (strftime('%%s', 'now')),
        lastAccessed INTEGER DEFAULT 0,
        savedAt INTEGER,
        syncStatus TEXT DEFAULT 'synced'
      )
    ''');

    // Create bookmarks table
    await db.execute('''
      CREATE TABLE bookmarks(
        id TEXT PRIMARY KEY,
        articleId TEXT NOT NULL,
        createdAt INTEGER NOT NULL,
        FOREIGN KEY (articleId) REFERENCES articles(id) ON DELETE CASCADE
      )
    ''');

    // Create search history table
    await db.execute('''
      CREATE TABLE search_history(
        id TEXT PRIMARY KEY,
        query TEXT NOT NULL,
        timestamp INTEGER NOT NULL,
        resultsCount INTEGER DEFAULT 0
      )
    ''');

    // Create reading history table
    await db.execute('''
      CREATE TABLE reading_history(
        id TEXT PRIMARY KEY,
        articleId TEXT NOT NULL,
        readAt INTEGER NOT NULL,
        timeSpent INTEGER DEFAULT 0,
        FOREIGN KEY (articleId) REFERENCES articles(id) ON DELETE CASCADE
      )
    ''');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      // Idempotent-by-construction: onUpgrade only runs for dbs that existed
      // at a lower version, so these columns are never already present.
      await db.execute('ALTER TABLE articles ADD COLUMN sourceName TEXT');
      await db.execute('ALTER TABLE articles ADD COLUMN sourceUrl TEXT');
      await db.execute('ALTER TABLE articles ADD COLUMN language TEXT');
      await db.execute('ALTER TABLE articles ADD COLUMN savedAt INTEGER');
    }
  }

  // Article operations
  Future<int> insertArticle(Article article) async {
    final db = await database;
    return await db.insert(
      'articles',
      article.toJson(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Article>> getArticles({
    int limit = 20,
    int offset = 0,
    String? category,
    String? location,
    bool unreadOnly = false,
  }) async {
    final db = await database;

    String whereClause = '';
    List<String> whereArgs = [];

    if (category != null) {
      whereClause += 'category = ?';
      whereArgs.add(category);
    }

    if (location != null) {
      if (whereClause.isNotEmpty) whereClause += ' AND ';
      whereClause += 'location = ?';
      whereArgs.add(location);
    }

    if (unreadOnly) {
      if (whereClause.isNotEmpty) whereClause += ' AND ';
      whereClause += 'isRead = 0';
    }

    String orderBy = 'publishedAt DESC';
    if (unreadOnly) {
      orderBy = 'lastAccessed DESC';
    }

    final maps = await db.query(
      'articles',
      where: whereClause.isNotEmpty ? whereClause : null,
      whereArgs: whereArgs.isNotEmpty ? whereArgs : null,
      orderBy: orderBy,
      limit: limit,
      offset: offset,
    );

    return maps.map((map) => Article.fromJson(map)).toList();
  }

  Future<Article?> getArticle(String id) async {
    final db = await database;
    final maps = await db.query(
      'articles',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return Article.fromJson(maps.first);
    }
    return null;
  }

  Future<int> updateArticle(Article article) async {
    final db = await database;
    return await db.update(
      'articles',
      article.toJson(),
      where: 'id = ?',
      whereArgs: [article.id],
    );
  }

  Future<int> deleteArticle(String id) async {
    final db = await database;
    return await db.delete(
      'articles',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Bookmark operations
  Future<int> addBookmark(String articleId) async {
    final db = await database;
    return await db.insert(
      'bookmarks',
      {
        'id': 'bookmark-${DateTime.now().millisecondsSinceEpoch}',
        'articleId': articleId,
        'createdAt': DateTime.now().millisecondsSinceEpoch,
      },
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  Future<int> removeBookmark(String articleId) async {
    final db = await database;
    return await db.delete(
      'bookmarks',
      where: 'articleId = ?',
      whereArgs: [articleId],
    );
  }

  Future<List<Article>> getBookmarks() async {
    final db = await database;
    final maps = await db.rawQuery('''
      SELECT a.* FROM articles a
      INNER JOIN bookmarks b ON a.id = b.articleId
      ORDER BY b.createdAt DESC
    ''');
    return maps.map((map) => Article.fromJson(map)).toList();
  }

  Future<bool> isBookmarked(String articleId) async {
    final db = await database;
    final maps = await db.query(
      'bookmarks',
      where: 'articleId = ?',
      whereArgs: [articleId],
    );
    return maps.isNotEmpty;
  }

  // Search history operations
  Future<int> addSearchHistory(String query, int resultsCount) async {
    final db = await database;
    return await db.insert(
      'search_history',
      {
        'id': 'search-${DateTime.now().millisecondsSinceEpoch}',
        'query': query.toLowerCase(),
        'timestamp': DateTime.now().millisecondsSinceEpoch,
        'resultsCount': resultsCount,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<String>> getSearchHistory({int limit = 5}) async {
    final db = await database;
    final maps = await db.query(
      'search_history',
      orderBy: 'timestamp DESC',
      limit: limit,
    );
    return maps.map((map) => map['query'] as String).toList();
  }

  Future<void> removeSearchHistory(String query) async {
    final db = await database;
    await db.delete(
      'search_history',
      where: 'query = ?',
      whereArgs: [query.toLowerCase().trim()],
    );
  }

  // Reading history operations
  Future<int> addToReadingHistory(String articleId, int timeSpent) async {
    final db = await database;
    return await db.insert(
      'reading_history',
      {
        'id': 'history-${DateTime.now().millisecondsSinceEpoch}',
        'articleId': articleId,
        'readAt': DateTime.now().millisecondsSinceEpoch,
        'timeSpent': timeSpent,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Article>> getReadingHistory({int limit = 10}) async {
    final db = await database;
    final maps = await db.rawQuery('''
      SELECT a.* FROM articles a
      INNER JOIN reading_history b ON a.id = b.articleId
      ORDER BY b.readAt DESC
      LIMIT ?
    ''', [limit]);
    return maps.map((map) => Article.fromJson(map)).toList();
  }

  // Utility methods
  Future<void> markArticleAsRead(String articleId) async {
    final db = await database;
    await db.update(
      'articles',
      {
        'isRead': 1,
        'lastAccessed': DateTime.now().millisecondsSinceEpoch,
      },
      where: 'id = ?',
      whereArgs: [articleId],
    );
  }

  Future<void> clearSearchHistory() async {
    final db = await database;
    await db.delete('search_history');
  }

  Future<void> clearDatabase() async {
    final db = await database;
    await db.delete('articles');
    await db.delete('bookmarks');
    await db.delete('search_history');
    await db.delete('reading_history');
  }

  Future<int> getOfflineCount() async {
    final db = await database;
    final count = await db.rawQuery('SELECT COUNT(*) FROM articles');
    return Sqflite.firstIntValue(count) ?? 0;
  }
}

final databaseServiceProvider = Provider<DatabaseService>((ref) {
  return DatabaseService();
});
