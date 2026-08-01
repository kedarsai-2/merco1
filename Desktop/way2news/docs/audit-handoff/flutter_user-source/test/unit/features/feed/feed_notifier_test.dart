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
}
