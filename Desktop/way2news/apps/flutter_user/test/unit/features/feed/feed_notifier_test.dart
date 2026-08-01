/**
 * Unit tests for FeedNotifier — state transitions, pagination, and error handling.
 *
 * Covers:
 *  ✓ initial state is loading + no error
 *  ✓ load() fetches categories + first page
 *  ✓ loadMore() appends articles, respects hasMore
 *  ✓ loadMore() is a no-op while already loading
 *  ✓ loadMore() stops when hasMore is false
 *  ✓ refresh() resets and re-fetches from cursor=null
 *  ✓ selectCategory() updates slug and resets feed
 *  ✓ Surfaces repository errors as state.error
 *  ✓ Articles are unique across loadMore (no duplicates)
 */
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import 'package:flutter_user/core/features/content/presentation/providers/content_providers.dart';
import 'package:flutter_user/core/features/content/domain/entities/content_entities.dart';
import 'package:flutter_user/shared/models/article_preview.dart';
import 'package:flutter_user/core/error/failures.dart';

import '../../../helpers/fake_content_repository.dart';

({FeedNotifier notifier, ProviderContainer container}) createFeedNotifier(
  FakeContentRepository repo,
  BookmarkedIdsNotifier bookmarks, {
  String? userId,
}) {
  final container = ProviderContainer(
    overrides: [
      feedProvider.overrideWith(
        (ref) => FeedNotifier(ref, repo, bookmarks, Dio(), userId),
      ),
    ],
  );
  return (
    notifier: container.read(feedProvider.notifier),
    container: container
  );
}

