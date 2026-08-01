import '../../../../core/features/content/domain/entities/content_entities.dart';
import '../../../../shared/models/article_preview.dart';

/// Domain model for articles in the NexVaani application.
///
/// This is the persistence-shaped model behind `DatabaseService`'s `articles`
/// table — the offline cache backing bookmarks (see
/// `BookmarksRepositoryImpl`). [savedAt] is set once, the moment a story is
/// bookmarked, and is preserved by [copyWith] across later content refreshes
/// so re-syncing fresh content from the server never looks like "unsaving".
class Article {
  Article({
    required this.id,
    required this.headline,
    required this.excerpt,
    required this.content,
    required this.category,
    required this.location,
    required this.publishedAt,
    required this.author,
    this.imageUrl = '',
    this.sourceName,
    this.sourceUrl,
    this.language,
    this.isBookmarked = false,
    this.isRead = false,
    DateTime? createdAt,
    this.lastAccessed = 0,
    this.savedAt,
    this.syncStatus = 'synced',
  }) : createdAt = createdAt ?? DateTime.now();

  final String id;
  final String headline;
  final String excerpt;
  final String content;
  final String category;
  final String location;
  final DateTime publishedAt;
  final String author;
  final String imageUrl;
  final String? sourceName;
  final String? sourceUrl;
  final String? language;
  final bool isBookmarked;
  final bool isRead;
  final DateTime createdAt;
  final int lastAccessed;

  /// When the user bookmarked this story — `null` for rows that only exist
  /// as general cache (not the case for anything BookmarksRepositoryImpl
  /// writes today, but kept nullable for forward compatibility).
  final DateTime? savedAt;
  final String syncStatus;

  /// Builds the offline-cache row for a story being bookmarked right now,
  /// from the richest data available (`ArticleDetail`).
  factory Article.fromArticleDetail(
    ArticleDetail detail, {
    required String language,
    DateTime? savedAt,
  }) {
    final now = DateTime.now();
    return Article(
      id: detail.id,
      headline: detail.title,
      excerpt: detail.excerpt ?? '',
      content: detail.content,
      category: detail.categoryName,
      location: detail.regionName ?? '',
      publishedAt: detail.publishedAt ?? now,
      author: detail.authorName ?? '',
      imageUrl: detail.imageUrl ?? '',
      sourceName: detail.sourceName,
      sourceUrl: detail.sourceUrl,
      language: language,
      isBookmarked: true,
      createdAt: now,
      savedAt: savedAt ?? now,
    );
  }

  /// Builds the offline-cache row from an `ArticlePreview` — used when only
  /// a feed-card preview (not the full detail) is available at save time.
  /// `content` may be empty if the preview itself never carried a body.
  factory Article.fromArticlePreview(
    ArticlePreview preview, {
    required String language,
    DateTime? savedAt,
  }) {
    final now = DateTime.now();
    return Article(
      id: preview.id,
      headline: preview.title,
      excerpt: preview.excerpt ?? '',
      content: preview.content ?? '',
      category: preview.categoryName,
      location: preview.locationName ?? '',
      publishedAt: preview.publishedAt ?? now,
      author: preview.authorName ?? '',
      imageUrl: preview.imageUrl ?? '',
      language: language,
      isBookmarked: true,
      createdAt: now,
      savedAt: savedAt ?? now,
    );
  }

  /// Maps this cached row back to the domain `ArticleDetail` shape used by
  /// the article-reader screen, so a saved story reads identically whether
  /// its content came from the network or the offline cache.
  ArticleDetail toArticleDetail() {
    return ArticleDetail(
      id: id,
      title: headline,
      slug: id,
      excerpt: excerpt.isEmpty ? null : excerpt,
      content: content,
      categoryId: category,
      categoryName: category,
      categorySlug: category.toLowerCase(),
      regionName: location.isEmpty ? null : location,
      imageUrl: imageUrl.isEmpty ? null : imageUrl,
      authorName: author.isEmpty ? null : author,
      sourceName: sourceName,
      sourceUrl: sourceUrl,
      publishedAt: publishedAt,
    );
  }

  Article copyWith({
    String? id,
    String? headline,
    String? excerpt,
    String? content,
    String? category,
    String? location,
    DateTime? publishedAt,
    String? author,
    String? imageUrl,
    String? sourceName,
    String? sourceUrl,
    String? language,
    bool? isBookmarked,
    bool? isRead,
    DateTime? createdAt,
    int? lastAccessed,
    DateTime? savedAt,
    String? syncStatus,
  }) {
    return Article(
      id: id ?? this.id,
      headline: headline ?? this.headline,
      excerpt: excerpt ?? this.excerpt,
      content: content ?? this.content,
      category: category ?? this.category,
      location: location ?? this.location,
      publishedAt: publishedAt ?? this.publishedAt,
      author: author ?? this.author,
      imageUrl: imageUrl ?? this.imageUrl,
      sourceName: sourceName ?? this.sourceName,
      sourceUrl: sourceUrl ?? this.sourceUrl,
      language: language ?? this.language,
      isBookmarked: isBookmarked ?? this.isBookmarked,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt ?? this.createdAt,
      lastAccessed: lastAccessed ?? this.lastAccessed,
      savedAt: savedAt ?? this.savedAt,
      syncStatus: syncStatus ?? this.syncStatus,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'headline': headline,
      'excerpt': excerpt,
      'content': content,
      'category': category,
      'location': location,
      'publishedAt': publishedAt.millisecondsSinceEpoch,
      'author': author,
      'imageUrl': imageUrl,
      'sourceName': sourceName,
      'sourceUrl': sourceUrl,
      'language': language,
      'isBookmarked': isBookmarked ? 1 : 0,
      'isRead': isRead ? 1 : 0,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'lastAccessed': lastAccessed,
      'savedAt': savedAt?.millisecondsSinceEpoch,
      'syncStatus': syncStatus,
    };
  }

  /// Throws if `json` is missing a required field or has the wrong shape —
  /// callers reading from sqflite should treat that as "no usable cached
  /// copy" (see `BookmarksRepositoryImpl.getCachedArticle`), not crash.
  static Article fromJson(Map<String, dynamic> json) {
    return Article(
      id: json['id'] as String,
      headline: json['headline'] as String,
      excerpt: (json['excerpt'] as String?) ?? '',
      content: (json['content'] as String?) ?? '',
      category: json['category'] as String,
      location: (json['location'] as String?) ?? '',
      publishedAt: DateTime.fromMillisecondsSinceEpoch(
        json['publishedAt'] as int,
      ),
      author: (json['author'] as String?) ?? '',
      imageUrl: (json['imageUrl'] as String?) ?? '',
      sourceName: json['sourceName'] as String?,
      sourceUrl: json['sourceUrl'] as String?,
      language: json['language'] as String?,
      isBookmarked: json['isBookmarked'] == 1,
      isRead: json['isRead'] == 1,
      createdAt: json['createdAt'] == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(json['createdAt'] as int),
      lastAccessed: (json['lastAccessed'] as int?) ?? 0,
      savedAt: json['savedAt'] == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(json['savedAt'] as int),
      syncStatus: (json['syncStatus'] as String?) ?? 'synced',
    );
  }
}
