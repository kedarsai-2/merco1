import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../core/design_system/design_system.dart';
import '../../models/article_preview.dart';

class StoryImage extends StatelessWidget {
  const StoryImage({
    super.key,
    required this.article,
  });

  final ArticlePreview article;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.semanticOf(context);
    final imageUrl = article.imageUrl;

    return Semantics(
      image: true,
      label: imageUrl?.isNotEmpty == true
          ? 'Story image for ${article.title}'
          : 'Image unavailable for ${article.title}',
      child: ClipRRect(
        borderRadius: AppRadius.card,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: colors.surfaceSubtle,
            border: Border.all(color: colors.divider, width: 0.5),
            borderRadius: AppRadius.card,
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (imageUrl?.isNotEmpty == true)
                _NetworkStoryImage(
                  article: article,
                  imageUrl: imageUrl!,
                )
              else
                _StoryImageFallback(article: article),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: 54,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [
                        colors.textPrimary.withValues(alpha: 0.24),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NetworkStoryImage extends StatelessWidget {
  const _NetworkStoryImage({
    required this.article,
    required this.imageUrl,
  });

  final ArticlePreview article;
  final String imageUrl;

  @override
  Widget build(BuildContext context) {
    final cacheWidth = (MediaQuery.sizeOf(context).width *
            MediaQuery.devicePixelRatioOf(context))
        .round()
        .clamp(320, 1400)
        .toInt();

    return CachedNetworkImage(
      imageUrl: imageUrl,
      fit: BoxFit.cover,
      memCacheWidth: cacheWidth,
      maxWidthDiskCache: cacheWidth,
      fadeInDuration: AppMotion.duration(context, AppDurations.fast),
      placeholder: (_, __) => const _StoryImageSkeleton(),
      errorWidget: (_, __, ___) => _StoryImageFallback(
        article: article,
        label: 'Image unavailable',
      ),
    );
  }
}

class _StoryImageSkeleton extends StatelessWidget {
  const _StoryImageSkeleton();

  @override
  Widget build(BuildContext context) {
    return const AppSkeleton.box(
      height: double.infinity,
      borderRadius: AppRadius.card,
    );
  }
}

class _StoryImageFallback extends StatelessWidget {
  const _StoryImageFallback({
    required this.article,
    this.label = 'No image available',
  });

  final ArticlePreview article;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.semanticOf(context);
    final categoryColor = AppColors.categoryForegroundOf(
      context,
      article.categorySlug,
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceSubtle,
        borderRadius: AppRadius.card,
      ),
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: AppColors.categoryContainerOf(
                      context,
                      article.categorySlug,
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    _categoryIcon(article.categorySlug),
                    color: categoryColor,
                    size: 34,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: AppTypography.metadata.copyWith(
                    color: colors.textMuted,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  article.categoryName,
                  textAlign: TextAlign.center,
                  style: AppTypography.sectionTitle.copyWith(
                    color: colors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

IconData _categoryIcon(String slug) => switch (slug.toLowerCase()) {
      'politics' => Icons.account_balance_outlined,
      'sports' => Icons.sports_cricket_outlined,
      'weather' => Icons.cloud_outlined,
      'business' => Icons.trending_up_rounded,
      'education' => Icons.school_outlined,
      'health' => Icons.health_and_safety_outlined,
      'crime' => Icons.gavel_outlined,
      'agriculture' => Icons.grass_outlined,
      'local' => Icons.location_city_outlined,
      _ => Icons.article_outlined,
    };
