import '../../core/features/content/domain/entities/content_entities.dart';
import 'feed_reason.dart';

export 'feed_reason.dart';

/// Lightweight presentation model for feed cards and list items.
class ArticlePreview {
  const ArticlePreview({
    required this.id,
    required this.title,
    this.excerpt,
    this.content,
    this.imageUrl,
    required this.categoryName,
    required this.categorySlug,
    this.locationName,
    this.publishedAt,
    this.authorName,
    this.authorAvatarUrl,
    this.isBreaking = false,
    this.isFeatured = false,
    this.isBookmarked = false,
    this.likeCount = 0,
    this.commentCount = 0,
    this.isLiked = false,
    this.aiSummary,
    this.verificationState = VerificationState.unverified,
    this.feedReason = FeedReason.general,
  });

  final String id;
  final String title;
  final String? excerpt;
  final String? content;
  final String? imageUrl;
  final String categoryName;
  final String categorySlug;
  final String? locationName;
  final DateTime? publishedAt;
  final String? authorName;
  final String? authorAvatarUrl;
  final bool isBreaking;
  final bool isFeatured;
  final bool isBookmarked;
  final int likeCount;
  final int commentCount;
  final bool isLiked;
  final String? aiSummary;

  /// Calm, non-blocking trust indicator shown on the card. Defaults to
  /// unverified when the feed payload does not carry it.
  final VerificationState verificationState;

  /// Why this article surfaced — always present (worst case general feed).
  final FeedReason feedReason;

  ArticlePreview copyWith({
    bool? isBookmarked,
    bool? isLiked,
    int? likeCount,
    int? commentCount,
    String? aiSummary,
    String? authorAvatarUrl,
    VerificationState? verificationState,
    FeedReason? feedReason,
  }) {
    return ArticlePreview(
      id: id,
      title: title,
      excerpt: excerpt,
      content: content,
      imageUrl: imageUrl,
      categoryName: categoryName,
      categorySlug: categorySlug,
      locationName: locationName,
      publishedAt: publishedAt,
      authorName: authorName,
      authorAvatarUrl: authorAvatarUrl ?? this.authorAvatarUrl,
      isBreaking: isBreaking,
      isFeatured: isFeatured,
      isBookmarked: isBookmarked ?? this.isBookmarked,
      likeCount: likeCount ?? this.likeCount,
      commentCount: commentCount ?? this.commentCount,
      isLiked: isLiked ?? this.isLiked,
      aiSummary: aiSummary ?? this.aiSummary,
      verificationState: verificationState ?? this.verificationState,
      feedReason: feedReason ?? this.feedReason,
    );
  }
}
