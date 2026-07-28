import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/features/content/presentation/providers/content_providers.dart';
import '../../../core/storage/storage_providers.dart';
import '../../../l10n/app_localizations.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/widgets.dart';
import '../../../shared/widgets/notifications/breaking_news_banner.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key, this.initialArticleId});

  final String? initialArticleId;

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  static const _gestureCoachKey = 'feed_gesture_coach_seen';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final preferences = ref.read(preferencesStorageProvider);
      if (preferences.getBool(_gestureCoachKey)) return;
      AppSnackbar.show(
        context,
        message: AppLocalizations.of(context)!.feedGestureCoach,
        duration: const Duration(seconds: 5),
      );
      await preferences.setBool(_gestureCoachKey, true);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ColoredBox(
        color: Theme.of(context).scaffoldBackgroundColor,
        child: Column(
          children: [
            const BreakingNewsBanner(),
            _HomeTopBar(
              onRefresh: () async {
                HapticFeedback.selectionClick();
                await ref.read(feedProvider.notifier).refresh();
              },
            ),
            Expanded(
              child: PageTurnFeed(
                initialArticleId: widget.initialArticleId,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Kept temporarily for rollback of the canonical shell Saved migration.
// ignore: unused_element
class _ReadLaterTab extends ConsumerWidget {
  const _ReadLaterTab({required this.isGuest});

  final bool isGuest;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookmarkedIds = ref.watch(bookmarkedIdsProvider);

    if (isGuest) {
      return Center(
        child: Padding(
          padding: AppSpacing.pagePadding,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.bookmark_border,
                size: 64,
                color: AppColors.onSurfaceMutedOf(context),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                'Sign in to save stories',
                style: AppTextStyles.sectionHeadline.copyWith(
                  color: AppColors.onSurfaceOf(context),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Create a free account to bookmark articles and read them offline.',
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.onSurfaceSecondaryOf(context),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.xl),
              AppButton.primary(
                label: AppLocalizations.of(context)!.homeSignIn,
                expand: false,
                onPressed: () => context.push('/login'),
              ),
            ],
          ),
        ),
      );
    }

    if (bookmarkedIds.isEmpty) {
      return AppEmptyStates.bookmarks(
        onExplore: () => context.go('/home'),
      );
    }

    return _BookmarkedArticlesList();
  }
}

class _BookmarkedArticlesList extends ConsumerWidget {
  const _BookmarkedArticlesList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookmarksAsync = ref.watch(bookmarksListProvider);

    return bookmarksAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => Center(
        child: Padding(
          padding: AppSpacing.pagePadding,
          child: Column(
            children: [
              const Icon(Icons.error_outline, size: 48, color: AppColors.error),
              const SizedBox(height: AppSpacing.md),
              Text(AppLocalizations.of(context)!.homeCouldNotLoadSaved,
                  style: AppTextStyles.bodyMedium),
              const SizedBox(height: AppSpacing.lg),
              AppButton.primary(
                label: AppLocalizations.of(context)!.homeRetry,
                expand: false,
                onPressed: () => ref.invalidate(bookmarksListProvider),
              ),
            ],
          ),
        ),
      ),
      data: (bookmarkedArticles) {
        if (bookmarkedArticles.isEmpty) {
          return AppEmptyStates.bookmarks(
            onExplore: () => context.go('/home'),
          );
        }

        return ListView.separated(
          padding: EdgeInsets.only(
            top: MediaQuery.paddingOf(context).top + AppSpacing.xl,
            bottom: AppSpacing.xxxl,
            left: AppSpacing.base,
            right: AppSpacing.base,
          ),
          itemCount: bookmarkedArticles.length,
          separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
          itemBuilder: (context, index) {
            final article = bookmarkedArticles[index];
            return _CompactBookmarkCard(
              article: article,
              onTap: () => context.go('/home?articleId=${article.id}'),
              onRemove: () =>
                  ref.read(bookmarkedIdsProvider.notifier).toggle(article.id),
            );
          },
        );
      },
    );
  }
}

class _CompactBookmarkCard extends StatelessWidget {
  const _CompactBookmarkCard({
    required this.article,
    required this.onTap,
    required this.onRemove,
  });

  final ArticlePreview article;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.card,
        side: BorderSide(
          color: AppColors.dividerOf(context),
          width: 0.5,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.card,
        child: Padding(
          padding: AppSpacing.cardPadding,
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: AppSpacing.xxs,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.categoryColor(article.categorySlug)
                            .withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(AppRadius.xs),
                      ),
                      child: Text(
                        article.categoryName,
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.categoryColor(article.categorySlug),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      article.title,
                      style: AppTextStyles.feedHeadline.copyWith(
                        color: AppColors.onSurfaceOf(context),
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      article.excerpt ?? '',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.onSurfaceSecondaryOf(context),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              IconButton(
                onPressed: onRemove,
                icon: Icon(
                  Icons.bookmark_rounded,
                  color: AppColors.brand,
                  size: 24,
                ),
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.brand.withValues(alpha: 0.12),
                  minimumSize: const Size(44, 44),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HomeTopBar extends ConsumerWidget {
  const _HomeTopBar({required this.onRefresh});

  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = AppColors.semanticOf(context);
    final prefs = ref.watch(preferencesStorageProvider);
    final l10n = AppLocalizations.of(context)!;
    final district = prefs.district?.isNotEmpty == true
        ? prefs.district!
        : l10n.selectDistrict;
    final language = AppL10n.getLanguageName(prefs.languageCode);
    final unreadCount = ref.watch(unreadNotificationsCountProvider);

    return Material(
      color: colors.surface,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: colors.divider, width: 0.5)),
        ),
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.base,
              AppSpacing.xs,
              AppSpacing.sm,
              AppSpacing.xs,
            ),
            child: Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () => context.push('/district'),
                    borderRadius: AppRadius.button,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.xs,
                        horizontal: AppSpacing.xs,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            AppIcons.location,
                            color: colors.primary,
                            size: 20,
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Flexible(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  district,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.button.copyWith(
                                    color: colors.textPrimary,
                                  ),
                                ),
                                Text(
                                  language,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.metadata.copyWith(
                                    color: colors.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                AppIconButton(
                  icon: AppIcons.language,
                  semanticLabel: l10n.feedChangeLanguageSemantic,
                  onPressed: () => context.push('/language-settings'),
                ),
                AppIconButton(
                  icon: AppIcons.refresh,
                  semanticLabel: l10n.feedRefreshStoriesSemantic,
                  onPressed: onRefresh,
                ),
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    AppIconButton(
                      icon: unreadCount > 0
                          ? AppIcons.notificationsActive
                          : AppIcons.notifications,
                      semanticLabel: unreadCount > 0
                          ? l10n.feedAlertsUnreadSemantic(unreadCount)
                          : l10n.feedAlertsSemantic,
                      selected: unreadCount > 0,
                      onPressed: () => context.go('/notifications'),
                    ),
                    if (unreadCount > 0)
                      Positioned(
                        top: 6,
                        right: 6,
                        child: AppBadge(
                          label: unreadCount > 99 ? '99+' : '$unreadCount',
                          tone: AppBadgeTone.accent,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
