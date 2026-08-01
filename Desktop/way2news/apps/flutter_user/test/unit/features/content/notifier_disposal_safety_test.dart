import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_user/core/error/failures.dart';
import 'package:flutter_user/core/error/typedefs.dart';
import 'package:flutter_user/core/features/content/domain/entities/content_entities.dart';
import 'package:flutter_user/core/features/content/domain/repositories/content_repository.dart';
import 'package:flutter_user/core/features/content/presentation/providers/content_providers.dart';
import 'package:flutter_user/core/network/network_info.dart';
import 'package:flutter_user/shared/models/article_preview.dart';
import 'package:flutter_user/shared/models/comment_preview.dart';

import '../../../helpers/fake_content_repository.dart';

/// Regression coverage for notifiers that are disposed mid-load.
///
/// `articleDetailProvider` and `commentsProvider` are family members that
/// watch `contentRepositoryProvider` / `bookmarkedIdsProvider` /
/// `networkInfoProvider`. Signing in or out rebuilds `dioProvider`, which
/// disposes and recreates the whole chain — so a read that is still in flight
/// resumes against a disposed notifier. Assigning `state` there throws a
/// `StateError` from inside an async gap, where no caller can catch it.
///
/// These notifiers were the only ones in content_providers.dart without a
/// `mounted` guard after their awaits.
void main() {
  group('ArticleDetailNotifier', () {
    test('does not throw when disposed while the article read is in flight',
        () async {
      final gate = Completer<void>();
      final notifier = ArticleDetailNotifier(
        'article-1',
        _GatedContentRepository(gate: gate),
        BookmarkedIdsNotifier(_EmptyBookmarksRepository()),
        _OnlineNetworkInfo(),
      );

      // Disposed while `getArticleById` is still pending.
      notifier.dispose();
      gate.complete();

      await expectLater(pumpEventQueue(), completes);
    });

    test('does not throw when disposed during the offline cache lookup',
        () async {
      final gate = Completer<void>();
      final notifier = ArticleDetailNotifier(
        'article-1',
        FakeContentRepository(),
        BookmarkedIdsNotifier(_EmptyBookmarksRepository(cacheGate: gate)),
        _OfflineNetworkInfo(),
      );

      notifier.dispose();
      gate.complete();

      await expectLater(pumpEventQueue(), completes);
    });
  });

  group('CommentsNotifier', () {
    test('does not throw when disposed while the comment read is in flight',
        () async {
      final gate = Completer<void>();
      final notifier = CommentsNotifier(
        'article-1',
        _GatedContentRepository(gate: gate),
      );

      notifier.dispose();
      gate.complete();

      await expectLater(pumpEventQueue(), completes);
    });

    test('does not throw when disposed while a post is in flight', () async {
      final loadGate = Completer<void>()..complete();
      final postGate = Completer<void>();
      final notifier = CommentsNotifier(
        'article-1',
        _GatedContentRepository(gate: loadGate, postGate: postGate),
      );
      await pumpEventQueue();

      final posting = notifier.post('Draft that outlives the screen');
      notifier.dispose();
      postGate.complete();

      expect(await posting, isFalse);
      await expectLater(pumpEventQueue(), completes);
    });
  });
}

/// A repository whose reads only resolve once the test opens the gate, so a
/// disposal can be interleaved precisely into the async gap.
class _GatedContentRepository extends FakeContentRepository {
  _GatedContentRepository({required this.gate, this.postGate});

  final Completer<void> gate;
  final Completer<void>? postGate;

  @override
  ResultFuture<ArticleDetail> getArticleById(String id) async {
    await gate.future;
    return Right(
      ArticleDetail(
        id: id,
        title: 'Loaded after disposal',
        slug: id,
        content: 'body',
        categoryId: '1',
        categoryName: 'Politics',
        categorySlug: 'politics',
      ),
    );
  }

  @override
  ResultFuture<List<CommentPreview>> getComments(String articleId) async {
    await gate.future;
    return const Right([]);
  }

  @override
  ResultFuture<CommentPreview> postComment(
      String articleId, String body) async {
    await postGate?.future;
    return Right(
      CommentPreview(
        id: 'c-1',
        authorName: 'You',
        body: body,
        createdAt: DateTime(2026, 7, 31),
      ),
    );
  }
}

class _EmptyBookmarksRepository implements BookmarksRepository {
  _EmptyBookmarksRepository({this.cacheGate});

  final Completer<void>? cacheGate;

  @override
  Set<String> getBookmarkedIds() => const {};

  @override
  bool isBookmarked(String articleId) => false;

  @override
  Future<void> toggleBookmark(
    String articleId, {
    ArticlePreview? preview,
    ArticleDetail? detail,
  }) async {}

  @override
  ResultFuture<List<ArticlePreview>> getBookmarkedArticles() async =>
      const Right([]);

  @override
  Future<ArticleDetail?> getCachedArticle(String id) async {
    await cacheGate?.future;
    return null;
  }

  @override
  Future<void> refreshCache(ArticleDetail detail) async {}
}

class _OnlineNetworkInfo implements NetworkInfo {
  @override
  Future<bool> get isConnected async => true;

  @override
  Stream<bool> get connectionStream async* {
    yield true;
  }
}

class _OfflineNetworkInfo implements NetworkInfo {
  @override
  Future<bool> get isConnected async => false;

  @override
  Stream<bool> get connectionStream async* {
    yield false;
  }
}
