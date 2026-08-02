import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/features/content/presentation/providers/content_providers.dart';
import '../../../core/storage/storage_providers.dart';
import '../../../l10n/app_localizations.dart';
import '../../models/article_preview.dart';
import '../article/why_this_story_sheet.dart';
import 'feed_skeleton.dart';
import 'feed_state_view.dart';
import 'full_story_page.dart';
import 'page_turn_transformer.dart';
import 'story_action_sheet.dart';

/// Vertical page-turn reader — full stories in-feed, no detail drill-down.
class PageTurnFeed extends ConsumerStatefulWidget {
  const PageTurnFeed({
    super.key,
    this.initialArticleId,
    this.expandedImage = false,
  });

  final String? initialArticleId;
  final bool expandedImage;

  @override
  ConsumerState<PageTurnFeed> createState() => _PageTurnFeedState();
}

class _PageTurnFeedState extends ConsumerState<PageTurnFeed> {
  late final PageController _pageController;
  bool _jumpedToInitial = false;
  bool _restoredPosition = false;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant PageTurnFeed oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialArticleId != widget.initialArticleId) {
      _jumpedToInitial = false;
    }
  }

  void _maybeJumpToInitial(List<ArticlePreview> articles) {
    final targetId = widget.initialArticleId;
    if (_jumpedToInitial || targetId == null || articles.isEmpty) return;

    final index = articles.indexWhere((a) => a.id == targetId);
    if (index < 0) return;

    _jumpedToInitial = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_pageController.hasClients) return;
      _pageController.jumpToPage(index);
    });
  }

  /// Restores the reader to the page it was left on last session. Skipped when
  /// a deep-linked [initialArticleId] is present (that intent wins) and only
  /// runs once. Clamps to the available range so a shorter feed never overflows.
  void _maybeRestorePosition(List<ArticlePreview> articles) {
    if (_restoredPosition || widget.initialArticleId != null) return;
    if (articles.isEmpty) return;

    _restoredPosition = true;
    final saved = ref.read(preferencesStorageProvider).feedResumeIndex;
    if (saved <= 0) return;
    final target = saved.clamp(0, articles.length - 1);
    if (target == 0) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_pageController.hasClients) return;
      _pageController.jumpToPage(target);
    });
  }

  void _onPageChanged(int index, FeedNotifier notifier) {
    notifier.prefetchAround(index);
    unawaited(
      ref.read(preferencesStorageProvider).setFeedResumeIndex(index),
    );

    final feed = ref.read(feedProvider);
    if (index >= 0 && index < feed.articles.length) {
      final article = feed.articles[index];
      _announce(
        '${article.title}. Story ${index + 1} of ${feed.articles.length}',
      );
    }
    if (index >= feed.articles.length - 2) {
      notifier.loadMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    final feed = ref.watch(feedProvider);
    final notifier = ref.read(feedProvider.notifier);

    if (feed.isLoading && feed.articles.isEmpty) {
      return const FeedSkeleton();
    }

    if (feed.articles.isEmpty) {
      return FeedStateView(
        feed: feed,
        onRetry: notifier.load,
        onRefresh: notifier.refresh,
      );
    }

    _maybeJumpToInitial(feed.articles);
    _maybeRestorePosition(feed.articles);

    return SizedBox.expand(
      child: Column(
        children: [
          FeedStateView(
            feed: feed,
            onRetry: notifier.refresh,
            onRefresh: notifier.refresh,
          ),
          Expanded(
            child: Stack(
              children: [
                PageView.builder(
                  controller: _pageController,
                  scrollDirection: Axis.vertical,
                  physics: const StoryPageScrollPhysics(),
                  allowImplicitScrolling: true,
                  clipBehavior: Clip.hardEdge,
                  itemCount: feed.articles.length,
                  onPageChanged: (index) => _onPageChanged(index, notifier),
                  itemBuilder: (context, index) {
                    final article = feed.articles[index];
                    final body = ref.watch(feedStoryBodyProvider(article.id));
                    final bookmarked = ref.watch(
                      bookmarkedIdsProvider.select(
                        (ids) => ids.contains(article.id),
                      ),
                    );

                    return PageTurnTransformer(
                      controller: _pageController,
                      index: index,
                      child: FullStoryPage(
                        article: article.copyWith(isBookmarked: bookmarked),
                        body: body.valueOrNull,
                        isLoadingBody: body.isLoading &&
                            (article.content?.isEmpty ?? true),
                        pageLabel: '${index + 1} / ${feed.articles.length}',
                        pageIndex: index,
                        pageCount: feed.articles.length,
                        expandedImage: widget.expandedImage,
                        onBookmarkToggle: (nextValue) => _toggleBookmark(
                          article,
                          nextValue,
                        ),
                        onReactToggle: (nextValue) => _toggleReaction(
                          article,
                          nextValue,
                        ),
                        onShareTap: () => _shareArticle(article),
                        onReadMoreTap: () => context.push(
                          '/article/${Uri.encodeComponent(article.id)}',
                        ),
                        onActionSheetTap: () => _showActionSheet(
                          article,
                          index,
                        ),
                      ),
                    );
                  },
                ),
                if (feed.isLoadingMore)
                  const Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: LinearProgressIndicator(),
                  ),
                if (feed.isRefreshing)
                  const Positioned(
                    left: 0,
                    right: 0,
                    top: 0,
                    child: LinearProgressIndicator(),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _shareArticle(ArticlePreview article) async {
    final url = ApiConstants.articleShareUrl(article.id);
    try {
      await Share.share(
        '${article.title}\n\n$url',
        subject: article.title,
      );
      unawaited(
          ref.read(contentRepositoryProvider).recordArticleShare(article.id));
    } catch (_) {
      if (!mounted) return;
      AppSnackbar.error(context, AppLocalizations.of(context)!.feedShareFailed);
    }
  }

  Future<void> _toggleBookmark(ArticlePreview article, bool nextValue) async {
    try {
      // Passing the preview already in memory lets a save cache full offline
      // content immediately, without waiting on a network round trip.
      await ref
          .read(bookmarkedIdsProvider.notifier)
          .toggle(article.id, preview: article);
      if (!mounted) return;
      final l10n = AppLocalizations.of(context)!;
      final msg = nextValue ? l10n.feedStorySaved : l10n.feedStoryRemoved;
      AppSnackbar.show(
        context,
        message: msg,
        type: AppSnackbarType.success,
      );
      _announce(msg);
    } catch (_) {
      if (!mounted) return;
      AppSnackbar.error(context, AppLocalizations.of(context)!.feedSaveError);
    }
  }

  void _toggleReaction(ArticlePreview article, bool nextValue) {
    // Persisted to the backend inside the notifier (with optimistic update and
    // rollback on failure); the announcement reflects the optimistic state.
    unawaited(
      ref.read(feedProvider.notifier).toggleReaction(article.id, nextValue),
    );
    final l10n = AppLocalizations.of(context)!;
    _announce(nextValue ? l10n.feedReactionAdded : l10n.feedReactionRemoved);
  }

  void _announce(String message) {
    SemanticsService.sendAnnouncement(
      View.of(context),
      message,
      Directionality.of(context),
    );
  }

  Future<void> _showActionSheet(ArticlePreview article, int index) async {
    final bookmarked = ref.read(bookmarkedIdsProvider).contains(article.id);

    await StoryActionSheet.show(
      context: context,
      isBookmarked: bookmarked,
      onBookmark: () => _toggleBookmark(article, !bookmarked),
      onWhyThisStory: () => WhyThisStorySheet.show(
        context: context,
        ref: ref,
        reason: article.feedReason,
        articleId: article.id,
        categorySlug: article.categorySlug,
      ),
      onHide: () => _hideStory(article, index),
    );
  }

  Future<void> _hideStory(ArticlePreview article, int index) async {
    final l10n = AppLocalizations.of(context)!;
    final notifier = ref.read(feedProvider.notifier);

    await notifier.hideStory(article.id);
    if (!mounted) return;

    _announce(l10n.feedStoryHidden);

    AppSnackbar.show(
      context,
      message: l10n.feedStoryHidden,
      type: AppSnackbarType.success,
      actionLabel: l10n.bookmarksUndoAction,
      onAction: () => unawaited(notifier.unhideStory(article, index)),
    );
  }
}
