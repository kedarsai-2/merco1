import 'package:flutter/material.dart';
import '../../../l10n/app_localizations.dart';
import '../../../core/design_system/design_system.dart';
import '../../models/article_preview.dart';
import '../article/category_chip.dart';

/// Fits a complete story into the viewport — no internal scrolling.
class FitStoryContent extends StatelessWidget {
  const FitStoryContent({
    super.key,
    required this.article,
    required this.body,
    this.pageLabel,
    this.isLoadingBody = false,
    this.expandedImage = false,
    this.readersCount,
    this.isLive = false,
  });

  final ArticlePreview article;
  final String body;
  final String? pageLabel;
  final bool isLoadingBody;
  final bool expandedImage;

  /// Optional reader-count string shown over the hero image (e.g. "1.6 Lakh readers now").
  /// Hidden when null.
  final String? readersCount;

  /// When true, shows a red LIVE badge on the hero image.
  final bool isLive;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final totalH = constraints.maxHeight;
        if (totalH <= 0) return const SizedBox.shrink();

        final imageShare = expandedImage ? 0.42 : 0.36;
        final imageHeight = (totalH * imageShare).clamp(100.0, totalH * 0.45);

        // H11: pad the top of the hero image by the device's status-bar
        // inset so it doesn't render under the notch on iPhone 14+ /
        // Android edge-to-edge. The host page still owns the outer
        // SafeArea so this stays compatible with nested layouts.
        final statusInset = MediaQuery.paddingOf(context).top;

        return Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.base,
            statusInset > 0 ? statusInset : AppSpacing.base,
            AppSpacing.base,
            AppSpacing.base,
          ),
          child: Column(
            children: [
              SizedBox(
                height: imageHeight,
                child: _StoryImage(
                  article: article,
                  pageLabel: pageLabel,
                  readersCount: readersCount,
                  isLive: isLive,
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  primary: false,
                  padding: const EdgeInsets.only(top: AppSpacing.xs),
                  child: SelectionArea(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: CategoryChip(
                                label: article.categoryName,
                                slug: article.categorySlug,
                              ),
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
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          article.title,
                          style: AppTextStyles.sectionHeadline.copyWith(
                            color: AppColors.onSurfaceOf(context),
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        if (isLoadingBody)
                          Semantics(
                            liveRegion: true,
                            label: 'Loading story',
                            child: Center(
                              child: CircularProgressIndicator.adaptive(),
                            ),
                          )
                        else
                          Text(
                            body,
                            style: AppTextStyles.bodyLarge.copyWith(
                              color: AppColors.onSurfaceOf(context),
                              height: 1.5,
                            ),
                          ),
                        _MetaRow(article: article),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _StoryImage extends StatelessWidget {
  const _StoryImage({
    required this.article,
    this.pageLabel,
    this.readersCount,
    this.isLive = false,
  });

  final ArticlePreview article;
  final String? pageLabel;
  final String? readersCount;
  final bool isLive;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (article.imageUrl != null)
            LayoutBuilder(
              builder: (context, constraints) => AppImage(
                url: article.imageUrl,
                width: constraints.maxWidth,
                height: constraints.maxHeight,
                semanticLabel: article.title,
              ),
            )
          else
            ColoredBox(
              color: AppColors.surfacePressed,
              child: Icon(
                Icons.article_outlined,
                color: AppColors.onSurfaceMuted,
                size: 40,
              ),
            ),

          // Reader count overlay — bottom-left of hero image.
          if (readersCount != null && readersCount!.isNotEmpty)
            Positioned(
              left: AppSpacing.sm,
              bottom: AppSpacing.sm,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.onSurface.withValues(alpha: 0.72),
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.xs,
                  ),
                  child: Text(
                    readersCount!,
                    style: AppTextStyles.caption.copyWith(color: Colors.white),
                  ),
                ),
              ),
            ),

          // LIVE badge — bottom-right of hero image.
          if (isLive)
            Positioned(
              right: AppSpacing.sm,
              bottom: AppSpacing.sm,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.brand,
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.xs,
                  ),
                  child: Text(
                    l10n?.liveNow ?? 'LIVE',
                    style: AppTextStyles.caption.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _MetaRow extends StatelessWidget {
  const _MetaRow({required this.article});

  final ArticlePreview article;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xs),
      child: Row(
        children: [
          if (article.authorName != null && article.authorName!.isNotEmpty)
            CircleAvatar(
              radius: 11,
              backgroundColor: AppColors.brandBlueLight,
              child: Text(
                article.authorName![0].toUpperCase(),
                style: AppTextStyles.caption.copyWith(color: AppColors.brand),
              ),
            ),
          if (article.authorName != null && article.authorName!.isNotEmpty) ...[
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                article.authorName!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.onSurfaceOf(context),
                ),
              ),
            ),
          ],
          if (article.publishedAt != null)
            Text(
              _relativeTime(article.publishedAt!),
              style: AppTextStyles.caption.copyWith(
                color: AppColors.onSurfaceSecondaryOf(context),
              ),
            ),
        ],
      ),
    );
  }

  String _relativeTime(DateTime time) {
    final diff = DateTime.now().difference(time);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }
}
