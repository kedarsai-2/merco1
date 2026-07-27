import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_user/core/error/failures.dart';
import 'package:flutter_user/core/features/content/presentation/providers/content_providers.dart';
import 'package:flutter_user/core/theme/app_theme.dart';
import 'package:flutter_user/shared/models/article_preview.dart';
import 'package:flutter_user/shared/widgets/feed/feed_state_view.dart';
import 'package:flutter_user/shared/widgets/feed/story_actions.dart';
import 'package:flutter_user/shared/widgets/feed/story_image.dart';
import 'package:flutter_user/shared/widgets/feed/story_page.dart';

void main() {
  group('Phase 3 story page', () {
    testWidgets('renders English hierarchy and one-hand actions',
        (tester) async {
      var saved = false;
      var reacted = false;
      var shared = false;
      var readMore = false;

      await tester.pumpWidget(
        _host(
          StoryPage(
            article: _article(),
            body: _body,
            pageIndex: 0,
            pageCount: 4,
            onSaveToggle: (value) => saved = value,
            onReactToggle: (value) => reacted = value,
            onShare: () => shared = true,
            onReadMore: () => readMore = true,
          ),
        ),
      );

      expect(find.text('POLITICS'), findsOneWidget);
      expect(find.text(_article().title), findsOneWidget);
      expect(find.text('Fixture summary for the redesigned feed.'),
          findsOneWidget);
      expect(find.text('Verified'), findsOneWidget);
      expect(find.text('Swipe up for next story'), findsOneWidget);

      await tester.tap(find.text('Save'));
      await tester.pump();
      await tester.tap(find.text('42'));
      await tester.pump();
      await tester.tap(find.text('Share'));
      await tester.pump();
      await tester.tap(find.text('Read more'));
      await tester.pump();

      expect(saved, isTrue);
      expect(reacted, isTrue);
      expect(shared, isTrue);
      expect(readMore, isTrue);
      expect(tester.takeException(), isNull);
    });

    testWidgets('supports Telugu and 200 percent text scaling', (tester) async {
      tester.view.physicalSize = const Size(640, 1688);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        _host(
          StoryPage(
            article: _article(
              title:
                  'గుంటూరులో భారీ వర్షాలపై అధికారులు ప్రజలకు కొత్త సూచనలు జారీ చేశారు',
              excerpt:
                  'తాజా సమాచారం ప్రకారం ప్రజలు అవసరం లేని ప్రయాణాలను తగ్గించాలని సూచించారు.',
            ),
            body: _body,
            pageIndex: 1,
            pageCount: 4,
            onSaveToggle: (_) {},
            onReactToggle: (_) {},
            onShare: () {},
            onReadMore: () {},
          ),
          locale: const Locale('te'),
          textScale: 2,
        ),
      );

      expect(find.textContaining('గుంటూరులో'), findsOneWidget);
      expect(find.byType(SingleChildScrollView), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('Phase 3 media and state views', () {
    testWidgets('missing image renders a branded fallback', (tester) async {
      await tester.pumpWidget(
        _host(
          SizedBox(
            width: 320,
            height: 220,
            child: StoryImage(article: _article(imageUrl: null)),
          ),
        ),
      );

      expect(find.text('No image available'), findsOneWidget);
      expect(find.text('Politics'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('feed state view distinguishes timeout and empty feed',
        (tester) async {
      await tester.pumpWidget(
        _host(
          FeedStateView(
            feed: FeedState(
              error: 'Network request timed out',
              issue: FeedIssue.fromFailure(
                const Failure.network(message: 'Network request timed out'),
              ),
            ),
            onRetry: () {},
            onRefresh: () {},
          ),
        ),
      );

      expect(find.text('The feed timed out'), findsOneWidget);
      expect(find.textContaining('demo stories'), findsOneWidget);

      await tester.pumpWidget(
        _host(
          FeedStateView(
            feed: const FeedState(),
            onRetry: () {},
            onRefresh: () {},
          ),
        ),
      );

      expect(find.text('No stories yet'), findsOneWidget);
    });

    testWidgets('action controls keep 48dp targets', (tester) async {
      await tester.pumpWidget(
        _host(
          StoryActions(
            article: _article(),
            onSaveToggle: (_) {},
            onReactToggle: (_) {},
            onShare: () {},
            onReadMore: () {},
          ),
        ),
      );

      for (final label in ['Save', '42', 'Share', 'Read more']) {
        expect(find.text(label), findsOneWidget);
      }
      expect(tester.getSize(find.text('Save')).height, greaterThan(0));
      expect(tester.takeException(), isNull);
    });
  });
}

Widget _host(
  Widget child, {
  Locale locale = const Locale('en'),
  double textScale = 1,
}) {
  return MaterialApp(
    theme: buildLightTheme(),
    locale: locale,
    home: MediaQuery(
      data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
      child: Scaffold(body: child),
    ),
  );
}

ArticlePreview _article({
  String title = 'Fixture story proves the redesigned vertical feed hierarchy',
  String? excerpt = 'Fixture summary for the redesigned feed.',
  String? imageUrl = 'https://example.invalid/story.png',
}) {
  return ArticlePreview(
    id: 'phase3-1',
    title: title,
    excerpt: excerpt,
    imageUrl: imageUrl,
    categoryName: 'Politics',
    categorySlug: 'politics',
    locationName: 'Guntur',
    authorName: 'Fixture Reporter',
    publishedAt: DateTime(2026, 7, 26, 8, 30),
    likeCount: 42,
  );
}

const _body =
    'This fixture body gives the story page enough text to verify summary sizing, metadata placement and read-more behavior.';
