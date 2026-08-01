import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_user/core/error/failures.dart';
import 'package:flutter_user/core/features/content/domain/entities/content_entities.dart';
import 'package:flutter_user/core/features/content/presentation/providers/content_providers.dart';
import 'package:flutter_user/core/network/network_info.dart';

import '../../../helpers/fake_content_repository.dart';

class _FakeNetworkInfo implements NetworkInfo {
  _FakeNetworkInfo({required bool online}) : _online = online;
  bool _online;

  @override
  Future<bool> get isConnected async => _online;

  @override
  Stream<bool> get connectionStream async* {
    yield _online;
  }
}

ArticleDetail _detail(String id, {String title = 'Title'}) {
  return ArticleDetail(
    id: id,
    title: title,
    slug: id,
    excerpt: 'Excerpt',
    content: 'Full body for $id',
    categoryId: 'districts',
    categoryName: 'Districts',
    categorySlug: 'districts',
    regionName: 'Guntur',
    publishedAt: DateTime(2026, 7, 27),
  );
}

void main() {
  group('offline — never requires a successful API request', () {
    test(
        'a cached (saved) article renders from local storage with zero network calls',
        () async {
      final content = FakeContentRepository();
      final bookmarks = BookmarkedIdsNotifier(
        FakeBookmarksRepository(['story-1'], {'story-1': _detail('story-1')}),
      );
      final notifier = ArticleDetailNotifier(
        'story-1',
        content,
        bookmarks,
        _FakeNetworkInfo(online: false),
      );
      addTearDown(notifier.dispose);
      addTearDown(bookmarks.dispose);

      await Future<void>.delayed(Duration.zero);

      expect(notifier.state.article?.id, 'story-1');
      expect(notifier.state.error, isNull);
      expect(content.getArticleByIdCalls, isEmpty);
    });

    test(
        'an uncached article while offline shows a clear unavailable-offline state, not sample content',
        () async {
      final content = FakeContentRepository();
      final bookmarks = BookmarkedIdsNotifier(FakeBookmarksRepository());
      final notifier = ArticleDetailNotifier(
        'never-cached',
        content,
        bookmarks,
        _FakeNetworkInfo(online: false),
      );
      addTearDown(notifier.dispose);
      addTearDown(bookmarks.dispose);

      await Future<void>.delayed(Duration.zero);

      expect(notifier.state.article, isNull);
      expect(notifier.state.error, isNotNull);
      expect(notifier.state.issue?.kind, FeedIssueKind.offline);
      expect(content.getArticleByIdCalls, isEmpty);
    });
  });

  group('app restart — cached content survives a fresh notifier instance', () {
    test(
        'a new notifier for a previously-saved article restores it immediately',
        () async {
      // Simulates the app being killed and reopened: a brand-new
      // ArticleDetailNotifier is constructed (as happens on navigating to
      // the article route after restart) against a repository that already
      // has the story cached from a prior session.
      final bookmarks = BookmarkedIdsNotifier(
        FakeBookmarksRepository([
          'story-2'
        ], {
          'story-2': _detail('story-2', title: 'Restored after restart'),
        }),
      );
      final notifier = ArticleDetailNotifier(
        'story-2',
        FakeContentRepository(),
        bookmarks,
        _FakeNetworkInfo(online: false),
      );
      addTearDown(notifier.dispose);
      addTearDown(bookmarks.dispose);

      await Future<void>.delayed(Duration.zero);

      expect(notifier.state.article?.title, 'Restored after restart');
    });
  });

  group('online behavior', () {
    test('online success refreshes the cache for an already-saved article',
        () async {
      final fakeRepo =
          FakeBookmarksRepository(['story-3'], {'story-3': _detail('story-3')});
      final bookmarks = BookmarkedIdsNotifier(fakeRepo);
      final content = FakeContentRepository(
        articleDetails: {
          'story-3': _detail('story-3', title: 'Fresh from server')
        },
      );
      final notifier = ArticleDetailNotifier(
        'story-3',
        content,
        bookmarks,
        _FakeNetworkInfo(online: true),
      );
      addTearDown(notifier.dispose);
      addTearDown(bookmarks.dispose);

      await Future<void>.delayed(Duration.zero);

      expect(notifier.state.article?.title, 'Fresh from server');
      expect(fakeRepo.refreshCacheCalls, contains('story-3'));
      // Refreshing must not clear the saved status.
      expect(fakeRepo.isBookmarked('story-3'), isTrue);
    });

    test(
        'online success does not persist a cache entry for an article that is not saved',
        () async {
      final fakeRepo = FakeBookmarksRepository();
      final bookmarks = BookmarkedIdsNotifier(fakeRepo);
      final content = FakeContentRepository(
        articleDetails: {'story-4': _detail('story-4')},
      );
      final notifier = ArticleDetailNotifier(
        'story-4',
        content,
        bookmarks,
        _FakeNetworkInfo(online: true),
      );
      addTearDown(notifier.dispose);
      addTearDown(bookmarks.dispose);

      await Future<void>.delayed(Duration.zero);

      expect(notifier.state.article?.id, 'story-4');
      // refreshCache is called unconditionally (best-effort), but it must
      // remain a no-op — an article the user never saved must not become
      // cached/offline-available just from being viewed.
      expect(await fakeRepo.getCachedArticle('story-4'), isNull);
      expect(fakeRepo.isBookmarked('story-4'), isFalse);
    });

    test('online failure with no cache falls through to the normal error state',
        () async {
      final bookmarks = BookmarkedIdsNotifier(FakeBookmarksRepository());
      final content = FakeContentRepository(
        articleError: const Failure.notFound(message: 'gone'),
      );
      final notifier = ArticleDetailNotifier(
        'story-5',
        content,
        bookmarks,
        _FakeNetworkInfo(online: true),
      );
      addTearDown(notifier.dispose);
      addTearDown(bookmarks.dispose);

      await Future<void>.delayed(Duration.zero);

      expect(notifier.state.article, isNull);
      expect(notifier.state.error, isNotNull);
    });

    test(
        'online failure with a cached copy falls back to it, flagged as fallback content',
        () async {
      final bookmarks = BookmarkedIdsNotifier(
        FakeBookmarksRepository([
          'story-6'
        ], {
          'story-6': _detail('story-6', title: 'Cached copy'),
        }),
      );
      final content = FakeContentRepository(
        articleError: const Failure.server(message: 'boom'),
      );
      final notifier = ArticleDetailNotifier(
        'story-6',
        content,
        bookmarks,
        _FakeNetworkInfo(online: true),
      );
      addTearDown(notifier.dispose);
      addTearDown(bookmarks.dispose);

      await Future<void>.delayed(Duration.zero);

      expect(notifier.state.article?.title, 'Cached copy');
      expect(notifier.state.isFallbackContent, isTrue);
    });
  });

  group('toggleBookmark', () {
    test(
        'saving from the detail screen passes the loaded ArticleDetail through',
        () async {
      final fakeRepo = FakeBookmarksRepository();
      final bookmarks = BookmarkedIdsNotifier(fakeRepo);
      final content = FakeContentRepository(
        articleDetails: {'story-7': _detail('story-7', title: 'Reading now')},
      );
      final notifier = ArticleDetailNotifier(
        'story-7',
        content,
        bookmarks,
        _FakeNetworkInfo(online: true),
      );
      addTearDown(notifier.dispose);
      addTearDown(bookmarks.dispose);
      await Future<void>.delayed(Duration.zero);

      await notifier.toggleBookmark();

      expect(notifier.isBookmarked, isTrue);
      final cached = await fakeRepo.getCachedArticle('story-7');
      expect(cached?.title, 'Reading now');
    });
  });
}
