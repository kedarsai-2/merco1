import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/design_system/design_system.dart';
import '../../../l10n/app_localizations.dart';

class CommentCard extends StatelessWidget {
  final String id;
  final String authorName;
  final String content;
  final DateTime timestamp;
  final int likes;
  final bool isLiked;
  final bool isAuthor;
  final bool isModerated;
  final VoidCallback? onLike;
  final VoidCallback? onReply;
  final VoidCallback? onReport;

  const CommentCard({
    super.key,
    required this.id,
    required this.authorName,
    required this.content,
    required this.timestamp,
    this.likes = 0,
    this.isLiked = false,
    this.isAuthor = false,
    this.isModerated = false,
    this.onLike,
    this.onReply,
    this.onReport,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      child: Padding(
        padding: AppSpacing.pagePadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with author and timestamp
            Row(
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 16,
                      backgroundColor: AppColors.brand.withValues(alpha: 0.1),
                      child: Text(
                        authorName.isNotEmpty
                            ? authorName[0].toUpperCase()
                            : 'U',
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.brand,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                authorName.isNotEmpty
                                    ? authorName
                                    : 'Anonymous',
                                style: AppTextStyles.bodySmall.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              if (isAuthor) ...[
                                const SizedBox(width: AppSpacing.xs),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.xs,
                                    vertical: AppSpacing.xxs,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.success
                                        .withValues(alpha: 0.1),
                                    borderRadius:
                                        BorderRadius.circular(AppRadius.full),
                                  ),
                                  child: Text(
                                    'Author',
                                    style: AppTextStyles.bodyXSmall.copyWith(
                                      color: AppColors.success,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                              if (isModerated) ...[
                                const SizedBox(width: AppSpacing.xs),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.xs,
                                    vertical: AppSpacing.xxs,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.warning
                                        .withValues(alpha: 0.1),
                                    borderRadius:
                                        BorderRadius.circular(AppRadius.full),
                                  ),
                                  child: Text(
                                    'Moderated',
                                    style: AppTextStyles.bodyXSmall.copyWith(
                                      color: AppColors.warning,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: AppSpacing.xxs),
                          Text(
                            DateFormat('MMM d, yyyy • HH:mm').format(timestamp),
                            style: AppTextStyles.bodyXSmall.copyWith(
                              color: AppColors.onSurfaceMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                PopupMenuButton<String>(
                  onSelected: (value) {
                    switch (value) {
                      case 'reply':
                        onReply?.call();
                        break;
                      case 'report':
                        onReport?.call();
                        break;
                    }
                  },
                  itemBuilder: (context) {
                    final l10n = AppLocalizations.of(context)!;
                    return [
                      PopupMenuItem(
                        value: 'reply',
                        child: Row(
                          children: [
                            const Icon(Icons.reply_outlined, size: 16),
                            const SizedBox(width: 8),
                            Text(l10n.commentsReply),
                          ],
                        ),
                      ),
                      PopupMenuItem(
                        value: 'report',
                        child: Row(
                          children: [
                            const Icon(Icons.report_outlined, size: 16),
                            const SizedBox(width: 8),
                            Text(l10n.commentsReport),
                          ],
                        ),
                      ),
                    ];
                  },
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),

            // Comment content
            if (isModerated)
              Container(
                padding: EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.warning.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'This comment is under review',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.warning,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      content,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.onSurfaceMuted,
                      ),
                    ),
                  ],
                ),
              )
            else
              Text(
                content,
                style: AppTextStyles.bodySmall,
              ),

            // Actions
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                if (!isModerated)
                  InkWell(
                    onTap: onLike,
                    borderRadius: BorderRadius.circular(AppRadius.full),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: AppSpacing.xs,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: isLiked
                              ? AppColors.brand
                              : AppColors.outlineOf(context),
                        ),
                        borderRadius: BorderRadius.circular(AppRadius.full),
                        color: isLiked
                            ? AppColors.brand.withValues(alpha: 0.1)
                            : null,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isLiked
                                ? Icons.favorite_outlined
                                : Icons.favorite_border_outlined,
                            size: 16,
                            color: isLiked ? AppColors.brand : null,
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Text(
                            '${likes > 0 ? likes : ''}',
                            style: AppTextStyles.bodySmall.copyWith(
                              color: isLiked ? AppColors.brand : null,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                if (!isModerated) const SizedBox(width: AppSpacing.md),
                InkWell(
                  onTap: onReply,
                  borderRadius: BorderRadius.circular(AppRadius.full),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: AppSpacing.xs,
                    ),
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.outlineOf(context)),
                      borderRadius: BorderRadius.circular(AppRadius.full),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Icon(
                          Icons.reply_outlined,
                          size: 16,
                        ),
                        SizedBox(width: AppSpacing.xs),
                        Text(
                          'Reply',
                          style: AppTextStyles.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
