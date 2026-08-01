import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timeago/timeago.dart' as timeago;

import '../../../core/design_system/design_system.dart';
import '../../../core/features/content/presentation/providers/content_providers.dart';
import '../../../shared/widgets/widgets.dart';

class CommentsPage extends ConsumerStatefulWidget {
  const CommentsPage({super.key, required this.articleId});

  final String articleId;

  @override
  ConsumerState<CommentsPage> createState() => _CommentsPageState();
}

class _CommentsPageState extends ConsumerState<CommentsPage> {
  final _composerFocusNode = FocusNode();

  @override
  void dispose() {
    _composerFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final articleId = widget.articleId;
    final state = ref.watch(commentsProvider(articleId));
    final notifier = ref.read(commentsProvider(articleId).notifier);

    // Top-level comments drive the count; replies are threaded inline.
    final topLevel = state.comments.where((c) => c.parentId == null).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          topLevel.isEmpty ? 'Comments' : '${topLevel.length} Comments',
        ),
      ),
      body: Column(
        children: [
          if (state.error != null && state.comments.isNotEmpty)
            AppErrorBanner(message: state.error!),
          Expanded(
            child: state.isLoading && state.comments.isEmpty
                ? const AppLoadingView()
                : state.error != null && state.comments.isEmpty
                    ? AppErrorView(
                        message: state.error!,
                        onRetry: notifier.load,
                      )
                    : topLevel.isEmpty
                        ? AppEmptyStates.comments(
                            onAdd: _composerFocusNode.requestFocus,
                          )
                        : _CommentsList(
                            state: state,
                            notifier: notifier,
                            topLevel: topLevel,
                          ),
          ),
        ],
      ),
      bottomNavigationBar: CommentInputBar(
        isSubmitting: state.isPosting,
        onSubmit: notifier.post,
        focusNode: _composerFocusNode,
      ),
    );
  }
}

class _CommentsList extends StatelessWidget {
  const _CommentsList({
    required this.state,
    required this.notifier,
    required this.topLevel,
  });

  final CommentsState state;
  final CommentsNotifier notifier;
  final List<CommentPreview> topLevel;

  @override
  Widget build(BuildContext context) {
    // Flatten top-level comments plus their expanded replies into a render list.
    final rows = <_Row>[];
    for (final comment in topLevel) {
      rows.add(_CommentRow(comment));
      if (state.expandedReplies.contains(comment.id)) {
        for (final reply
            in state.comments.where((c) => c.parentId == comment.id)) {
          rows.add(_ReplyRow(reply));
        }
      }
    }

    final itemCount = rows.length + (state.hasMore ? 1 : 0);

    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 80),
      itemCount: itemCount,
      itemBuilder: (context, index) {
        if (index >= rows.length) {
          return _LoadMoreButton(onPressed: notifier.loadMore);
        }
        final row = rows[index];
        return _CommentTile(
          comment: row.comment,
          isReply: row is _ReplyRow,
          isExpanded: state.expandedReplies.contains(row.comment.id),
          isLoadingReplies: state.replyLoading.contains(row.comment.id),
          onToggleReaction: () => notifier.toggleReaction(row.comment.id),
          onToggleReplies: () => notifier.loadReplies(row.comment.id),
          onEdit: () => _edit(context, row.comment),
          onDelete: () => _delete(context, row.comment),
          onReport: () => _report(context, row.comment),
        );
      },
    );
  }

  Future<void> _edit(BuildContext context, CommentPreview comment) async {
    final controller = TextEditingController(text: comment.body);
    final newBody = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit comment'),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLines: 5,
          minLines: 1,
          maxLength: 1000,
          decoration: const InputDecoration(hintText: 'Update your comment…'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final text = controller.text.trim();
              if (text.isNotEmpty) Navigator.of(ctx).pop(text);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (newBody == null || newBody == comment.body) return;
    final ok = await notifier.editComment(comment.id, newBody);
    if (context.mounted && ok) {
      AppSnackbar.success(context, 'Comment updated');
    }
  }

  Future<void> _delete(BuildContext context, CommentPreview comment) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete comment?'),
        content: const Text('This comment will be permanently removed.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    final ok = await notifier.deleteComment(comment.id);
    if (context.mounted && ok) {
      AppSnackbar.success(context, 'Comment deleted');
    }
  }

  Future<void> _report(BuildContext context, CommentPreview comment) async {
    const reasons = ['Spam', 'Misinformation', 'Offensive', 'Other'];
    final reason = await showDialog<String>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: const Text('Report comment'),
        children: [
          for (final r in reasons)
            SimpleDialogOption(
              onPressed: () => Navigator.of(ctx).pop(r),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                child: Text(r),
              ),
            ),
        ],
      ),
    );
    if (reason == null) return;
    final ok = await notifier.reportComment(comment.id, reason);
    if (context.mounted && ok) {
      AppSnackbar.success(context, 'Thanks — this comment was reported.');
    }
  }
}

sealed class _Row {
  const _Row(this.comment);
  final CommentPreview comment;
}

class _CommentRow extends _Row {
  const _CommentRow(super.comment);
}

class _ReplyRow extends _Row {
  const _ReplyRow(super.comment);
}

enum _CommentMenuAction { edit, delete, report }

class _CommentTile extends StatelessWidget {
  const _CommentTile({
    required this.comment,
    required this.isReply,
    required this.isExpanded,
    required this.isLoadingReplies,
    required this.onToggleReaction,
    required this.onToggleReplies,
    required this.onEdit,
    required this.onDelete,
    required this.onReport,
  });

