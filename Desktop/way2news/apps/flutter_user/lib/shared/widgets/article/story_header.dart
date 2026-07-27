import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../../core/design_system/design_system.dart';
import '../../models/article_preview.dart';
import '../actions/bookmark_button.dart';
import '../actions/like_button.dart';
import '../article/category_chip.dart';

/// Article detail header with hero image, headline, and metadata row.
class StoryHeader extends StatelessWidget {
  const StoryHeader({
    super.key,
    required this.article,
    this.body,
  });

  final ArticlePreview article;
  final String? body;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (article.imageUrl != null) _HeroImage(article: article),
        Padding(
          padding: AppSpacing.pagePadding,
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
                    Text(
                      'BREAKING',
                      style: AppTextStyles.overline.copyWith(
                        color: AppColors.brand,
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                article.title,
                style: AppTextStyles.heroHeadline.copyWith(
                  color: AppColors.onSurfaceOf(context),
                ),
              ),
              if (article.excerpt != null) ...[
                const SizedBox(height: AppSpacing.md),
                Text(
                  article.excerpt!,
                  style: AppTextStyles.bodyLarge.copyWith(
                    color: AppColors.onSurfaceSecondaryOf(context),
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.base),
              _MetadataRow(article: article),
              if (body != null) ...[
                const SizedBox(height: AppSpacing.xl),
                Text(
                  body!,
                  style: AppTextStyles.bodyLarge.copyWith(
                    color: AppColors.onSurfaceOf(context),
                    height: 1.7,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _HeroImage extends StatelessWidget {
  const _HeroImage({required this.article});

  final ArticlePreview article;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: Hero(
        tag: articleHeroTag(article.id),
        child: CachedNetworkImage(
          imageUrl: article.imageUrl!,
          fit: BoxFit.cover,
          placeholder: (_, __) =>
              const AppSkeleton.box(height: double.infinity),
          errorWidget: (_, __, ___) => ColoredBox(
            color: AppColors.surfacePressed,
            child: Icon(
              Icons.image_not_supported_outlined,
              color: AppColors.onSurfaceMuted,
            ),
          ),
        ),
      ),
    );
  }
}

class _MetadataRow extends StatelessWidget {
  const _MetadataRow({required this.article});

  final ArticlePreview article;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (article.authorAvatarUrl != null)
          CircleAvatar(
            radius: 14,
            backgroundImage: NetworkImage(article.authorAvatarUrl!),
          )
        else if (article.authorName != null)
          CircleAvatar(
            radius: 14,
            backgroundColor: AppColors.brandBlueLight,
            child: Text(
              article.authorName![0].toUpperCase(),
              style: AppTextStyles.label.copyWith(color: AppColors.brand),
            ),
          ),
        if (article.authorName != null) ...[
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              article.authorName!,
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.onSurfaceOf(context),
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
        if (article.publishedAt != null)
          Text(
            timeago.format(article.publishedAt!),
            style: AppTextStyles.caption.copyWith(
              color: AppColors.onSurfaceSecondaryOf(context),
            ),
          ),
      ],
    );
  }
}

/// Sticky action bar for article detail (bookmark, comment, share, TTS).
class StoryActionBar extends StatelessWidget {
  const StoryActionBar({
    super.key,
    required this.article,
    required this.onBookmarkToggle,
    required this.onCommentTap,
    required this.onShareTap,
    this.onLikeToggle,
    this.onTtsTap,
    this.onMoreTap,
  });

  final ArticlePreview article;
  final ValueChanged<bool> onBookmarkToggle;
  final VoidCallback onCommentTap;
  final VoidCallback onShareTap;
  final ValueChanged<bool>? onLikeToggle;
  final VoidCallback? onTtsTap;
  final VoidCallback? onMoreTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDarkRaised : AppColors.surfaceRaised,
        border: Border(
          top: BorderSide(
            color: isDark ? AppColors.dividerDark : AppColors.divider,
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            BookmarkButton(
              isBookmarked: article.isBookmarked,
              onToggle: onBookmarkToggle,
            ),
            _ActionItem(
              icon: AppIcons.comment,
              label: article.commentCount > 0
                  ? article.commentCount.toString()
                  : 'Comment',
              onTap: onCommentTap,
            ),
            _ActionItem(
              icon: AppIcons.share,
              label: 'Share',
              onTap: onShareTap,
            ),
            if (onTtsTap != null)
              _ActionItem(
                icon: AppIcons.textToSpeech,
                label: 'Listen',
                onTap: onTtsTap!,
              ),
            if (onLikeToggle != null)
              LikeButton(
                isLiked: article.isLiked,
                count: article.likeCount,
                onToggle: onLikeToggle!,
                compact: true,
              ),
            if (onMoreTap != null)
              _ActionItem(
                icon: Icons.more_horiz,
                label: 'More',
                onTap: onMoreTap!,
              ),
          ],
        ),
      ),
    );
  }
}

class _ActionItem extends StatelessWidget {
  const _ActionItem({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppMotion.scaleTap(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 22, color: AppColors.onSurfaceMuted),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            label,
            style: AppTextStyles.caption.copyWith(
              color: AppColors.onSurfaceSecondaryOf(context),
            ),
          ),
        ],
      ),
    );
  }
}
