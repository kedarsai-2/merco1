import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../../core/design_system/design_system.dart';
import '../../models/article_preview.dart';
import '../actions/bookmark_button.dart';
import '../article/category_chip.dart';

/// Feed article card with 16:9 image, headline, metadata, and tap handling.
class NewsCard extends StatelessWidget {
  const NewsCard({
    super.key,
    required this.article,
    this.onTap,
    this.onBookmarkToggle,
    this.compact = false,
  });

  final ArticlePreview article;
  final VoidCallback? onTap;
  final ValueChanged<bool>? onBookmarkToggle;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      semanticLabel: '${article.title}. ${article.categoryName}',
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (article.imageUrl != null && !compact)
            _HeroImage(article: article),
          Padding(
            padding: AppSpacing.cardPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CategoryChip(
                      label: article.categoryName,
                      slug: article.categorySlug,
                    ),
                    if (article.isBreaking) ...[
                      const SizedBox(width: AppSpacing.sm),
                      const _BreakingTag(),
                    ],
                    if (article.isFeatured) ...[
                      const SizedBox(width: AppSpacing.sm),
                      Icon(
                        AppIcons.featured,
                        size: 14,
                        color: AppColors.warning,
                      ),
                    ],
                    const Spacer(),
                    if (onBookmarkToggle != null)
                      BookmarkButton(
                        isBookmarked: article.isBookmarked,
                        onToggle: onBookmarkToggle!,
                        compact: true,
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  article.title,
                  style: AppTextStyles.feedHeadline.copyWith(
                    color: AppColors.onSurfaceOf(context),
                  ),
                  maxLines: compact ? 2 : 3,
                  overflow: TextOverflow.ellipsis,
                ),
                if (article.excerpt != null && !compact) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    article.excerpt!,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.onSurfaceSecondaryOf(context),
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                const SizedBox(height: AppSpacing.md),
                _MetadataRow(article: article),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroImage extends StatelessWidget {
  const _HeroImage({required this.article});

  final ArticlePreview article;

  @override
  Widget build(BuildContext context) {
    final cacheWidth = (MediaQuery.sizeOf(context).width *
            MediaQuery.devicePixelRatioOf(context))
        .round()
        .clamp(320, 1400)
        .toInt();

    return AspectRatio(
      aspectRatio: 16 / 9,
      child: Hero(
        tag: articleHeroTag(article.id),
        child: ClipRRect(
          borderRadius:
              const BorderRadius.vertical(top: Radius.circular(AppRadius.md)),
          child: CachedNetworkImage(
            imageUrl: article.imageUrl!,
            fit: BoxFit.cover,
            memCacheWidth: cacheWidth,
            maxWidthDiskCache: cacheWidth,
            fadeInDuration: AppMotion.duration(context, AppDurations.fast),
            placeholder: (_, __) =>
                const AppSkeleton.box(height: double.infinity),
            errorWidget: (_, __, ___) => ColoredBox(
              color: AppColors.surfacePressed,
              child: Icon(
                Icons.image_not_supported_outlined,
                color: AppColors.onSurfaceMuted,
                size: 32,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BreakingTag extends StatelessWidget {
  const _BreakingTag();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: AppColors.brand.withValues(alpha: 0.12),
        borderRadius: AppRadius.chip,
      ),
      child: Text(
        'BREAKING',
        style: AppTextStyles.overline.copyWith(color: AppColors.brand),
      ),
    );
  }
}

class _MetadataRow extends StatelessWidget {
  const _MetadataRow({required this.article});

  final ArticlePreview article;

  @override
  Widget build(BuildContext context) {
    final parts = <Widget>[];

    if (article.publishedAt != null) {
      parts.add(
        Text(
          timeago.format(article.publishedAt!, locale: 'en_short'),
          style: AppTextStyles.caption.copyWith(
            color: AppColors.onSurfaceSecondaryOf(context),
          ),
        ),
      );
    }

    if (article.locationName != null) {
      if (parts.isNotEmpty) parts.add(_dot(context));
      parts.add(
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              AppIcons.location,
              size: 12,
              color: AppColors.onSurfaceSecondaryOf(context),
            ),
            const SizedBox(width: AppSpacing.xxs),
            Text(
              article.locationName!,
              style: AppTextStyles.caption.copyWith(
                color: AppColors.onSurfaceSecondaryOf(context),
              ),
            ),
          ],
        ),
      );
    }

    if (article.authorName != null) {
      if (parts.isNotEmpty) parts.add(_dot(context));
      parts.add(
        Text(
          article.authorName!,
          style: AppTextStyles.caption.copyWith(
            color: AppColors.onSurfaceSecondaryOf(context),
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      );
    }

    return Wrap(
      spacing: AppSpacing.xs,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: parts,
    );
  }

  Widget _dot(BuildContext context) => Text(
        '·',
        style: AppTextStyles.caption.copyWith(
          color: AppColors.onSurfaceMuted,
        ),
      );
}