  final CommentPreview comment;
  final bool isReply;
  final bool isExpanded;
  final bool isLoadingReplies;
  final VoidCallback onToggleReaction;
  final VoidCallback onToggleReplies;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onReport;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.semanticOf(context);
    return Padding(
      padding: EdgeInsets.only(
        left: isReply ? AppSpacing.xxl : AppSpacing.base,
        right: AppSpacing.base,
        top: AppSpacing.sm,
        bottom: AppSpacing.sm,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: isReply ? 14 : 18,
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
                    if (!comment.isDeleted)
                      _CommentMenu(
                        isOwn: comment.isOwn,
                        onEdit: onEdit,
                        onDelete: onDelete,
                        onReport: onReport,
                      ),
                  ],
                ),
                if (_showBadge(comment.moderationStatus)) ...[
                  const SizedBox(height: AppSpacing.xs),
                  _ModerationBadge(status: comment.moderationStatus!),
                ],
                const SizedBox(height: AppSpacing.xs),
                Text(
                  comment.isDeleted ? '[deleted]' : comment.body,
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: comment.isDeleted
                        ? colors.textMuted
                        : AppColors.onSurfaceOf(context),
                    fontStyle:
                        comment.isDeleted ? FontStyle.italic : FontStyle.normal,
                    height: 1.5,
                  ),
                ),
                if (comment.isEdited && !comment.isDeleted) ...[
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    'edited',
                    style: AppTextStyles.caption.copyWith(
                      color: colors.textMuted,
                    ),
                  ),
                ],
                if (!comment.isDeleted) ...[
                  const SizedBox(height: AppSpacing.sm),
                  _CommentActions(
                    comment: comment,
                    isReply: isReply,
                    isExpanded: isExpanded,
                    isLoadingReplies: isLoadingReplies,
                    onToggleReaction: onToggleReaction,
                    onToggleReplies: onToggleReplies,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  static bool _showBadge(CommentModerationStatus? status) =>
      status != null && status != CommentModerationStatus.approved;
}

class _CommentActions extends StatelessWidget {
  const _CommentActions({
    required this.comment,
    required this.isReply,
    required this.isExpanded,
    required this.isLoadingReplies,
    required this.onToggleReaction,
    required this.onToggleReplies,
  });

  final CommentPreview comment;
  final bool isReply;
  final bool isExpanded;
  final bool isLoadingReplies;
  final VoidCallback onToggleReaction;
  final VoidCallback onToggleReplies;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        LikeButton(
          isLiked: comment.isLiked,
          count: comment.likeCount,
          onToggle: (_) => onToggleReaction(),
          compact: true,
        ),
        if (!isReply) ...[
          const SizedBox(width: AppSpacing.md),
          TextButton.icon(
            onPressed: onToggleReplies,
            icon: isLoadingReplies
                ? const SizedBox.square(
                    dimension: 14,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Icon(
                    isExpanded
                        ? Icons.expand_less_rounded
                        : Icons.mode_comment_outlined,
                    size: 16,
                  ),
            label: Text(
              comment.replyCount > 0
                  ? '${comment.replyCount} '
                      '${comment.replyCount == 1 ? 'reply' : 'replies'}'
                  : 'Reply',
              style: AppTextStyles.caption.copyWith(
                color: AppColors.onSurfaceSecondaryOf(context),
              ),
            ),
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
              minimumSize: const Size(0, AppTouchTarget.min),
            ),
          ),
        ],
      ],
    );
  }
}

class _CommentMenu extends StatelessWidget {
  const _CommentMenu({
    required this.isOwn,
    required this.onEdit,
    required this.onDelete,
    required this.onReport,
  });

  final bool isOwn;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onReport;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<_CommentMenuAction>(
      tooltip: 'Comment actions',
      icon: Icon(
        Icons.more_horiz_rounded,
        size: 20,
        color: AppColors.onSurfaceMutedOf(context),
      ),
      padding: EdgeInsets.zero,
      onSelected: (action) {
        switch (action) {
          case _CommentMenuAction.edit:
            onEdit();
          case _CommentMenuAction.delete:
            onDelete();
          case _CommentMenuAction.report:
            onReport();
        }
      },
      itemBuilder: (context) => isOwn
          ? const [
              PopupMenuItem(
                value: _CommentMenuAction.edit,
                child: _MenuRow(icon: Icons.edit_outlined, label: 'Edit'),
              ),
              PopupMenuItem(
                value: _CommentMenuAction.delete,
                child: _MenuRow(
                    icon: Icons.delete_outline_rounded, label: 'Delete'),
              ),
            ]
          : const [
              PopupMenuItem(
                value: _CommentMenuAction.report,
                child: _MenuRow(icon: Icons.flag_outlined, label: 'Report'),
              ),
            ],
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20),
        const SizedBox(width: AppSpacing.md),
        Text(label),
      ],
    );
  }
}

class _ModerationBadge extends StatelessWidget {
  const _ModerationBadge({required this.status});

  final CommentModerationStatus status;

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (status) {
      CommentModerationStatus.pending => ('Pending review', AppColors.warning),
      CommentModerationStatus.flagged => ('Flagged', AppColors.error),
      CommentModerationStatus.hidden => ('Hidden', AppColors.error),
      CommentModerationStatus.approved => ('Approved', AppColors.brand),
    };
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xxs,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.xs),
        border: Border.all(color: color),
      ),
      child: Text(
        label,
        style: AppTextStyles.caption.copyWith(
          color: color,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _LoadMoreButton extends StatelessWidget {
  const _LoadMoreButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.base),
      child: Center(
        child: OutlinedButton(
          onPressed: onPressed,
          child: const Text('Load more comments'),
        ),
      ),
    );
  }
}
