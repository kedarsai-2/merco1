import 'package:flutter/material.dart';
import '../../../l10n/app_localizations.dart';
import '../../../core/design_system/design_system.dart';
import '../../models/article_preview.dart';
import '../article/story_header.dart';
import 'fit_story_content.dart';

/// One viewport-sized story — full article visible without scrolling.
class FullStoryPage extends StatelessWidget {
  const FullStoryPage({
    super.key,
    required this.article,
    this.body,
    this.isLoadingBody = false,
    this.onBookmarkToggle,
    this.onCommentTap,
    this.onShareTap,
    this.onMoreTap,
    this.pageLabel,
    this.pageIndex,
    this.pageCount,
    this.expandedImage = false,
    this.readersCount,
    this.isLive = false,
  });

  final ArticlePreview article;
  final String? body;
  final bool isLoadingBody;
  final ValueChanged<bool>? onBookmarkToggle;
  final VoidCallback? onCommentTap;
  final VoidCallback? onShareTap;
  final VoidCallback? onMoreTap;
  final String? pageLabel;
  final int? pageIndex;
  final int? pageCount;
  final bool expandedImage;

  /// Optional reader-count string shown over the hero image (e.g. "1.6 Lakh readers now").
  final String? readersCount;

  /// When true, shows a red LIVE badge on the hero image.
  final bool isLive;

  String get _resolvedBody => body ?? article.content ?? article.excerpt ?? '';

  @override
  Widget build(BuildContext context) {
    // H11: wrap in SafeArea (top: false — the host Scaffold/AppBar handles
    // the notch status bar; bottom: true — gesture-bar / home-indicator
    // safe inset) so the hero image isn't tucked under the notch on
    // iPhone 14+ and so the action bar isn't pinned to the very bottom.
    return ColoredBox(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: SafeArea(
        top: false,
        bottom: true,
        child: Column(
          children: [
            Expanded(
              child: FitStoryContent(
                article: article,
                body: _resolvedBody,
                pageLabel: pageLabel,
                isLoadingBody: isLoadingBody,
                expandedImage: expandedImage,
                readersCount: readersCount,
                isLive: isLive,
              ),
            ),
            if (pageCount != null && pageCount! > 1)
              _PageDots(
                count: pageCount!,
                index: pageIndex ?? 0,
                pageLabel: pageLabel,
              ),
            StoryActionBar(
              article: article,
              onBookmarkToggle: onBookmarkToggle ?? (_) {},
              onCommentTap: onCommentTap ?? () {},
              onShareTap: onShareTap ?? () {},
              onMoreTap: onMoreTap,
            ),
          ],
        ),
      ),
    );
  }
}

class _PageDots extends StatelessWidget {
  const _PageDots({
    required this.count,
    required this.index,
    this.pageLabel,
  });

  final int count;
  final int index;
  final String? pageLabel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final visible = count.clamp(0, 7);
    final start =
        (index - visible ~/ 2).clamp(0, (count - visible).clamp(0, count));

    return Padding(
      padding: const EdgeInsets.only(
        top: AppSpacing.xxs,
        bottom: AppSpacing.xxs,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(visible, (offset) {
              final dotIndex = start + offset;
              if (dotIndex >= count) return const SizedBox.shrink();
              final active = dotIndex == index;
              return AnimatedContainer(
                duration: AppMotion.duration(context, AppDurations.fast),
                curve: AppMotion.curve(context, Curves.easeOutCubic),
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: active ? 16 : 6,
                height: 6,
                decoration: BoxDecoration(
                  color: active
                      ? AppColors.brand
                      : AppColors.onSurfaceMuted.withValues(alpha: 0.35),
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
              );
            }),
          ),
          if (pageLabel != null)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xxs),
              child: Text(
                l10n?.pageOfPages(index + 1, count) ??
                    '${index + 1} of $count Pages',
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.onSurfaceSecondaryOf(context),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
