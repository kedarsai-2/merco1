import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/analytics/differentiation_analytics.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/features/content/presentation/providers/content_providers.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/storage/storage_providers.dart';
import '../../../l10n/app_localizations.dart';
import '../../models/feed_reason.dart';

/// Explains, in plain language, why a story surfaced in the reader's feed and
/// offers calm controls to adjust it. The explanation is derived only from the
/// feed-service [FeedReason] contract — no raw scores or ranking weights are
/// ever shown.
class WhyThisStorySheet {
  const WhyThisStorySheet._();

  static Future<void> show({
    required BuildContext context,
    required WidgetRef ref,
    required FeedReason reason,
    required String articleId,
    String? categorySlug,
  }) {
    ref
        .read(differentiationAnalyticsProvider)
        .trackEvent('why_story_opened', articleId: articleId);
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _WhyThisStoryContent(
        reason: reason,
        articleId: articleId,
        categorySlug: categorySlug,
      ),
    );
  }
}

class _WhyThisStoryContent extends ConsumerWidget {
  const _WhyThisStoryContent({
    required this.reason,
    required this.articleId,
    required this.categorySlug,
  });

  final FeedReason reason;
  final String articleId;
  final String? categorySlug;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final colors = AppColors.semanticOf(context);
    final isBreaking = reason.reasonCode == FeedReasonCode.breakingNews;

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius:
            const BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      ),
      padding: EdgeInsets.only(
        left: AppSpacing.base,
        right: AppSpacing.base,
        top: AppSpacing.md,
        bottom: MediaQuery.paddingOf(context).bottom + AppSpacing.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.whyThisStory,
                  style: AppTextStyles.sectionHeadline
                      .copyWith(color: colors.textPrimary),
                ),
              ),
              IconButton(
                icon: Icon(Icons.close_rounded, color: colors.textMuted),
                tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            _explanation(l10n),
            style: AppTextStyles.bodyMedium
                .copyWith(color: colors.textSecondary, height: 1.45),
          ),
          if (isBreaking) ...[
            const SizedBox(height: AppSpacing.md),
            _PublicImportanceNote(text: l10n.whyPublicImportanceNote),
          ],
          ..._actions(context, ref, l10n),
          const SizedBox(height: AppSpacing.sm),
        ],
      ),
    );
  }

  String _explanation(AppLocalizations l10n) {
    final p = reason.displayParameters;
    switch (reason.reasonCode) {
      case FeedReasonCode.breakingNews:
        return l10n.whyBreakingNews;
      case FeedReasonCode.selectedLocality:
        return l10n.whySelectedLocality(p['localityName'] ?? '');
      case FeedReasonCode.selectedMandal:
        return l10n.whySelectedMandal(p['mandalName'] ?? '');
      case FeedReasonCode.selectedDistrict:
        return l10n.whySelectedDistrict(p['districtName'] ?? '');
      case FeedReasonCode.selectedState:
        return l10n.whySelectedState(p['stateName'] ?? '');
      case FeedReasonCode.followedTopic:
        return l10n.whyFollowedTopic(p['topicName'] ?? '');
      case FeedReasonCode.chosenLanguage:
        return l10n.whyChosenLanguage;
      case FeedReasonCode.editoriallyFeatured:
        return l10n.whyEditoriallyFeatured;
      case FeedReasonCode.trending:
      case FeedReasonCode.trendingLocally:
        return l10n.whyTrending;
      case FeedReasonCode.generalFeed:
        return l10n.whyGeneralFeed;
    }
  }

  List<Widget> _actions(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
  ) {
    // Breaking news is public-importance content — never offer to tune it down.
    if (reason.reasonCode == FeedReasonCode.breakingNews) return const [];
    if (reason.availableActions.isEmpty) return const [];

    final buttons = <Widget>[];
    for (final action in reason.availableActions) {
      switch (action) {
        case FeedReasonAction.changeLocation:
          buttons.add(_ActionButton(
            icon: Icons.place_outlined,
            label: l10n.whyAdjustLocation,
            onTap: () {
              Navigator.of(context).pop();
              context.push('/district-settings');
            },
          ));
        case FeedReasonAction.manageTopics:
          buttons.add(_ActionButton(
            icon: Icons.interests_outlined,
            label: l10n.whyManageTopics,
            onTap: () {
              Navigator.of(context).pop();
              context.push('/interests-settings');
            },
          ));
        case FeedReasonAction.showFewer:
          buttons.add(_ActionButton(
            icon: Icons.thumb_down_alt_outlined,
            label: l10n.whyShowFewer,
            onTap: () => _showFewer(context, ref, l10n),
          ));
      }
    }

    return [
      const SizedBox(height: AppSpacing.lg),
      Divider(color: AppColors.dividerOf(context), height: 1),
      const SizedBox(height: AppSpacing.sm),
      ...buttons,
    ];
  }

  Future<void> _showFewer(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
  ) async {
    // Resolve the category slug to suppress. Prefer the explicit slug passed by
    // the caller (from the feed preview); fall back to a slug carried in the
    // reason's display parameters if present.
    final slug =
        (categorySlug ?? reason.displayParameters['categorySlug'])?.trim();

    // Never log the category name — only the action taken.
    ref.read(differentiationAnalyticsProvider).trackEvent(
      'why_story_preference_changed',
      articleId: articleId,
      eventData: const {'action': 'SHOW_FEWER'},
    );

    if (slug != null && slug.isNotEmpty) {
      final prefs = ref.read(preferencesStorageProvider);
      await prefs.addSuppressedCategory(slug);
      // Best-effort backend mirror — fire-and-forget, never blocks the UI.
      _mirrorToBackend(ref.read(dioProvider), prefs.suppressedCategories);
      // Refresh so the next feed page respects the new suppression.
      unawaited(ref.read(feedProvider.notifier).refresh());
    }

    if (!context.mounted) return;
    Navigator.of(context).pop();

    AppSnackbar.show(
      context,
      message: l10n.whyShowFewerDone,
      type: AppSnackbarType.success,
      actionLabel: l10n.whyUndo,
      onAction: () async {
        if (slug == null || slug.isEmpty) return;
        final prefs = ref.read(preferencesStorageProvider);
        await prefs.removeSuppressedCategory(slug);
        _mirrorToBackend(ref.read(dioProvider), prefs.suppressedCategories);
        unawaited(ref.read(feedProvider.notifier).refresh());
      },
    );
  }

  void _mirrorToBackend(Dio dio, Set<String> slugs) {
    dio.patch<void>(
      '/users/me/preferences',
      data: {'suppressedCategorySlugs': slugs.toList()},
    ).catchError((Object _) =>
        Response<void>(requestOptions: RequestOptions(path: '/users/me/preferences')));
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.semanticOf(context);
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: InkWell(
        borderRadius: AppRadius.chip,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
          child: Row(
            children: [
              Icon(icon, size: 20, color: colors.textSecondary),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  label,
                  style: AppTextStyles.labelLarge
                      .copyWith(color: colors.textPrimary),
                ),
              ),
              Icon(Icons.chevron_right_rounded,
                  size: 20, color: colors.textMuted),
            ],
          ),
        ),
      ),
    );
  }
}

class _PublicImportanceNote extends StatelessWidget {
  const _PublicImportanceNote({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.semanticOf(context);
    return Container(
      padding: AppSpacing.cardPadding,
      decoration: BoxDecoration(
        color: colors.surfaceSubtle,
        borderRadius: AppRadius.card,
        border: Border.all(color: colors.divider),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.campaign_outlined, size: 18, color: colors.information),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              text,
              style: AppTextStyles.bodySmall
                  .copyWith(color: colors.textSecondary, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}
