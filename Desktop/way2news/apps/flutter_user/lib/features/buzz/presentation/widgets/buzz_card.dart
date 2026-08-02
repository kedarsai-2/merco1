import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/models/article_preview.dart';

/// Image-forward card for the Buzz vertical. Carries an explicit
/// "Entertainment" label so viral content is never mistaken for verified news.
class BuzzCard extends StatelessWidget {
  const BuzzCard({super.key, required this.article});

  final ArticlePreview article;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppCard(
      padding: EdgeInsets.zero,
      onTap: () => context.push('/article/${article.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (article.imageUrl != null)
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(AppRadius.base),
              ),
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: AppImage(url: article.imageUrl!),
              ),
            ),
          Padding(
            padding: AppSpacing.cardPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppBadge(
                  label: l10n?.buzzEntertainmentLabel ?? 'Entertainment',
                  tone: AppBadgeTone.accent,
                  icon: AppIcons.buzz,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  article.title,
                  style: AppTextStyles.titleMedium,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
