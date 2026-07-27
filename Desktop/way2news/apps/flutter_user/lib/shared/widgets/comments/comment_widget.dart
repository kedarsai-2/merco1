import 'package:flutter/material.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../../core/design_system/design_system.dart';
import '../../../l10n/app_localizations.dart';
import '../../models/comment_preview.dart';
import '../actions/like_button.dart';

/// Single comment tile with author, body, like, and reply actions.
class CommentTile extends StatelessWidget {
  const CommentTile({
    super.key,
    required this.comment,
    this.onLikeToggle,
    this.onReplyTap,
  });

  final CommentPreview comment;
  final ValueChanged<bool>? onLikeToggle;
  final VoidCallback? onReplyTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.base,
        vertical: AppSpacing.sm,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: AppColors.brandBlueLight,
            backgroundImage: comment.authorAvatarUrl != null
                ? NetworkImage(comment.authorAvatarUrl!)
                : null,
            child: comment.authorAvatarUrl == null
                ? Text(
                    comment.authorName.isNotEmpty
                        ? comment.authorName[0].toUpperCase()
                        : '?',
                    style: AppTextStyles.label.copyWith(color: AppColors.brand),
                  )
                : null,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        comment.authorName,
                        style: AppTextStyles.labelLarge.copyWith(
                          color: AppColors.onSurfaceOf(context),
                        ),
                      ),
                    ),
                    Text(
                      timeago.format(comment.createdAt),
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.onSurfaceMuted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  comment.body,
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.onSurfaceOf(context),
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    if (onLikeToggle != null)
                      LikeButton(
                        isLiked: comment.isLiked,
                        count: comment.likeCount,
                        onToggle: onLikeToggle!,
                        compact: true,
                      ),
                    if (onReplyTap != null) ...[
                      const SizedBox(width: AppSpacing.md),
                      TextButton(
                        onPressed: onReplyTap,
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm,
                          ),
                          minimumSize: const Size(0, AppTouchTarget.min),
                        ),
                        child: Text(
                          comment.replyCount > 0
                              ? '${comment.replyCount} replies'
                              : 'Reply',
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.onSurfaceSecondaryOf(context),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Comment input field pinned at the bottom of the comments screen.
class CommentInputBar extends StatefulWidget {
  const CommentInputBar({
    super.key,
    required this.onSubmit,
    this.hint = 'Add a comment…',
    this.isSubmitting = false,
    this.focusNode,
  });

  final Future<bool> Function(String) onSubmit;
  final String hint;
  final bool isSubmitting;
  final FocusNode? focusNode;

  @override
  State<CommentInputBar> createState() => _CommentInputBarState();
}

class _CommentInputBarState extends State<CommentInputBar> {
  final _controller = TextEditingController();
  bool _canSubmit = false;
  late final FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _focusNode = widget.focusNode ?? FocusNode();
    _controller.addListener(() {
      final can = _controller.text.trim().isNotEmpty;
      if (can != _canSubmit) setState(() => _canSubmit = can);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    if (widget.focusNode == null) _focusNode.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final text = _controller.text.trim();
    if (text.isEmpty || widget.isSubmitting) return;
    final posted = await widget.onSubmit(text);
    if (mounted && posted) _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: EdgeInsets.only(
        left: AppSpacing.base,
        right: AppSpacing.base,
        top: AppSpacing.sm,
        bottom: MediaQuery.paddingOf(context).bottom + AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDarkRaised : AppColors.surfaceRaised,
        border: Border(
          top: BorderSide(
            color: isDark ? AppColors.dividerDark : AppColors.divider,
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _controller,
              focusNode: _focusNode,
              maxLines: 4,
              minLines: 1,
              maxLength: 1000,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) {
                _submit();
              },
              decoration: InputDecoration(
                hintText: widget.hint,
                filled: true,
                fillColor: isDark
                    ? AppColors.surfaceDarkHighest
                    : AppColors.surfacePressed,
                border: OutlineInputBorder(
                  borderRadius: AppRadius.input,
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.base,
                  vertical: AppSpacing.md,
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          IconButton.filled(
            onPressed: _canSubmit && !widget.isSubmitting ? _submit : null,
            tooltip: AppLocalizations.of(context)?.commentsPostComment ??
                'Post comment',
            icon: widget.isSubmitting
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.send_rounded, size: 20),
            style: IconButton.styleFrom(
              backgroundColor: AppColors.brand,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

/// Comment section header with count.
class CommentSectionHeader extends StatelessWidget {
  const CommentSectionHeader({super.key, required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.base,
        AppSpacing.xl,
        AppSpacing.base,
        AppSpacing.sm,
      ),
      child: Text(
        count == 0 ? 'Comments' : '$count Comments',
        style: AppTextStyles.sectionHeadline.copyWith(
          color: AppColors.onSurfaceOf(context),
        ),
      ),
    );
  }
}
