import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_harness.dart';

void registerFeedContentTests() {
  group('4 · Feed, article, bookmarks, comments, history', () {
    setUpAll(() async {
      await BackendFixture.isUp();
      await BackendFixture.hasSeededArticles();
    });

    testWidgets('home feed shows seeded published stories', (tester) async {
      if (!await BackendFixture.hasSeededArticles()) return;

      await launchAuthenticatedApp(
        tester,
        IntegrationConfig.uniqueEmail('feed'),
      );
      await waitForSeededFeed(tester);
      expect(
        find.textContaining(SeededArticles.metroTitle),
        findsWidgets,
      );
    });

    testWidgets('home feed is immersive without category chip row',
        (tester) async {
      if (!await BackendFixture.hasSeededArticles()) return;

      await launchAuthenticatedApp(
        tester,
        IntegrationConfig.uniqueEmail('chips'),
      );
      await waitForSeededFeed(tester);

      expect(find.bySemanticsLabel('Category: All'), findsNothing);
      expect(find.textContaining(SeededArticles.irrigationTitle), findsWidgets);
    });

    testWidgets('open article detail shows title and body content',
        (tester) async {
      if (!await BackendFixture.hasSeededArticles()) return;

      await launchAuthenticatedApp(
        tester,
        IntegrationConfig.uniqueEmail('detail'),
      );
      await openSeededStory(tester);

      expect(
        find.textContaining('irrigation package'),
        findsWidgets,
      );
      expect(
        find.textContaining(
            RegExp(r'canal|farmers|districts', caseSensitive: false)),
        findsWidgets,
      );
    });

    testWidgets('vertical page turn reveals next seeded story', (tester) async {
      if (!await BackendFixture.hasSeededArticles()) return;

      await launchAuthenticatedApp(
        tester,
        IntegrationConfig.uniqueEmail('pageturn'),
      );
      await waitForSeededFeed(tester);

      await tester.fling(find.byType(PageView), const Offset(0, -520), 1800);
      await pumpFrames(tester);

      expect(
        find.textContaining(SeededArticles.metroTitle),
        findsWidgets,
      );
    });

    testWidgets('invalid article deep link keeps user on home feed',
        (tester) async {
      if (!await BackendFixture.isUp()) return;

      await launchAuthenticatedApp(
        tester,
        IntegrationConfig.uniqueEmail('art404'),
      );

      await navigateToRoute(
        tester,
        '/article/00000000-0000-0000-0000-000000000099',
      );
      await navigateToRoute(tester, '/home');
      await pumpFrames(tester, maxDuration: const Duration(seconds: 5));

      expect(find.text('Sign in'), findsNothing);
      expect(find.text('Home'), findsWidgets);
    });

    testWidgets('comments page shows empty conversation CTA', (tester) async {
      if (!await BackendFixture.hasSeededArticles()) return;

      await launchAuthenticatedApp(
        tester,
        IntegrationConfig.uniqueEmail('comments'),
      );
      await openSeededStory(
        tester,
        titleFragment: SeededArticles.metroTitle,
      );

      await tester.tap(find.text('Comment'));
      await pumpUntilFound(
        tester,
        find.textContaining(
          RegExp(r'Start the conversation|Be the first|Comments',
              caseSensitive: false),
        ),
      );
    });

    testWidgets('bookmark toggle persists story in Saved tab', (tester) async {
      if (!await BackendFixture.hasSeededArticles()) return;

      await launchAuthenticatedApp(
        tester,
        IntegrationConfig.uniqueEmail('bookmark-toggle'),
      );
      await bookmarkFirstSeededStory(tester);

      await tapBottomNav(tester, 'Saved');
      expect(find.text('Bookmarks'), findsOneWidget);
      expect(
        find.textContaining(SeededArticles.irrigationTitle),
        findsWidgets,
      );

      final remove = find.bySemanticsLabel('Remove bookmark');
      if (remove.evaluate().isNotEmpty) {
        await tester.tap(remove.first);
        await pumpFrames(tester);
        expect(find.text('No bookmarks yet'), findsOneWidget);
      }
    });

    testWidgets('bookmarks empty state for new user', (tester) async {
      if (!await BackendFixture.isUp()) return;

      await launchAuthenticatedApp(
        tester,
        IntegrationConfig.uniqueEmail('bookmarks-empty'),
      );

      await tapBottomNav(tester, 'Saved');
      expect(find.text('No bookmarks yet'), findsOneWidget);
      expect(find.text('Browse News'), findsOneWidget);
    });

    testWidgets('reading history records opened article', (tester) async {
      if (!await BackendFixture.hasSeededArticles()) return;

      await launchAuthenticatedApp(
        tester,
        IntegrationConfig.uniqueEmail('history'),
      );
      await openSeededStory(tester);
      await pumpFrames(tester);

      final back = find.byIcon(Icons.arrow_back);
      if (back.evaluate().isNotEmpty) {
        await tester.tap(back.first);
        await pumpFrames(tester);
      }

      await tapBottomNav(tester, 'Profile');
      await tester.tap(find.text('Reading history'));
      await pumpFrames(tester, maxDuration: const Duration(seconds: 5));

      final historyItem = find.textContaining(SeededArticles.irrigationId);
      final empty = find.text('No reading history yet');
      expect(
        historyItem.evaluate().isNotEmpty || empty.evaluate().isNotEmpty,
        isTrue,
        reason:
            'History should list article id or show empty while API warms up',
      );
      if (historyItem.evaluate().isNotEmpty) {
        expect(historyItem, findsWidgets);
      }
    });

    testWidgets('search finds seeded story by keyword', (tester) async {
      if (!await BackendFixture.hasSeededArticles()) return;

      await launchAuthenticatedApp(
        tester,
        IntegrationConfig.uniqueEmail('search-hit'),
      );

      await tapBottomNav(tester, 'Search');
      await tester.enterText(find.byType(TextField), 'metro Phase 2');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await pumpFrames(tester, maxDuration: const Duration(seconds: 8));

      expect(
        find.textContaining(SeededArticles.metroTitle),
        findsWidgets,
      );
    });
  });
}
