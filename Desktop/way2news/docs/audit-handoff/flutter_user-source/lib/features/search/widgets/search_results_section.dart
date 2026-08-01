import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/design_system/design_system.dart';
import '../../../shared/models/article_preview.dart';
import '../../../shared/widgets/article/category_chip.dart';
import '../../../shared/widgets/feedback/error_widget.dart';
import '../../../shared/widgets/feedback/loading_widgets.dart';

class SearchResultsSection extends StatelessWidget {
  const SearchResultsSection({
    super.key,
    required this.articles,
    required this.isLoading,
    this.error,
    required this.onRetry,
    required this.onTap,
  });

  final List<ArticlePreview> articles;
  final bool isLoading;
  final String? error;
  final VoidCallback onRetry;
  final void Function(ArticlePreview) onTap;

  @override
  Widget build(BuildContext context) {
    if (isLoading && articles.isEmpty) {
      return const AppLoadingView(message: 'Searching stories');
    }

    if (error != null && articles.isEmpty) {
      return AppErrorView(message: error!, onRetry: onRetry);
    }

    if (articles.isEmpty && !isLoading) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.search_off_outlined,
              size: 64,
              color: AppColors.onSurfaceMuted,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'No articles found',
              style: AppTextStyles.headlineSmall,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Try different search terms or filters',
              style: AppTextStyles.bodyLarge.copyWith(
                color: AppColors.onSurfaceMuted,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      cacheExtent: 1200,
      itemCount: articles.length + (isLoading ? 1 : 0),
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (context, index) {
        if (index == articles.length) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: CircularProgressIndicator(),
            ),
          );
        }

        final article = articles[index];
        return _SearchResultCard(
          article: article,
          onTap: () => onTap(article),
        );
      },
    );
  }
}

class _SearchResultCard extends StatelessWidget {
  const _SearchResultCard({required this.article, required this.onTap});

  final ArticlePreview article;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: Padding(
          padding: AppSpacing.pagePadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          article.title,
                          style: AppTextStyles.bodyMedium.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (article.excerpt != null) ...[
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            article.excerpt!,
                            style: AppTextStyles.bodySmall.copyWith(
                              color: AppColors.onSurfaceMuted,
                            ),
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (article.imageUrl != null && article.imageUrl!.isNotEmpty)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                      child: CachedNetworkImage(
                        imageUrl: article.imageUrl!,
                        width: 80,
                        height: 80,
                        fit: BoxFit.cover,
                        memCacheWidth: 240,
                        fadeInDuration: const Duration(milliseconds: 200),
                        placeholder: (_, __) => Container(
                          width: 80,
                          height: 80,
                          color: AppColors.outlineOf(context)
                              .withValues(alpha: 0.1),
                        ),
                        errorWidget: (_, __, ___) => Container(
                          width: 80,
                          height: 80,
                          color: AppColors.outlineOf(context)
                              .withValues(alpha: 0.1),
                          child: const Icon(
                            Icons.image_outlined,
                            color: AppColors.onSurfaceMuted,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  CategoryChip(
                      label: article.categoryName, slug: article.categorySlug),
                  const SizedBox(width: AppSpacing.sm),
                  if (article.locationName != null ||
                      article.publishedAt != null)
                    Text(
                      [
                        if (article.locationName != null) article.locationName!,
                        if (article.publishedAt != null)
                          DateFormat.yMMMd().format(article.publishedAt!),
                      ].join(' · '),
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.onSurfaceMuted,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
