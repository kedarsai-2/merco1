import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:flutter_user/main.dart';
import 'package:flutter_user/core/router/app_router.dart';
import 'package:flutter_user/core/notification/breaking_news_service.dart';
import 'package:flutter_user/shared/widgets/notifications/breaking_news_banner.dart';

void main() {
  group('Breaking News Integration Tests', () {
    IntegrationTestWidgetsFlutterBinding.ensureInitialized();

    testWidgets('Breaking news banner appears and can be dismissed',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            breakingNewsServiceProvider
                .overrideWith((ref) => MockBreakingNewsService()),
          ],
          child: const MaterialApp(home: HomePage()),
        ),
      );

      // Initially no breaking news
      await tester.pumpAndSettle();
      expect(find.byType(BreakingNewsBanner), findsNothing);

      // Simulate receiving breaking news
      final service = tester
          .state(find.byType(BreakingNewsBanner))
          .read(breakingNewsProvider);
      (service as MockBreakingNewsService).addBreakingNews();

      await tester.pumpAndSettle();

      // Breaking news banner should appear
      expect(find.byType(BreakingNewsBanner), findsOneWidget);
      expect(find.text('BREAKING'), findsOneWidget);

      // Dismiss the banner
      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();

      // Banner should be dismissed
      expect(find.byType(BreakingNewsBanner), findsNothing);
    });

    testWidgets('Multiple breaking news items are queued',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            breakingNewsServiceProvider
                .overrideWith((ref) => MockBreakingNewsService()),
          ],
          child: const MaterialApp(home: HomePage()),
        ),
      );

      // Simulate multiple breaking news items
      final service = tester
          .state(find.byType(BreakingNewsBanner))
          .read(breakingNewsProvider);
      (service as MockBreakingNewsService).addBreakingNews();
      (service as MockBreakingNewsService).addBreakingNews();

      await tester.pumpAndSettle();

      // Only the first breaking news should be visible
      expect(find.byType(BreakingNewsBanner), findsOneWidget);

      // Dismiss current to show next
      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();

      // Second breaking news should now be visible
      expect(find.byType(BreakingNewsBanner), findsOneWidget);
    });

    testWidgets('Breaking news banner auto-dismisses after timeout',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            breakingNewsServiceProvider
                .overrideWith((ref) => MockBreakingNewsService()),
          ],
          child: const MaterialApp(home: HomePage()),
        ),
      );

      // Simulate receiving breaking news
      final service = tester
          .state(find.byType(BreakingNewsBanner))
          .read(breakingNewsProvider);
      (service as MockBreakingNewsService).addBreakingNews();

      await tester.pumpAndSettle();

      // Banner should be visible
      expect(find.byType(BreakingNewsBanner), findsOneWidget);

      // Wait for auto-dismiss (30 seconds)
      await tester.pump(const Duration(seconds: 30));

      // Banner should be auto-dismissed
      expect(find.byType(BreakingNewsBanner), findsNothing);
    });
  });
}

class MockBreakingNewsService extends BreakingNewsService {
  MockBreakingNewsService() : super() {
    // Override the service to avoid WebSocket connection
    _currentBreakingNews = null;
    _breakingNewsQueue.clear();
  }

  void addBreakingNews() {
    _breakingNewsQueue.add(
      BreakingNews(
        id: 'test-${DateTime.now().millisecondsSinceEpoch}',
        title: 'Test Breaking News',
        content: 'This is a test breaking news item',
        publishedAt: DateTime.now(),
      ),
    );

    if (_currentBreakingNews == null) {
      _showNextBreakingNews();
    }
  }
}
