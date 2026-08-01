import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/design_system/design_system.dart';
import '../../../core/error/failures.dart';
import '../../../core/features/content/domain/entities/content_entities.dart';
import '../../../core/features/content/domain/repositories/content_repository.dart';
import '../../../core/features/content/presentation/providers/content_providers.dart';
import '../../../core/network/network_info.dart';
import '../../../shared/widgets/widgets.dart';

enum SavedStoriesViewState {
  loading,
  syncing,
  results,
  empty,
  offline,
  missingContent,
  error,
}

class BookmarksPage extends ConsumerStatefulWidget {
  const BookmarksPage({super.key});

  @override
  ConsumerState<BookmarksPage> createState() => _BookmarksPageState();
}

class _BookmarksPageState extends ConsumerState<BookmarksPage> {
  SavedStoriesViewState _viewState = SavedStoriesViewState.loading;
  List<_SavedStory> _stories = const [];
  int _offlineIdOnlyCount = 0;
  int _missingCount = 0;
  int _failedCount = 0;

  @override
  void initState() {
    super.initState();
    _loadSavedStories();
  }

  Future<void> _loadSavedStories() async {
    final hadStories = _stories.isNotEmpty;
    setState(() {
      _viewState = hadStories
          ? SavedStoriesViewState.syncing
          : SavedStoriesViewState.loading;
      _offlineIdOnlyCount = 0;
      _missingCount = 0;
      _failedCount = 0;
    });

    final ids = ref.read(bookmarkedIdsProvider).toList();
    if (ids.isEmpty) {
      if (!mounted) return;
      setState(() {
        _stories = const [];
        _viewState = SavedStoriesViewState.empty;
      });
      return;
    }

    final content = ref.read(contentRepositoryProvider);
    final bookmarks = ref.read(bookmarkedIdsProvider.notifier);
    final online = await ref.read(networkInfoProvider).isConnected;
    final stories = <_SavedStory>[];
    var offlineIdOnly = 0;
    var missing = 0;
    var failed = 0;

    // Hydrate every saved id concurrently rather than one after another.
    // Sequentially, this screen's wall time was the *sum* of every request's
    // latency — and each one is allowed the full transport timeout, so a
    // stalled API turned a list of saved stories into an unbounded spinner
    // that grew with how much the user had saved. Concurrently the wait is
    // bounded by the slowest single request instead. `Future.wait` preserves
    // input order, so the saved list keeps its ordering.
    final outcomes = await Future.wait(
      ids.map((id) => _hydrateSavedStory(id, content, bookmarks, online)),
    );

    for (final outcome in outcomes) {
      final story = outcome.story;
      if (story != null) {
        stories.add(story);
        continue;
      }
      switch (outcome.problem!) {
        case _SavedStoryProblem.needsConnection:
          offlineIdOnly++;
        case _SavedStoryProblem.missing:
          missing++;
        case _SavedStoryProblem.failed:
          failed++;
      }
    }

    if (!mounted) return;
    setState(() {
      _stories = stories;
      _offlineIdOnlyCount = offlineIdOnly;
      _missingCount = missing;
      _failedCount = failed;
      _viewState = _resolveViewState(
        hasStories: stories.isNotEmpty,
        offlineIdOnlyCount: offlineIdOnly,
        missingCount: missing,
        failedCount: failed,
      );
    });
  }

  /// Resolves one saved id to either a displayable story or the reason it
  /// could not be shown. Behaviour per id is unchanged from the original
  /// sequential loop — only the scheduling is.
  Future<_SavedStoryOutcome> _hydrateSavedStory(
    String id,
    ContentRepository content,
    BookmarkedIdsNotifier bookmarks,
    bool online,
  ) async {
    final cached = await bookmarks.getCachedArticle(id);

    if (!online) {
      // Never attempt the network while offline — a cached copy is used
      // directly and immediately; an uncached (legacy or never-hydrated)
      // id is surfaced as "needs a connection", never fabricated content.
      if (cached != null) {
        return _SavedStoryOutcome.story(
          _SavedStory(article: _detailToPreview(cached), hasOfflineCopy: true),
        );
      }
      return _SavedStoryOutcome.problem(_SavedStoryProblem.needsConnection);
    }

    // Online: prefer fresh content. A cached copy is the fallback on
    // failure, and on success it's what gets (re-)cached — this is the
    // same path whether `id` is a fresh hydration of a legacy ID-only
    // bookmark or a refresh of an already-fully-cached one.
    final result = await content.getArticleById(id);
    return result.fold(
      (failure) async {
        if (cached != null) {
          return _SavedStoryOutcome.story(
            _SavedStory(
              article: _detailToPreview(cached),
              hasOfflineCopy: true,
            ),
          );
        }
        if (failure is NotFoundFailure) {
          return _SavedStoryOutcome.problem(_SavedStoryProblem.missing);
        }
        if (failure is NetworkFailure) {
          return _SavedStoryOutcome.problem(
            _SavedStoryProblem.needsConnection,
          );
        }
        return _SavedStoryOutcome.problem(_SavedStoryProblem.failed);
      },
      (detail) async {
        await bookmarks.refreshCache(detail);
        return _SavedStoryOutcome.story(
          _SavedStory(article: _detailToPreview(detail), hasOfflineCopy: true),
        );
      },
    );
  }

