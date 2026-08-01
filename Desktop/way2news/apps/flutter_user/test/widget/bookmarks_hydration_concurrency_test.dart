import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_user/core/error/typedefs.dart';
import 'package:flutter_user/core/features/content/domain/entities/content_entities.dart';
import 'package:flutter_user/core/features/content/presentation/providers/content_providers.dart';
import 'package:flutter_user/core/network/network_info.dart';
import 'package:flutter_user/core/storage/storage_providers.dart';
import 'package:flutter_user/features/bookmarks/pages/bookmarks_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/fake_content_repository.dart';

/// Regression coverage for saved-stories hydration.
///
/// The page used to `await` `getArticleById` once per saved id inside a `for`
/// loop, so the spinner lasted the *sum* of every request's latency and grew
/// with how much the user had saved. Each of those requests is allowed the
/// full transport timeout, so a stalled backend turned Saved into an
/// effectively unbounded wait. Hydration must fan out instead, leaving the
/// wait bounded by the slowest single request.
void main() {
  testWidgets('hydrates every saved story concurrently, not one at a time',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final gate = Completer<void>();
    final content = _ConcurrencyProbeRepository(gate: gate);
    final ids = ['a-1', 'a-2', 'a-3', 'a-4', 'a-5'];

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          networkInfoProvider.overrideWithValue(_OnlineNetworkInfo()),
          contentRepositoryProvider.overrideWithValue(content),
          bookmarksRepositoryProvider
              .overrideWithValue(FakeBookmarksRepository(ids)),
        ],
        child: const MaterialApp(home: BookmarksPage()),
      ),
    );
    await tester.pump();
    await tester.pump();

    // All five reads are in flight before any of them resolves. Sequentially
    // this peaked at 1.
    expect(content.peakConcurrency, ids.length);

    gate.complete();
    await tester.pumpAndSettle();

    expect(content.requestedIds.toSet(), ids.toSet());
  });

  testWidgets('keeps saved stories in their saved order', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final ids = ['a-1', 'a-2', 'a-3'];
    // Resolve in reverse order so a naive "append as they finish" would
    // scramble the list.
    final content = _ConcurrencyProbeRepository(
      delays: {
        'a-1': const Duration(milliseconds: 60),
        'a-2': const Duration(milliseconds: 30),
        'a-3': Duration.zero,
      },
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          networkInfoProvider.overrideWithValue(_OnlineNetworkInfo()),
          contentRepositoryProvider.overrideWithValue(content),
          bookmarksRepositoryProvider
              .overrideWithValue(FakeBookmarksRepository(ids)),
        ],
        child: const MaterialApp(home: BookmarksPage()),
      ),
    );
    await tester.pumpAndSettle();

    final titles = tester
        .widgetList<Text>(find.byType(Text))
        .map((text) => text.data)
        .whereType<String>()
        .where((data) => data.startsWith('Story '))
        .toList();
    expect(titles, ['Story a-1', 'Story a-2', 'Story a-3']);
  });
}

class _ConcurrencyProbeRepository extends FakeContentRepository {
  _ConcurrencyProbeRepository({
    this.gate,
    this.delays = const {},
  });

  /// When present, no read resolves until the test opens it — which makes
  /// "how many were in flight at once" directly observable.
  final Completer<void>? gate;
  final Map<String, Duration> delays;

  final List<String> requestedIds = [];
  int _inFlight = 0;
  int peakConcurrency = 0;

  @override
  ResultFuture<ArticleDetail> getArticleById(String id) async {
    requestedIds.add(id);
    _inFlight++;
    peakConcurrency = peakConcurrency > _inFlight ? peakConcurrency : _inFlight;
    try {
      if (gate != null) await gate!.future;
      final delay = delays[id];
      if (delay != null) await Future<void>.delayed(delay);
      return Right(
        ArticleDetail(
          id: id,
          title: 'Story $id',
          slug: id,
          content: 'Body of $id',
          categoryId: '1',
          categoryName: 'Politics',
          categorySlug: 'politics',
          publishedAt: DateTime(2026, 7, 31),
        ),
      );
    } finally {
      _inFlight--;
    }
  }
}

class _OnlineNetworkInfo implements NetworkInfo {
  @override
  Future<bool> get isConnected async => true;

  @override
  Stream<bool> get connectionStream async* {
    yield true;
  }
}
