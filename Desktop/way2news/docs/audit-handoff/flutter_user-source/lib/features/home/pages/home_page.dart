import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/features/auth/presentation/providers/auth_providers.dart';
import '../../../core/features/content/presentation/providers/content_providers.dart';
import '../../../core/network/network_info.dart';
import '../../../core/storage/storage_providers.dart';
import '../../../shared/widgets/widgets.dart';
import '../../../shared/widgets/notifications/breaking_news_banner.dart';

const double _headerBodyHeight = 48.0;

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key, this.initialArticleId});

  final String? initialArticleId;

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  static const _headerAutoHide = Duration(seconds: 3);

  bool _showHeader = false;
  Timer? _headerTimer;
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
        message:
            'Swipe up for the next story. Tap the top handle for controls.',
        duration: const Duration(seconds: 5),
      );
      await preferences.setBool(_gestureCoachKey, true);
    });
  }

  void _toggleHeader() {
    setState(() => _showHeader = !_showHeader);
    _headerTimer?.cancel();
    if (_showHeader) {
      _headerTimer = Timer(_headerAutoHide, () {
        if (mounted) setState(() => _showHeader = false);
      });
    }
  }

  @override
  void dispose() {
    _headerTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authStateProvider);
    final isGuest = !auth.isAuthenticated;
    final topInset = MediaQuery.paddingOf(context).top;
    final isOnline = ref.watch(isOnlineProvider).valueOrNull;

    return Scaffold(
      body: ColoredBox(
        color: Theme.of(context).scaffoldBackgroundColor,
        child: Stack(
          fit: StackFit.expand,
          children: [
            PageTurnFeed(
              initialArticleId: widget.initialArticleId,
              expandedImage: !_showHeader,
            ),

            const BreakingNewsBanner(),

            if (isOnline == false)
              Positioned(
                top: topInset + (_showHeader ? _headerBodyHeight : 44),
                left: AppSpacing.base,
                right: AppSpacing.base,
                child: Semantics(
                  liveRegion: true,
                  label: 'Offline. Showing available stories.',
                  child: Material(
                    color: AppColors.warningLight,
                    borderRadius: AppRadius.card,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.sm,
                      ),
                      child: Text(
                        'Offline — showing available stories',
                        textAlign: TextAlign.center,
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.warningDark,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ),

            // Header drag handle
            Positioned(
              top: topInset,
              left: 0,
              right: 0,
              height: 44,
              child: Semantics(
                button: true,
                label: _showHeader ? 'Hide controls' : 'Show controls',
                child: Material(
                  type: MaterialType.transparency,
                  child: InkWell(
                    onTap: _toggleHeader,
                    child: Align(
                      alignment: Alignment.center,
                      child: AnimatedContainer(
                        duration:
                            AppMotion.duration(context, AppDurations.fast),
                        width: _showHeader ? 0 : 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: AppColors.onSurfaceMutedOf(context)
                              .withValues(alpha: 0.35),
                          borderRadius: BorderRadius.circular(AppRadius.full),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // Top app bar
            AnimatedPositioned(
              duration: AppMotion.duration(context, AppDurations.page),
              curve: Curves.easeOutCubic,
              top: _showHeader ? topInset : topInset - _headerBodyHeight,
              left: 0,
              right: 0,
              height: _headerBodyHeight,
              child: _HomeAppBar(
                isGuest: isGuest,
                onRefresh: () => ref.read(feedProvider.notifier).refresh(),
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
                label: 'Sign in',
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
              Text('Could not load saved stories',
                  style: AppTextStyles.bodyMedium),
              const SizedBox(height: AppSpacing.lg),
              AppButton.primary(
                label: 'Retry',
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
            top: MediaQuery.paddingOf(context).top +
                _headerBodyHeight +
                AppSpacing.xl,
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

class _HomeAppBar extends StatelessWidget {
  const _HomeAppBar({
    required this.isGuest,
    required this.onRefresh,
  });

  final bool isGuest;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surfaceOf(context).withValues(alpha: 0.96),
      elevation: 1,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.xs,
          ),
          child: Row(
            children: [
              // Profile avatar (left) — matches Way2News production top bar
              IconButton(
                icon: Icon(
                  Icons.person_outline_rounded,
                  color: AppColors.onSurfaceOf(context),
                ),
                tooltip: isGuest ? 'Sign in' : 'Profile',
                onPressed: isGuest
                    ? () => context.push('/login')
                    : () => context.go('/profile'),
              ),

              Expanded(
                child: Center(
                  child: Text(
                    'Way2News',
                    style: AppTextStyles.labelLarge.copyWith(
                      color: AppColors.onSurfaceOf(context),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),

              IconButton(
                icon: const Icon(Icons.refresh_rounded),
                tooltip: 'Refresh stories',
                onPressed: onRefresh,
              ),
              IconButton(
                icon: Icon(
                  Icons.add_circle,
                  color: AppColors.brandBlue,
                  size: 28,
                ),
                tooltip: 'Browse more',
                onPressed: () => context.go('/search'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