  SavedStoriesViewState _resolveViewState({
    required bool hasStories,
    required int offlineIdOnlyCount,
    required int missingCount,
    required int failedCount,
  }) {
    if (hasStories) return SavedStoriesViewState.results;
    if (offlineIdOnlyCount > 0) return SavedStoriesViewState.offline;
    if (missingCount > 0) return SavedStoriesViewState.missingContent;
    if (failedCount > 0) return SavedStoriesViewState.error;
    return SavedStoriesViewState.empty;
  }

  void _handleArticleTap(ArticlePreview article) {
    context.push('/article/${Uri.encodeComponent(article.id)}');
  }

  Future<void> _removeWithUndo(_SavedStory story) async {
    final index =
        _stories.indexWhere((item) => item.article.id == story.article.id);
    if (index < 0) return;
    await ref.read(bookmarkedIdsProvider.notifier).toggle(story.article.id);
    if (!mounted) return;
    setState(() {
      _stories = [
        for (final item in _stories)
          if (item.article.id != story.article.id) item,
      ];
      if (_stories.isEmpty &&
          _offlineIdOnlyCount == 0 &&
          _missingCount == 0 &&
          _failedCount == 0) {
        _viewState = SavedStoriesViewState.empty;
      }
    });
    AppSnackbar.show(
      context,
      message: 'Removed from Saved',
      actionLabel: 'Undo',
      onAction: () async {
        // Pass the in-memory preview back through so undo restores the full
        // offline copy immediately, without needing a network round trip —
        // the original cached row was already deleted when this was removed.
        await ref
            .read(bookmarkedIdsProvider.notifier)
            .toggle(story.article.id, preview: story.article);
        if (!mounted) return;
        setState(() {
          final insertAt = index.clamp(0, _stories.length);
          _stories = [..._stories]..insert(insertAt, story);
          _viewState = SavedStoriesViewState.results;
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<Set<String>>(bookmarkedIdsProvider, (_, __) {
      _loadSavedStories();
    });
    return Scaffold(
      appBar: const AppShellAppBar(title: 'Saved Stories'),
      body: _buildContent(context),
    );
  }

  Widget _buildContent(BuildContext context) {
    return switch (_viewState) {
      SavedStoriesViewState.loading => const AppLoadingView(
          message: 'Loading saved stories',
        ),
      SavedStoriesViewState.empty => AppEmptyState(
          title: 'No saved stories',
          message:
              'Save stories to build a reading list. Offline reading appears only for stories with a cached copy.',
          icon: AppIcons.bookmarks,
          actionLabel: 'Browse news',
          onAction: () => context.go('/home'),
        ),
      SavedStoriesViewState.offline => AppNetworkErrorView(
          onRetry: _loadSavedStories,
        ),
      SavedStoriesViewState.missingContent => AppEmptyState(
          title: 'Saved stories unavailable',
          message:
              'Some saved stories may have expired or been removed. They are no longer available from the current content source.',
          icon: Icons.event_busy_outlined,
          actionLabel: 'Refresh',
          onAction: _loadSavedStories,
        ),
      SavedStoriesViewState.error => AppErrorView(
          title: 'Saved stories unavailable',
          message: 'We could not load saved stories. Please try again.',
          onRetry: _loadSavedStories,
        ),
      SavedStoriesViewState.syncing ||
      SavedStoriesViewState.results =>
        _SavedStoriesList(
          stories: _stories,
          isSyncing: _viewState == SavedStoriesViewState.syncing,
          offlineIdOnlyCount: _offlineIdOnlyCount,
          missingCount: _missingCount,
          failedCount: _failedCount,
          onRefresh: _loadSavedStories,
          onTap: _handleArticleTap,
          onRemove: _removeWithUndo,
        ),
    };
  }
}

class _SavedStoriesList extends StatelessWidget {
  const _SavedStoriesList({
    required this.stories,
    required this.isSyncing,
    required this.offlineIdOnlyCount,
    required this.missingCount,
    required this.failedCount,
    required this.onRefresh,
    required this.onTap,
    required this.onRemove,
  });

  final List<_SavedStory> stories;
  final bool isSyncing;
  final int offlineIdOnlyCount;
  final int missingCount;
  final int failedCount;
  final Future<void> Function() onRefresh;
  final ValueChanged<ArticlePreview> onTap;
  final ValueChanged<_SavedStory> onRemove;

  @override
  Widget build(BuildContext context) {
    final rows = <Object>[
      _SavedSummary(stories.length),
      if (isSyncing) const _SyncNotice(),
      if (offlineIdOnlyCount > 0)
        _StateNotice.offlineIdOnly(offlineIdOnlyCount),
      if (missingCount > 0) _StateNotice.missing(missingCount),
      if (failedCount > 0) _StateNotice.error(failedCount),
      ...stories,
    ];

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView.separated(
        padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
        itemCount: rows.length,
        separatorBuilder: (_, index) => rows[index + 1] is _SavedStory
            ? const Divider(height: 1)
            : const SizedBox.shrink(),
        itemBuilder: (context, index) {
          final row = rows[index];
          if (row is _SavedSummary) {
            return _SavedSummaryView(count: row.count);
          }
          if (row is _SyncNotice) {
            return const AppLoadingView(
              message: 'Syncing saved stories',
              variant: AppFeedbackVariant.compact,
            );
          }
          if (row is _StateNotice) {
            return _SavedStateBanner(notice: row, onRetry: onRefresh);
          }
          final story = row as _SavedStory;
          return _SavedStoryCard(
            story: story,
            onTap: () => onTap(story.article),
            onRemove: () => onRemove(story),
          );
        },
      ),
    );
  }
}

class _SavedSummary {
  const _SavedSummary(this.count);
  final int count;
}

class _SyncNotice {
  const _SyncNotice();
}

class _SavedSummaryView extends StatelessWidget {
  const _SavedSummaryView({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.base,
        AppSpacing.base,
        AppSpacing.base,
        AppSpacing.sm,
      ),
      child: Semantics(
        label:
            '$count saved ${count == 1 ? 'story' : 'stories'}. Offline availability is shown per story.',
        child: Text(
          '$count saved ${count == 1 ? 'story' : 'stories'}',
          style: AppTextStyles.bodySmall.copyWith(
            color: AppColors.onSurfaceMutedOf(context),
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _SavedStateBanner extends StatelessWidget {
  const _SavedStateBanner({required this.notice, required this.onRetry});

  final _StateNotice notice;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.base,
        AppSpacing.sm,
        AppSpacing.base,
        AppSpacing.sm,
      ),
      child: AppBanner(
        message: '${notice.title}. ${notice.message}',
        semanticLabel: '${notice.title}. ${notice.message}',
        tone: notice.tone,
        actionLabel: notice.canRetry ? 'Retry' : null,
        onAction: notice.canRetry ? () => onRetry() : null,
      ),
    );
  }
}

class _SavedStoryCard extends StatelessWidget {
  const _SavedStoryCard({
    required this.story,
    required this.onTap,
    required this.onRemove,
  });

  final _SavedStory story;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final article = story.article;
    return Semantics(
      button: true,
      label: [
        'Saved story',
        article.title,
        if (story.hasOfflineCopy) 'Offline copy available',
      ].join('. '),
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
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.xs,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          _MetadataChip(
                            icon: AppIcons.bookmarksActive,
                            label: 'Saved',
                          ),
                          if (story.hasOfflineCopy)
                            const _MetadataChip(
                              icon: Icons.download_done_rounded,
                              label: 'Offline copy available',
                            )
                          else
                            const _MetadataChip(
                              icon: Icons.cloud_queue_rounded,
                              label: 'Needs connection for full story',
                            ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        article.title,
                        style: AppTextStyles.titleMedium.copyWith(
                          color: AppColors.onSurfaceOf(context),
                          fontWeight: FontWeight.w800,
                          height: 1.28,
                        ),
                      ),
                      if (_hasText(article.excerpt)) ...[
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          article.excerpt!.trim(),
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: AppColors.onSurfaceSecondaryOf(context),
                            height: 1.4,
                          ),
                        ),
                      ],
                      const SizedBox(height: AppSpacing.sm),
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.xs,
                        children: [
                          _MetadataChip(
                            icon: Icons.topic_outlined,
                            label: article.categoryName,
                          ),
                          if (_hasText(article.locationName))
                            _MetadataChip(
                              icon: Icons.place_outlined,
                              label: article.locationName!.trim(),
                            ),
                          if (article.publishedAt != null)
                            _MetadataChip(
                              icon: Icons.schedule_rounded,
                              label: DateFormat.yMMMd()
                                  .format(article.publishedAt!),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                IconButton(
                  onPressed: onRemove,
                  tooltip: 'Remove from Saved',
                  icon: const Icon(Icons.bookmark_remove_outlined),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MetadataChip extends StatelessWidget {
  const _MetadataChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final width =
        (MediaQuery.sizeOf(context).width - 120).clamp(140.0, 240.0).toDouble();
    return SizedBox(
      width: width,
      child: Row(
        children: [
          Icon(icon, size: 14, color: AppColors.onSurfaceMutedOf(context)),
          const SizedBox(width: AppSpacing.xxs),
          Expanded(
            child: Text(
              label,
              style: AppTextStyles.caption.copyWith(
                color: AppColors.onSurfaceMutedOf(context),
                height: 1.25,
              ),
              softWrap: true,
            ),
          ),
        ],
      ),
    );
  }
}

class _SavedStory {
  const _SavedStory({
    required this.article,
    required this.hasOfflineCopy,
  });

  final ArticlePreview article;
  final bool hasOfflineCopy;
}

/// Why a saved id could not be turned into a readable story.
enum _SavedStoryProblem { needsConnection, missing, failed }

/// Result of hydrating one saved id: either a story to show, or the reason
/// it is absent. Exactly one of the two is non-null.
class _SavedStoryOutcome {
  const _SavedStoryOutcome._(this.story, this.problem);

  const _SavedStoryOutcome.story(_SavedStory value) : this._(value, null);

  const _SavedStoryOutcome.problem(_SavedStoryProblem value)
      : this._(null, value);

  final _SavedStory? story;
  final _SavedStoryProblem? problem;
}

class _StateNotice {
  const _StateNotice({
    required this.title,
    required this.message,
    required this.tone,
    this.canRetry = false,
  });

  factory _StateNotice.offlineIdOnly(int count) => _StateNotice(
        title:
            '$count saved ${count == 1 ? 'story' : 'stories'} need a connection',
        message:
            'Only saved metadata exists on this device. Full story content has not been cached.',
        tone: AppBannerTone.offline,
        canRetry: true,
      );

  factory _StateNotice.missing(int count) => _StateNotice(
        title:
            '$count saved ${count == 1 ? 'story is' : 'stories are'} unavailable',
        message:
            'The content source did not return these stories. They may have expired or been removed.',
        tone: AppBannerTone.information,
        canRetry: true,
      );

  factory _StateNotice.error(int count) => _StateNotice(
        title:
            '$count saved ${count == 1 ? 'story' : 'stories'} could not load',
        message: 'Try again to refresh saved story details.',
        tone: AppBannerTone.error,
        canRetry: true,
      );

  final String title;
  final String message;
  final AppBannerTone tone;
  final bool canRetry;
}

ArticlePreview _detailToPreview(ArticleDetail detail) {
  return ArticlePreview(
    id: detail.id,
    title: detail.title,
    excerpt: detail.excerpt,
    content: detail.content,
    imageUrl: detail.imageUrl,
    categoryName: detail.categoryName,
    categorySlug: detail.categorySlug,
    locationName: detail.regionName,
    publishedAt: detail.publishedAt,
    authorName: detail.authorName,
    isBreaking: detail.isBreaking,
    isFeatured: detail.isFeatured,
    isBookmarked: true,
    aiSummary: detail.aiSummary,
  );
}

bool _hasText(String? value) => value != null && value.trim().isNotEmpty;
