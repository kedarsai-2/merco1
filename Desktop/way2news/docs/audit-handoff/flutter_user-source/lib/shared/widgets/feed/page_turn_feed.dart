import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/features/content/presentation/providers/content_providers.dart';
import '../../models/article_preview.dart';
import '../feedback/empty_state.dart';
import '../feedback/error_widget.dart';
import '../feedback/loading_widgets.dart';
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

  void _onPageChanged(int index, FeedNotifier notifier) {
    notifier.prefetchAround(index);

    final feed = ref.read(feedProvider);
    if (index >= feed.articles.length - 2) {
      notifier.loadMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    final feed = ref.watch(feedProvider);
    final notifier = ref.read(feedProvider.notifier);

    if (feed.isLoading && feed.articles.isEmpty) {
      return const AppLoadingView(showSkeleton: true);
    }

    if (feed.error != null && feed.articles.isEmpty) {
      return AppErrorView(
        message: feed.error!,
        onRetry: notifier.load,
      );
    }

    if (feed.articles.isEmpty) {
      return AppEmptyStates.feed(onRefresh: notifier.refresh);
    }

    _maybeJumpToInitial(feed.articles);

    return SizedBox.expand(
      child: Column(
        children: [
          if (feed.error != null)
            AppErrorBanner(
              message: feed.error!,
              onRetry: notifier.refresh,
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
                        onBookmarkToggle: (_) => ref
                            .read(bookmarkedIdsProvider.notifier)
                            .toggle(article.id),
                        onCommentTap: () =>
                            context.push('/comments/${article.id}'),
                        onShareTap: () => _shareArticle(article),
                        onMoreTap: () => StoryActionSheet.show(
                          context: context,
                          isBookmarked: bookmarked,
                          onBookmark: () {
                            ref
                                .read(bookmarkedIdsProvider.notifier)
                                .toggle(article.id);
                            AppSnackbar.show(
                              context,
                              message: bookmarked
                                  ? 'Bookmark removed'
                                  : 'Bookmarked',
                              type: AppSnackbarType.success,
                            );
                          },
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

  Future<void> _shareArticle(ArticlePreview article) {
    final url =
        'https://way2news.com/article/${Uri.encodeComponent(article.id)}';
    return Share.share(
      '${article.title}\n\n$url',
      subject: article.title,
    ).then((_) {});
  }
}