void main() {
  // ─── Factories ───────────────────────────────────────────────────────────

  CategoryItem cat({String slug = 'politics'}) => CategoryItem(
      id: 'cat-$slug',
      name: slug[0].toUpperCase() + slug.substring(1),
      slug: slug);

  ArticlePreview article(String id, {String slug = 'politics'}) =>
      ArticlePreview(
        id: id,
        title: 'Article $id',
        categoryName: slug,
        categorySlug: slug,
        publishedAt: DateTime.now(),
      );

  List<ArticlePreview> page(int start, int count, {String slug = 'politics'}) =>
      List.generate(
        count,
        (i) => article('a$start-$i', slug: slug),
      );

  Future<void> waitForFeed(FeedNotifier notifier) async {
    for (var i = 0; i < 50 && notifier.state.isLoading; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
  }

  // ─── Tests ───────────────────────────────────────────────────────────────

  group('FeedNotifier — initial load', () {
    test('initial state has isLoading=true and no error', () {
      final repo = FakeContentRepository(
        categories: [cat()],
        feedPages: [
          [article('a1')]
        ],
      );
      final bookmarks = BookmarkedIdsNotifier(FakeBookmarksRepository());
      final harness = createFeedNotifier(repo, bookmarks);
      addTearDown(harness.container.dispose);
      final notifier = harness.notifier;

      expect(notifier.state.isLoading, isTrue);
      expect(notifier.state.error, isNull);
    });

    test('load() fetches categories and first feed page', () async {
      final repo = FakeContentRepository(
        categories: [cat(), cat(slug: 'sports')],
        feedPages: [
          [article('a1'), article('a2')]
        ],
      );
      final bookmarks = BookmarkedIdsNotifier(FakeBookmarksRepository());
      final harness = createFeedNotifier(repo, bookmarks);
      addTearDown(harness.container.dispose);
      final notifier = harness.notifier;

      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(notifier.state.isLoading, isFalse);
      expect(notifier.state.categories, hasLength(2));
      expect(notifier.state.articles, hasLength(2));
      expect(notifier.state.error, isNull);
    });

    test('load() surfaces repository error as state.error', () async {
      final repo = FakeContentRepository(
        categoriesError: const Failure.server(message: 'Server error'),
        categories: const [],
        feedPages: [],
      );
      final bookmarks = BookmarkedIdsNotifier(FakeBookmarksRepository());
      final harness = createFeedNotifier(repo, bookmarks);
      addTearDown(harness.container.dispose);
      final notifier = harness.notifier;

      await Future<void>.delayed(const Duration(milliseconds: 50));

      expect(notifier.state.isLoading, isFalse);
      expect(notifier.state.error, isNotNull);
      expect(notifier.state.error!.toLowerCase(), contains('server'));
    });
  });

  group('FeedNotifier — pagination', () {
    test('loadMore() appends unique articles and updates nextCursor', () async {
      final page1 = page(1, FeedState.pageSize);
      final page2 = [article('a3')];
      final repo = FakeContentRepository(
        categories: [cat()],
        feedPages: [page1, page2],
      );
      final bookmarks = BookmarkedIdsNotifier(FakeBookmarksRepository());
      final harness = createFeedNotifier(repo, bookmarks);
      addTearDown(harness.container.dispose);
      final notifier = harness.notifier;
      await waitForFeed(notifier);

      await notifier.loadMore();

      expect(notifier.state.articles.map((a) => a.id), contains('a3'));
      expect(notifier.state.isLoadingMore, isFalse);
    });

    test('loadMore() is a no-op while already loading more', () async {
      final repo = FakeContentRepository(
        categories: [cat()],
        feedPages: [
          [article('a1')],
          [article('a2')],
        ],
      );
      final bookmarks = BookmarkedIdsNotifier(FakeBookmarksRepository());
      final harness = createFeedNotifier(repo, bookmarks);
      addTearDown(harness.container.dispose);
      final notifier = harness.notifier;
      await Future<void>.delayed(const Duration(milliseconds: 50));

      // Manually set loadingMore to true to simulate mid-load
      notifier.state = notifier.state.copyWith(isLoadingMore: true);

      await notifier.loadMore();

      expect(repo.feedCallCount, equals(1)); // loadMore did not fire
    });

    test('loadMore() stops when hasMore is false', () async {
      final repo = FakeContentRepository(
        categories: [cat()],
        feedPages: [
          [article('a1')]
        ],
      );
      final bookmarks = BookmarkedIdsNotifier(FakeBookmarksRepository());
      final harness = createFeedNotifier(repo, bookmarks);
      addTearDown(harness.container.dispose);
      final notifier = harness.notifier;
      await Future<void>.delayed(const Duration(milliseconds: 50));

      notifier.state = notifier.state.copyWith(hasMore: false);

      await notifier.loadMore();

      expect(repo.feedCallCount, equals(1));
    });

    test('no duplicate articles across loadMore calls', () async {
      final repo = FakeContentRepository(
        categories: [cat()],
        feedPages: [
          [article('a1'), article('a2')],
          [article('a3'), article('a4')],
        ],
      );
      final bookmarks = BookmarkedIdsNotifier(FakeBookmarksRepository());
      final harness = createFeedNotifier(repo, bookmarks);
      addTearDown(harness.container.dispose);
      final notifier = harness.notifier;
      await Future<void>.delayed(const Duration(milliseconds: 50));

      await notifier.loadMore();

      final ids = notifier.state.articles.map((a) => a.id).toList();
      expect(ids.toSet(), hasLength(ids.length)); // all unique
    });
  });

  group('FeedNotifier — refresh', () {
    test('refresh() resets cursor and re-fetches first page', () async {
      final repo = FakeContentRepository(
        categories: [cat()],
        feedPages: [
          [article('a1')],
          [article('a1'), article('a2')], // first page on refresh
        ],
      );
      final bookmarks = BookmarkedIdsNotifier(FakeBookmarksRepository());
      final harness = createFeedNotifier(repo, bookmarks);
      addTearDown(harness.container.dispose);
      final notifier = harness.notifier;
      await Future<void>.delayed(const Duration(milliseconds: 50));

      notifier.state = notifier.state.copyWith(nextCursor: 'page1');

      await notifier.refresh();

      expect(
        DateTime.tryParse(notifier.state.nextCursor ?? ''),
        isNotNull,
      );
      expect(notifier.state.isRefreshing, isFalse);
    });
  });

  group('FeedNotifier — reaction persistence', () {
    test('toggleReaction(like) persists to backend and updates state',
        () async {
      final repo = FakeContentRepository(
        categories: [cat()],
        feedPages: [
          [article('a1')]
        ],
      );
      final bookmarks = BookmarkedIdsNotifier(FakeBookmarksRepository());
      final harness = createFeedNotifier(repo, bookmarks);
      addTearDown(harness.container.dispose);
      final notifier = harness.notifier;
      await waitForFeed(notifier);

      await notifier.toggleReaction('a1', true);

      // The like was actually sent to the backend — not just held in memory.
      expect(repo.likedArticleIds, equals(['a1']));
      final liked = notifier.state.articles.firstWhere((a) => a.id == 'a1');
      expect(liked.isLiked, isTrue);
      expect(liked.likeCount, equals(1));
    });

    test('toggleReaction(unlike) calls unlike endpoint', () async {
      final repo = FakeContentRepository(
        categories: [cat()],
        feedPages: [
          [article('a1')]
        ],
      );
      final bookmarks = BookmarkedIdsNotifier(FakeBookmarksRepository());
      final harness = createFeedNotifier(repo, bookmarks);
      addTearDown(harness.container.dispose);
      final notifier = harness.notifier;
      await waitForFeed(notifier);

      await notifier.toggleReaction('a1', true);
      await notifier.toggleReaction('a1', false);

      expect(repo.unlikedArticleIds, equals(['a1']));
      final unliked = notifier.state.articles.firstWhere((a) => a.id == 'a1');
      expect(unliked.isLiked, isFalse);
      expect(unliked.likeCount, equals(0));
    });

    test('toggleReaction rolls back optimistic like when backend fails',
        () async {
      final repo = FakeContentRepository(
        categories: [cat()],
        feedPages: [
          [article('a1')]
        ],
        likeArticleError: const Failure.network(message: 'offline'),
      );
      final bookmarks = BookmarkedIdsNotifier(FakeBookmarksRepository());
      final harness = createFeedNotifier(repo, bookmarks);
      addTearDown(harness.container.dispose);
      final notifier = harness.notifier;
      await waitForFeed(notifier);

      await notifier.toggleReaction('a1', true);

      // Backend rejected the like — UI must not keep a like the server refused.
      final rolledBack =
          notifier.state.articles.firstWhere((a) => a.id == 'a1');
      expect(rolledBack.isLiked, isFalse);
      expect(rolledBack.likeCount, equals(0));
    });

    test('toggleReaction is a no-op when already in requested state', () async {
      final repo = FakeContentRepository(
        categories: [cat()],
        feedPages: [
          [article('a1')]
        ],
      );
      final bookmarks = BookmarkedIdsNotifier(FakeBookmarksRepository());
      final harness = createFeedNotifier(repo, bookmarks);
      addTearDown(harness.container.dispose);
      final notifier = harness.notifier;
      await waitForFeed(notifier);

      // a1 starts unliked; toggling to unliked again must not call the backend.
      await notifier.toggleReaction('a1', false);

      expect(repo.likedArticleIds, isEmpty);
      expect(repo.unlikedArticleIds, isEmpty);
    });
  });

  group('FeedNotifier — category selection', () {
    test('selectCategory() updates slug and resets articles', () async {
      final repo = FakeContentRepository(
        categories: [cat(), cat(slug: 'sports')],
        feedPages: [
          page(1, FeedState.pageSize),
          [article('s1', slug: 'sports')],
        ],
      );
      final bookmarks = BookmarkedIdsNotifier(FakeBookmarksRepository());
      final harness = createFeedNotifier(repo, bookmarks);
      addTearDown(harness.container.dispose);
      final notifier = harness.notifier;
      await waitForFeed(notifier);

      await notifier.selectCategory('sports');

      expect(notifier.state.selectedCategorySlug, equals('sports'));
      expect(notifier.state.articles.first.id, equals('s1'));
    });
  });

  group('FeedNotifier — hide story', () {
    test('hideStory removes article from feed and persists to backend',
        () async {
      final repo = FakeContentRepository(
        categories: [cat()],
        feedPages: [
          [article('a1'), article('a2')]
        ],
      );
      final bookmarks = BookmarkedIdsNotifier(FakeBookmarksRepository());
      final harness = createFeedNotifier(repo, bookmarks);
      addTearDown(harness.container.dispose);
      final notifier = harness.notifier;
      await waitForFeed(notifier);

      await notifier.hideStory('a1');

      expect(repo.hiddenArticleIds, equals(['a1']));
      expect(notifier.state.articles.any((a) => a.id == 'a1'), isFalse);
      expect(notifier.state.articles.any((a) => a.id == 'a2'), isTrue);
    });

    test('hideStory rolls back when backend fails', () async {
      final repo = FakeContentRepository(
        categories: [cat()],
        feedPages: [
          [article('a1'), article('a2')]
        ],
        hideArticleError: const Failure.network(message: 'offline'),
      );
      final bookmarks = BookmarkedIdsNotifier(FakeBookmarksRepository());
      final harness = createFeedNotifier(repo, bookmarks);
      addTearDown(harness.container.dispose);
      final notifier = harness.notifier;
      await waitForFeed(notifier);

      await notifier.hideStory('a1');

      // Backend rejected the hide — article must be restored.
      expect(notifier.state.articles.any((a) => a.id == 'a1'), isTrue);
    });

    test('unhideStory restores article at original index', () async {
      final repo = FakeContentRepository(
        categories: [cat()],
        feedPages: [
          [article('a1'), article('a2'), article('a3')]
        ],
      );
      final bookmarks = BookmarkedIdsNotifier(FakeBookmarksRepository());
      final harness = createFeedNotifier(repo, bookmarks);
      addTearDown(harness.container.dispose);
      final notifier = harness.notifier;
      await waitForFeed(notifier);

      final originalArticle = notifier.state.articles.first; // a1 at index 0
      await notifier.hideStory('a1');
      expect(notifier.state.articles.any((a) => a.id == 'a1'), isFalse);

      await notifier.unhideStory(originalArticle, 0);

      expect(repo.unhiddenArticleIds, equals(['a1']));
      expect(notifier.state.articles.first.id, equals('a1'));
    });

    test('unhideStory is a no-op when article already in feed (race guard)',
        () async {
      final repo = FakeContentRepository(
        categories: [cat()],
        feedPages: [
          [article('a1')]
        ],
      );
      final bookmarks = BookmarkedIdsNotifier(FakeBookmarksRepository());
      final harness = createFeedNotifier(repo, bookmarks);
      addTearDown(harness.container.dispose);
      final notifier = harness.notifier;
      await waitForFeed(notifier);

      final originalArticle = notifier.state.articles.first;
      // Do NOT call hideStory first — article is still in feed.
      await notifier.unhideStory(originalArticle, 0);

      // Backend must not be called, state must be unchanged.
      expect(repo.unhiddenArticleIds, isEmpty);
      expect(notifier.state.articles.length, equals(1));
    });
  });
}
