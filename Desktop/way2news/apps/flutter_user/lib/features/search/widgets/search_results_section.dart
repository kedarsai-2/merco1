import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/design_system/design_system.dart';
import '../../../core/features/content/presentation/providers/content_providers.dart';
import '../../../shared/models/article_preview.dart';
import '../../../shared/widgets/article/category_chip.dart';
import '../../../shared/widgets/feedback/error_widget.dart';
import '../../../shared/widgets/feedback/loading_widgets.dart';

class SearchResultsSection extends StatelessWidget {
  const SearchResultsSection({
    super.key,
    required this.articles,
    required this.query,
    required this.viewState,
    required this.isLoading,
    this.error,
    required this.onRetry,
    required this.onTap,
    this.controller,
  });

  final List<ArticlePreview> articles;
  final String query;
  final SearchViewState viewState;
  final bool isLoading;
  final String? error;
  final VoidCallback onRetry;
  final void Function(ArticlePreview) onTap;
  final ScrollController? controller;

  @override
  Widget build(BuildContext context) {
    if (viewState == SearchViewState.loading && articles.isEmpty) {
      return const AppLoadingView(message: 'Searching stories');
    }

    if (viewState == SearchViewState.offline) {
      return AppNetworkErrorView(onRetry: onRetry);
    }

    if (viewState == SearchViewState.error && articles.isEmpty) {
      return AppErrorView(
        title: 'Search unavailable',
        message: 'We could not load search results. Please try again.',
        onRetry: onRetry,
      );
    }

    if (viewState == SearchViewState.noResults) {
      return _NoResults(query: query);
    }

    return Semantics(
      label: '${articles.length} search results for $query',
      liveRegion: true,
      explicitChildNodes: true,
      child: ListView.separated(
        key: const PageStorageKey('search-results'),
        controller: controller,
        cacheExtent: 1200,
        padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
        itemCount: articles.length + (isLoading ? 1 : 0),
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (context, index) {
          if (index == articles.length) {
            return const Padding(
              padding: EdgeInsets.all(AppSpacing.xl),
              child: Center(child: CircularProgressIndicator()),
            );
          }

          final article = articles[index];
          return SearchResultCard(
            article: article,
            onTap: () => onTap(article),
          );
        },
      ),
    );
  }
}

class SearchResultCard extends StatelessWidget {
  const SearchResultCard({
    super.key,
    required this.article,
    required this.onTap,
  });

  final ArticlePreview article;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: _semanticLabel(),
      child: Material(
        color: AppColors.surfaceOf(context),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: AppSpacing.pagePadding,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        article.title,
                        style: AppTextStyles.titleMedium.copyWith(
                          color: AppColors.onSurfaceOf(context),
                          fontWeight: FontWeight.w800,
                          height: 1.28,
                        ),
                      ),
                      if (_hasText(article.excerpt)) ...[
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          article.excerpt!.trim(),
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: AppColors.onSurfaceSecondaryOf(context),
                            height: 1.4,
                          ),
                        ),
                      ],
                      const SizedBox(height: AppSpacing.md),
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.xs,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          if (_hasText(article.categoryName))
                            CategoryChip(
                              label: article.categoryName,
                              slug: article.categorySlug,
                            ),
                          if (_hasText(article.locationName))
                            _MetaText(article.locationName!.trim()),
                          if (article.publishedAt != null)
                            _MetaText(
                              DateFormat.yMMMd().format(article.publishedAt!),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (_hasText(article.imageUrl)) ...[
                  const SizedBox(width: AppSpacing.md),
                  AppImage.thumb(
                    url: article.imageUrl,
                    size: 80,
                    borderRadius: AppRadius.card,
                    semanticLabel: article.title,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _semanticLabel() {
    final pieces = [
      article.title,
      if (_hasText(article.categoryName)) article.categoryName,
      if (_hasText(article.locationName)) article.locationName,
    ];
    return pieces.join(', ');
  }
}

class _MetaText extends StatelessWidget {
  const _MetaText(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: AppTextStyles.bodySmall.copyWith(
        color: AppColors.onSurfaceMutedOf(context),
      ),
    );
  }
}

class _NoResults extends StatelessWidget {
  const _NoResults({required this.query});

  final String query;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      label: 'No search results for $query',
      child: ListView(
        padding: AppSpacing.pagePadding,
        children: [
          Icon(
            Icons.search_off_outlined,
            size: 56,
            color: AppColors.onSurfaceMutedOf(context),
          ),
          const SizedBox(height: AppSpacing.base),
          Text(
            'No results for "$query"',
            style: AppTextStyles.headlineSmall.copyWith(
              color: AppColors.onSurfaceOf(context),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Try a shorter phrase, check spelling, or search for a district, category, or broader topic.',
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.onSurfaceSecondaryOf(context),
              height: 1.45,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

bool _hasText(String? value) => value != null && value.trim().isNotEmpty;
