import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/widgets.dart';
import '../providers/magazines_providers.dart';

class MagazineEditionPage extends ConsumerWidget {
  const MagazineEditionPage({
    super.key,
    required this.slug,
    required this.editionId,
  });

  final String slug;
  final String editionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final editionAsync = ref.watch(
      magazineEditionProvider((slug: slug, editionId: editionId)),
    );

    return Scaffold(
      appBar: AppBar(title: Text(l10n?.magazinesTitle ?? 'Magazine')),
      body: editionAsync.when(
        loading: () => const AppLoadingView(),
        error: (_, __) => AppErrorView(
          message: l10n?.magazinesLoadError ??
              'Could not load this edition. Try again.',
          onRetry: () => ref.invalidate(
            magazineEditionProvider((slug: slug, editionId: editionId)),
          ),
        ),
        data: (edition) {
          return ListView(
            padding: AppSpacing.pagePadding,
            children: [
              Text(edition.title, style: AppTextStyles.titleLarge),
              if (edition.summary != null) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(
                  edition.summary!,
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.onSurfaceSecondaryOf(context),
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.lg),
              Text(
                l10n?.magazinesContents ?? 'In this edition',
                style: AppTextStyles.titleSmall,
              ),
              const SizedBox(height: AppSpacing.sm),
              if (edition.articles.isEmpty)
                AppEmptyState(
                  title: l10n?.magazinesEmptyEditionTitle ?? 'Nothing here yet',
                  message: l10n?.magazinesEmptyEditionMessage ??
                      'This edition has no articles yet.',
                  icon: AppIcons.magazine,
                  variant: AppFeedbackVariant.compact,
                )
              else
                ...edition.articles.map(
                  (article) => AppCard(
                    onTap: () => context.push('/article/${article.articleId}'),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(article.title, style: AppTextStyles.titleSmall),
                        if (article.excerpt != null) ...[
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            article.excerpt!,
                            style: AppTextStyles.bodySmall.copyWith(
                              color: AppColors.onSurfaceSecondaryOf(context),
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
