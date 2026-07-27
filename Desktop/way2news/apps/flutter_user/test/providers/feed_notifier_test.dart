import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import 'package:flutter_user/core/error/failures.dart';
import 'package:flutter_user/core/features/content/domain/entities/content_entities.dart';
import 'package:flutter_user/core/features/content/presentation/providers/content_providers.dart';
import 'package:flutter_user/shared/models/article_preview.dart';

import '../helpers/fake_content_repository.dart';

ProviderContainer _container(
  FakeContentRepository repo,
  BookmarkedIdsNotifier bookmarks,
) {
  return ProviderContainer(
    overrides: [
      feedProvider.overrideWith(
        (ref) => FeedNotifier(ref, repo, bookmarks, Dio(), null),
      ),
    ],
  );
}

void main() {
  group('FeedNotifier', () {
    test('loads categories and first feed page', () async {
      final repo = FakeContentRepository(
        categories: const [
          CategoryItem(id: '1', name: 'Politics', slug: 'politics')
        ],
        feedPages: [page(0, 20)],
        breakingHeadline: 'Breaking update',
      );
      final bookmarks = BookmarkedIdsNotifier(FakeBookmarksRepository());
      final container = _container(repo, bookmarks);
      addTearDown(container.dispose);
      final notifier = container.read(feedProvider.notifier);

      await Future<void>.delayed(const Duration(milliseconds: 10));

      expect(notifier.state.isLoading, isFalse);
      expect(notifier.state.categories, hasLength(1));
      expect(notifier.state.articles, hasLength(20));
      expect(notifier.state.hasMore, isTrue);
      expect(notifier.state.breakingHeadline, 'Breaking update');
    });

    test('appends unique articles on loadMore', () async {
      final repo = FakeContentRepository(
        categories: const [
          CategoryItem(id: '1', name: 'Politics', slug: 'politics')
        ],
        feedPages: [page(0, 20), page(20, 20)],
      );
      final bookmarks = BookmarkedIdsNotifier(FakeBookmarksRepository());
      final container = _container(repo, bookmarks);
      addTearDown(container.dispose);
      final notifier = container.read(feedProvider.notifier);
      await Future<void>.delayed(const Duration(milliseconds: 10));

      await notifier.loadMore();

      expect(notifier.state.articles, hasLength(40));
      expect(notifier.state.isLoadingMore, isFalse);
      expect(repo.feedCallCount, greaterThanOrEqualTo(2));
    });

    test('does not load more while already loading', () async {
      final repo = FakeContentRepository(
        categories: const [
          CategoryItem(id: '1', name: 'Politics', slug: 'politics')
        ],
        feedPages: [page(0, 20)],
      );
      final bookmarks = BookmarkedIdsNotifier(FakeBookmarksRepository());
      final container = _container(repo, bookmarks);
      addTearDown(container.dispose);
      final notifier = container.read(feedProvider.notifier);
      await Future<void>.delayed(const Duration(milliseconds: 10));

      notifier.state = notifier.state.copyWith(hasMore: false);
      await notifier.loadMore();

      expect(repo.feedCallCount, 1);
    });

    test('surfaces repository errors', () async {
      final repo = FakeContentRepository(
        categoriesError: const Failure.server(message: 'Categories down'),
      );
      final bookmarks = BookmarkedIdsNotifier(FakeBookmarksRepository());
      final container = _container(repo, bookmarks);
      addTearDown(container.dispose);
      final notifier = container.read(feedProvider.notifier);
      await Future<void>.delayed(const Duration(milliseconds: 10));

      expect(notifier.state.error, isNotNull);
      expect(notifier.state.isLoading, isFalse);
    });
  });
}

List<ArticlePreview> page(int start, int count) => List.generate(
      count,
      (i) => ArticlePreview(
        id: 'a$start-$i',
        title: 'Article $start-$i',
        categoryName: 'Politics',
        categorySlug: 'politics',
        publishedAt: DateTime.now(),
      ),
    );
