import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_user/core/features/content/domain/entities/content_entities.dart';
import 'package:flutter_user/core/features/content/presentation/providers/content_providers.dart';
import 'package:flutter_user/core/network/network_info.dart';
import 'package:flutter_user/core/storage/storage_providers.dart';
import 'package:flutter_user/features/article/pages/story_detail_page.dart';
import 'package:flutter_user/shared/models/article_preview.dart';
import 'package:flutter_user/shared/widgets/feed/fit_story_content.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/fake_content_repository.dart';

void main() {
  const preview = ArticlePreview(
    id: 'requested-story',
    title:
        'A complete long headline remains readable without being replaced or clipped',
    categoryName: 'Politics',
    categorySlug: 'politics',
  );

  testWidgets('full story remains scrollable at 200 percent text', (
    tester,
  ) async {
    final body = List.filled(
      20,
      'This is a complete paragraph of regional news content.',
    ).join(' ');

    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: Scaffold(
            body: SizedBox(
              width: 320,
              height: 568,
              child: FitStoryContent(article: preview, body: body),
            ),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.byType(SingleChildScrollView), findsOneWidget);
    expect(find.text(preview.title), findsOneWidget);
    expect(find.text(body), findsOneWidget);

    await tester.drag(
      find.byType(SingleChildScrollView),
      const Offset(0, -300),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets('story detail renders only the requested article id', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    const detail = ArticleDetail(
      id: 'requested-story',
      title: 'Requested exact story',
      slug: 'requested-exact-story',
      content: 'Requested story body',
      categoryId: 'category-1',
      categoryName: 'Politics',
      categorySlug: 'politics',
    );
    final content = FakeContentRepository(
      articleDetails: const {'requested-story': detail},
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          contentRepositoryProvider.overrideWithValue(content),
          bookmarksRepositoryProvider.overrideWithValue(
            FakeBookmarksRepository(),
          ),
          networkInfoProvider.overrideWithValue(_OnlineNetworkInfo()),
        ],
        child: const MaterialApp(
          home: StoryDetailPage(articleId: 'requested-story'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Requested exact story'), findsOneWidget);
    expect(find.text('Requested story body'), findsOneWidget);
    expect(find.text('Story not found'), findsNothing);
  });
}

class _OnlineNetworkInfo implements NetworkInfo {
  @override
  Stream<bool> get connectionStream async* {
    yield true;
  }

  @override
  Future<bool> get isConnected async => true;
}
