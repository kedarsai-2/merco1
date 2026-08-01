import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/features/content/domain/entities/content_entities.dart';
import '../../../core/features/content/presentation/providers/content_providers.dart';
import '../../../shared/widgets/widgets.dart';

class StoryDetailPage extends ConsumerWidget {
  const StoryDetailPage({super.key, required this.articleId});

  final String articleId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(articleDetailProvider(articleId));
    final notifier = ref.read(articleDetailProvider(articleId).notifier);

    if (state.isLoading) {
      return const Scaffold(
        body: AppLoadingView(showSkeleton: true),
      );
    }

    if (state.error != null || state.article == null) {
      return Scaffold(
        backgroundColor: AppColors.surfaceOf(context),
        appBar: AppBar(
          backgroundColor: AppColors.surfaceOf(context),
          foregroundColor: AppColors.onSurfaceOf(context),
        ),
        body: AppErrorView(
          message: state.error ?? 'Story not found',
          onRetry: notifier.load,
        ),
      );
    }

    final article = state.article!;
    final preview = ArticlePreview(
      id: article.id,
      title: article.title,
      excerpt: article.excerpt,
      imageUrl: article.imageUrl,
      categoryName: article.categoryName,
      categorySlug: article.categorySlug,
      locationName: article.regionName,
      publishedAt: article.publishedAt,
      authorName: article.authorName,
      isBreaking: article.isBreaking,
      isFeatured: article.isFeatured,
      isBookmarked: notifier.isBookmarked,
      isLiked: state.isLiked,
      likeCount: article.likeCount,
      commentCount: article.commentCount,
      aiSummary: article.aiSummary,
    );

    return Scaffold(
      backgroundColor: AppColors.surfaceOf(context),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            backgroundColor: AppColors.surfaceOf(context),
            foregroundColor: AppColors.onSurfaceOf(context),
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            scrolledUnderElevation: 1,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_rounded),
              onPressed: () => context.pop(),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.share_outlined),
                tooltip: 'Share',
                onPressed: () => _shareArticle(context, article),
              ),
            ],
          ),
          SliverToBoxAdapter(
            child: StoryHeader(article: preview, body: article.content),
          ),
          // AI Summary
          if (article.aiSummary != null && article.aiSummary!.isNotEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: AppSpacing.base),
                child: AiSummaryCard(summary: article.aiSummary!),
              ),
            ),
          // Video
          if (article.videoUrl != null)
            SliverToBoxAdapter(
              child: Padding(
                padding: AppSpacing.pagePadding,
                child: AppVideoPlayer(videoUrl: article.videoUrl!),
              ),
            ),
          // Comments header
          SliverToBoxAdapter(
            child: CommentSectionHeader(count: article.commentCount),
          ),
          // Empty comments
          if (article.commentCount == 0)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: AppEmptyStates.comments(
                  onAdd: () => context.push('/comments/$articleId'),
                ),
              ),
            ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.surfaceRaisedOf(context),
            border: Border(
              top: BorderSide(
                color: AppColors.dividerOf(context),
                width: 0.5,
              ),
            ),
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.base,
            vertical: AppSpacing.sm,
          ),
          child: Row(
            children: [
              // Bookmark
              _ActionChip(
                icon: Icons.bookmark_border,
                selectedIcon: Icons.bookmark,
                isSelected: notifier.isBookmarked,
                onTap: () => notifier.toggleBookmark(),
              ),
              const SizedBox(width: AppSpacing.sm),
              // Comment
              _ActionChip(
                icon: Icons.chat_bubble_outline,
                selectedIcon: Icons.chat_bubble,
                isSelected: false,
                label: '${article.commentCount}',
                onTap: () => context.push('/comments/$articleId'),
              ),
              const Spacer(),
              // Share button
              IconButton(
                icon: const Icon(Icons.share_outlined),
                tooltip: 'Share article',
                onPressed: () => _shareArticle(context, article),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _shareArticle(BuildContext context, ArticleDetail article) {
    final url =
        'https://way2news.com/article/${Uri.encodeComponent(article.id)}';
    final text = '${article.title}\n\n$url';
    Share.share(text, subject: article.title);
  }
}

class _ActionChip extends StatelessWidget {
  const _ActionChip({
    required this.icon,
    required this.selectedIcon,
    required this.isSelected,
    this.label,
    required this.onTap,
  });

  final IconData icon;
  final IconData selectedIcon;
  final bool isSelected;
  final String? label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.full),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.brandBlue.withValues(alpha: 0.12)
              : AppColors.onSurfaceMutedOf(context).withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(AppRadius.full),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isSelected ? selectedIcon : icon,
              size: 18,
              color: isSelected
                  ? AppColors.brandBlue
                  : AppColors.onSurfaceMutedOf(context),
            ),
            if (label != null) ...[
              const SizedBox(width: AppSpacing.xxs),
              Text(
                label!,
                style: AppTextStyles.caption.copyWith(
                  color: isSelected
                      ? AppColors.brandBlue
                      : AppColors.onSurfaceMutedOf(context),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
