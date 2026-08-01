/// Moderation state of a comment as reported by the backend.
enum CommentModerationStatus { approved, pending, flagged, hidden }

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
    this.parentId,
    this.authorId,
    this.isOwn = false,
    this.isEdited = false,
    this.isDeleted = false,
    this.moderationStatus,
  });

  final String id;
  final String authorName;
  final String body;
  final DateTime createdAt;
  final String? authorAvatarUrl;
  final int likeCount;
  final bool isLiked;
  final int replyCount;
  final String? parentId;
  final String? authorId;
  final bool isOwn;
  final bool isEdited;
  final bool isDeleted;
  final CommentModerationStatus? moderationStatus;

  CommentPreview copyWith({
    String? body,
    int? likeCount,
    bool? isLiked,
    int? replyCount,
    bool? isEdited,
    bool? isDeleted,
    CommentModerationStatus? moderationStatus,
  }) {
    return CommentPreview(
      id: id,
      authorName: authorName,
      body: body ?? this.body,
      createdAt: createdAt,
      authorAvatarUrl: authorAvatarUrl,
      likeCount: likeCount ?? this.likeCount,
      isLiked: isLiked ?? this.isLiked,
      replyCount: replyCount ?? this.replyCount,
      parentId: parentId,
      authorId: authorId,
      isOwn: isOwn,
      isEdited: isEdited ?? this.isEdited,
      isDeleted: isDeleted ?? this.isDeleted,
      moderationStatus: moderationStatus ?? this.moderationStatus,
    );
  }
}
