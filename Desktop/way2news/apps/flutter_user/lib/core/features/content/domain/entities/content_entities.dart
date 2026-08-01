/// Full article entity for detail views — maps to content-service ArticleRecord.
class ArticleDetail {
  const ArticleDetail({
    required this.id,
    required this.title,
    required this.slug,
    this.excerpt,
    required this.content,
    required this.categoryId,
    required this.categoryName,
    required this.categorySlug,
    this.regionName,
    this.imageUrl,
    this.videoUrl,
    this.authorName,
    this.authorId,
    this.sourceName,
    this.sourceUrl,
    this.imageCaption,
    this.imageAltText,
    this.isBreaking = false,
    this.isFeatured = false,
    this.publishedAt,
    this.updatedAt,
    this.aiSummary,
    this.likeCount = 0,
    this.commentCount = 0,
    this.isLiked = false,
    this.audioUrl,
    this.corrections,
    this.isDeleted = false,
    this.isUnpublished = false,
  });

  final String id;
  final String title;
  final String slug;
  final String? excerpt;
  final String content;
  final String categoryId;
  final String categoryName;
  final String categorySlug;
  final String? regionName;
  final String? imageUrl;
  final String? videoUrl;
  final String? authorName;
  final String? authorId;
  final String? sourceName;
  final String? sourceUrl;
  final String? imageCaption;
  final String? imageAltText;
  final bool isBreaking;
  final bool isFeatured;
  final DateTime? publishedAt;
  final DateTime? updatedAt;
  final String? aiSummary;
  final int likeCount;
  final int commentCount;
  final bool isLiked;
  final String? audioUrl;
  final List<ArticleCorrection>? corrections;
  final bool isDeleted;
  final bool isUnpublished;
}

/// A published correction/retraction appended to an article after release.
class ArticleCorrection {
  const ArticleCorrection({
    required this.correctionText,
    required this.correctedAt,
  });

  final String correctionText;
  final DateTime correctedAt;
}

class CategoryItem {
  const CategoryItem({
    required this.id,
    required this.name,
    required this.slug,
  });

  final String id;
  final String name;
  final String slug;
}

class NotificationItem {
  const NotificationItem({
    required this.id,
    required this.title,
    required this.body,
    required this.createdAt,
    this.articleId,
    this.pollId,
    this.categoryId,
    this.isRead = false,
    this.type = NotificationType.general,
  });

  final String id;
  final String title;
  final String body;
  final DateTime createdAt;
  final String? articleId;
  final String? pollId;
  final String? categoryId;
  final bool isRead;
  final NotificationType type;

  NotificationItem copyWith({bool? isRead}) {
    return NotificationItem(
      id: id,
      title: title,
      body: body,
      createdAt: createdAt,
      articleId: articleId,
      pollId: pollId,
      categoryId: categoryId,
      isRead: isRead ?? this.isRead,
      type: type,
    );
  }
}

enum NotificationType { breaking, article, general }
