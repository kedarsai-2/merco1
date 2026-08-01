/// Presentation model for comment list items.
class CommentPreview {
  const CommentPreview({
    required this.id,
    required this.authorName,
    required this.body,
    required this.createdAt,
    this.authorAvatarUrl,
    this.likeCount = 0,
    this.isLiked = false,
    this.replyCount = 0,
  });

  final String id;
  final String authorName;
  final String body;
  final DateTime createdAt;
  final String? authorAvatarUrl;
  final int likeCount;
  final bool isLiked;
  final int replyCount;

  CommentPreview copyWith({bool? isLiked, int? likeCount}) {
    return CommentPreview(
      id: id,
      authorName: authorName,
      body: body,
      createdAt: createdAt,
      authorAvatarUrl: authorAvatarUrl,
      likeCount: likeCount ?? this.likeCount,
      isLiked: isLiked ?? this.isLiked,
      replyCount: replyCount,
    );
  }
}
