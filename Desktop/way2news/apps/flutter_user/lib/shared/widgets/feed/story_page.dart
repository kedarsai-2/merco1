import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/design_system/design_system.dart';
import '../../models/article_preview.dart';
import '../article/category_chip.dart';
import 'source_metadata.dart';
import 'story_actions.dart';
import 'story_image.dart';

class StoryPage extends StatelessWidget {
  const StoryPage({
    super.key,
    required this.article,
    required this.body,
    this.isLoadingBody = false,
    required this.pageIndex,
    required this.pageCount,
    required this.onSaveToggle,
    required this.onReactToggle,
    required this.onShare,
    required this.onReadMore,
    this.onMore,
  });

  final ArticlePreview article;
  final String body;
  final bool isLoadingBody;
  final int pageIndex;
  final int pageCount;
  final FutureOr<void> Function(bool nextValue) onSaveToggle;
  final FutureOr<void> Function(bool nextValue) onReactToggle;
  final FutureOr<void> Function() onShare;
  final VoidCallback onReadMore;
  final VoidCallback? onMore;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.semanticOf(context);

    return ColoredBox(
      color: colors.background,
      child: SafeArea(
        top: false,
        bottom: true,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final height = constraints.maxHeight;
            final textScale = MediaQuery.textScalerOf(context).scale(1);
            final accessibilityLayout = textScale >= 1.6;
            final imageHeight = accessibilityLayout
                ? (width / 3.4).clamp(88.0, 112.0)
                : (width / 1.6).clamp(
                    132.0,
                    (height * 0.42).clamp(132.0, 300.0),
                  );

            return Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.base,
                AppSpacing.base,
                AppSpacing.base,
                AppSpacing.sm,
              ),
              child: accessibilityLayout
                  ? SingleChildScrollView(
                      child: _StoryPageContent(
                        article: article,
                        body: body,
                        isLoadingBody: isLoadingBody,
                        imageHeight: imageHeight,
                        pageIndex: pageIndex,
                        pageCount: pageCount,
                        onSaveToggle: onSaveToggle,
                        onReactToggle: onReactToggle,
                        onShare: onShare,
                        onReadMore: onReadMore,
                        onMore: onMore,
                        fixedTextArea: false,
                      ),
                    )
                  : _StoryPageContent(
                      article: article,
                      body: body,
                      isLoadingBody: isLoadingBody,
                      imageHeight: imageHeight,
                      pageIndex: pageIndex,
                      pageCount: pageCount,
                      onSaveToggle: onSaveToggle,
                      onReactToggle: onReactToggle,
                      onShare: onShare,
                      onReadMore: onReadMore,
                      onMore: onMore,
                    ),
            );
          },
        ),
      ),
    );
  }
}

class _StoryPageContent extends StatelessWidget {
  const _StoryPageContent({
    required this.article,
    required this.body,
    required this.isLoadingBody,
    required this.imageHeight,
    required this.pageIndex,
    required this.pageCount,
    required this.onSaveToggle,
    required this.onReactToggle,
    required this.onShare,
    required this.onReadMore,
    this.onMore,
    this.fixedTextArea = true,
  });

  final ArticlePreview article;
  final String body;
  final bool isLoadingBody;
  final double imageHeight;
  final int pageIndex;
  final int pageCount;
  final FutureOr<void> Function(bool nextValue) onSaveToggle;
  final FutureOr<void> Function(bool nextValue) onReactToggle;
  final FutureOr<void> Function() onShare;
  final VoidCallback onReadMore;
  final VoidCallback? onMore;
  final bool fixedTextArea;

  @override
  Widget build(BuildContext context) {
    final text = _StoryText(
      article: article,
      body: body,
      isLoadingBody: isLoadingBody,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: imageHeight,
          child: Hero(
            tag: articleHeroTag(article.id),
            child: StoryImage(article: article),
          ),
        ),
        const SizedBox(height: AppSpacing.base),
        if (fixedTextArea)
          Expanded(
            child: SingleChildScrollView(
              primary: false,
              child: text,
            ),
          )
        else
          text,
        const SizedBox(height: AppSpacing.sm),
        _NextStoryHint(
          current: pageIndex + 1,
          total: pageCount,
        ),
        const SizedBox(height: AppSpacing.xs),
        StoryActions(
          article: article,
          onSaveToggle: onSaveToggle,
          onReactToggle: onReactToggle,
          onShare: onShare,
          onReadMore: onReadMore,
          onMore: onMore,
        ),
        if (!fixedTextArea) const SizedBox(height: 132),
      ],
    );
  }
}

class _StoryText extends StatelessWidget {
  const _StoryText({
    required this.article,
    required this.body,
    required this.isLoadingBody,
  });

  final ArticlePreview article;
  final String body;
  final bool isLoadingBody;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.semanticOf(context);
    final locale = Localizations.localeOf(context);
    final summary = _summary(article, body);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.xs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            CategoryChip(
              label: article.categoryName,
              slug: article.categorySlug,
            ),
            if (article.locationName?.isNotEmpty == true)
              AppBadge(
                label: article.locationName!,
                icon: AppIcons.location,
                tone: AppBadgeTone.neutral,
              ),
            if (article.isBreaking)
              const AppBadge(
                label: 'Breaking',
                icon: AppIcons.breaking,
                tone: AppBadgeTone.breaking,
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          article.title,
          maxLines: 4,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.forLocale(
            locale,
            AppTypography.storyHeadline,
          ).copyWith(
            color: colors.textPrimary,
            height: locale.languageCode == 'te' ? 1.34 : 1.25,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        if (isLoadingBody)
          const _BodyLoading()
        else
          Text(
            summary,
            maxLines: 4,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.forLocale(
              locale,
              AppTypography.storySummary,
            ).copyWith(
              color: colors.textSecondary,
              height: locale.languageCode == 'te' ? 1.55 : 1.45,
            ),
          ),
        const SizedBox(height: AppSpacing.md),
        SourceMetadata(article: article),
      ],
    );
  }

  String _summary(ArticlePreview article, String body) {
    final preferred = article.excerpt?.trim();
    if (preferred != null && preferred.isNotEmpty) return preferred;
    final collapsed = body.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (collapsed.isEmpty) return 'Tap Read more for the full story.';
    return collapsed.length <= 180
        ? collapsed
        : '${collapsed.substring(0, 180)}...';
  }
}

class _BodyLoading extends StatelessWidget {
  const _BodyLoading();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      label: 'Loading story summary',
      child: const Column(
        children: [
          AppSkeleton.box(height: 20),
          SizedBox(height: AppSpacing.xs),
          AppSkeleton.box(height: 20),
          SizedBox(height: AppSpacing.xs),
          AppSkeleton.box(height: 20, width: 260),
        ],
      ),
    );
  }
}

class _NextStoryHint extends StatelessWidget {
  const _NextStoryHint({
    required this.current,
    required this.total,
  });

  final int current;
  final int total;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.semanticOf(context);
    if (total <= 1) return const SizedBox.shrink();

    return Semantics(
      label: 'Story $current of $total. Swipe up for next story.',
      child: ExcludeSemantics(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.keyboard_arrow_up_rounded,
              size: 16,
              color: colors.textMuted,
            ),
            const SizedBox(width: AppSpacing.xxs),
            Flexible(
              child: Text(
                'Swipe up for next story',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.metadata.copyWith(
                  color: colors.textMuted,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
