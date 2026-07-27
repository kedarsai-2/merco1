import 'package:flutter/material.dart';
import '../../../core/design_system/design_system.dart';

/// Empty state illustration for lists with no content.
class AppEmptyState extends StatelessWidget {
  const AppEmptyState({
    super.key,
    required this.title,
    this.message,
    this.icon = Icons.inbox_outlined,
    this.actionLabel,
    this.onAction,
    this.variant = AppFeedbackVariant.fullScreen,
  });

  final String title;
  final String? message;
  final IconData icon;
  final String? actionLabel;
  final VoidCallback? onAction;
  final AppFeedbackVariant variant;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.semanticOf(context);
    if (variant == AppFeedbackVariant.compact) {
      return Padding(
        padding: AppSpacing.cardPadding,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: colors.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 24, color: colors.primary),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: AppTextStyles.sectionHeadline.copyWith(
                      color: colors.textPrimary,
                    ),
                  ),
                  if (message != null) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      message!,
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                  if (actionLabel != null && onAction != null) ...[
                    const SizedBox(height: AppSpacing.sm),
                    AppButton.secondary(
                      label: actionLabel!,
                      onPressed: onAction,
                      expand: false,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight:
                  constraints.hasBoundedHeight ? constraints.maxHeight : 0,
            ),
            child: Center(
              child: Padding(
                padding: AppSpacing.pagePadding,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.xl),
                      decoration: BoxDecoration(
                        color: colors.primaryContainer,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(icon, size: 48, color: colors.primary),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    Text(
                      title,
                      style: AppTextStyles.sectionHeadline.copyWith(
                        color: colors.textPrimary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    if (message != null) ...[
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        message!,
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: colors.textSecondary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                    if (actionLabel != null && onAction != null) ...[
                      const SizedBox(height: AppSpacing.xl),
                      AppButton.primary(
                        label: actionLabel!,
                        onPressed: onAction,
                        expand: false,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Pre-built empty states for common screens.
abstract final class AppEmptyStates {
  AppEmptyStates._();

  static Widget bookmarks({VoidCallback? onExplore}) => AppEmptyState(
        title: 'No saved stories',
        message: 'Bookmark stories to find them here later.',
        icon: AppIcons.bookmarks,
        actionLabel: onExplore != null ? 'Explore news' : null,
        onAction: onExplore,
      );

  static Widget search({String? query}) => AppEmptyState(
        title: 'No results found',
        message: query != null
            ? 'Nothing matched "$query". Try different keywords.'
            : 'Try searching for topics, places, or reporters.',
        icon: AppIcons.search,
      );

  static Widget notifications() => const AppEmptyState(
        title: 'All caught up',
        message: 'You have no new notifications.',
        icon: AppIcons.notifications,
      );

  static Widget feed({VoidCallback? onRefresh}) => AppEmptyState(
        title: 'No stories yet',
        message: 'Pull down to refresh or check back soon.',
        icon: Icons.newspaper_outlined,
        actionLabel: onRefresh != null ? 'Refresh' : null,
        onAction: onRefresh,
      );

  static Widget comments({VoidCallback? onAdd}) => AppEmptyState(
        title: 'Start the conversation',
        message: 'Be the first to share your thoughts.',
        icon: AppIcons.comment,
        actionLabel: onAdd != null ? 'Add comment' : null,
        onAction: onAdd,
      );
}
