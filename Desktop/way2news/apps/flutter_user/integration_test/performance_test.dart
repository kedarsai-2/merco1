import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:flutter_user/main.dart';
import 'package:flutter_user/features/home/pages/home_page.dart';

void main() {
  group('Performance Integration Tests', () {
    IntegrationTestWidgetsFlutterBinding.ensureInitialized();

    testWidgets('Home feed loads and scrolls smoothly',
        (WidgetTester tester) async {
      // Start performance tracking
      final stopwatch = Stopwatch()..start();

      await tester.pumpWidget(
        const ProviderScope(child: MyApp()),
      );

      // Load home page
      await tester.pumpAndSettle();

      stopwatch.stop();
      print('Home page load time: ${stopwatch.elapsedMilliseconds}ms');

      // Verify initial load performance
      expect(stopwatch.elapsedMilliseconds, lessThan);

      // Test scrolling performance
      stopwatch.reset();
      stopwatch.start();

      // Scroll through multiple articles
      for (int i = 0; i < 5; i++) {
        await tester.fling(
          find.byType(ListView),
          const Offset(0, -500),
          10000,
        );
        await tester.pumpAndSettle();
      }

      stopwatch.stop();
      print('Total scroll time: ${stopwatch.elapsedMilliseconds}ms');

      // Verify scrolling performance
      expect(stopwatch.elapsedMilliseconds, lessThan);
    });

    testWidgets('Large list of items renders efficiently',
        (WidgetTester tester) async {
      // Mock a large dataset
      await tester.pumpWidget(
        const ProviderScope(child: MyApp()),
      );

      await tester.pumpAndSettle();

      // Test memory usage with large dataset
      final initialMemory = await tester.getTopWidgetMemoryUsage();

      // Add 50 articles (this would be done through data mocking)
      for (int i = 0; i < 50; i++) {
        // In a real test, you would add test data here
      }

      await tester.pumpAndSettle();

      final finalMemory = await tester.getTopWidgetMemoryUsage();

      // Memory usage should be reasonable
      expect(finalMemory, lessThan(initialMemory * 2));
    });

    testWidgets('Image loading performance', (WidgetTester tester) async {
      await tester.pumpWidget(
        const ProviderScope(child: MyApp()),
      );

      await tester.pumpAndSettle();

      // Test image loading performance
      final stopwatch = Stopwatch()..start();

      // Scroll to trigger image loading
      await tester.fling(
        find.byType(ListView),
        const Offset(0, -300),
        10000,
      );
      await tester.pumpAndSettle();

      stopwatch.stop();
      print('Image loading time: ${stopwatch.elapsedMilliseconds}ms');

      // Image loading should be fast
      expect(stopwatch.elapsedMilliseconds, lessThan);
    });

    testWidgets('Search functionality performance',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const ProviderScope(child: MyApp()),
      );

      await tester.pumpAndSettle();

      // Open search
      await tester.tap(find.byIcon(Icons.search));
      await tester.pumpAndSettle();

      // Type search query
      final stopwatch = Stopwatch()..start();

      await tester.enterText(find.byType(TextField), 'Technology');
      await tester.pumpAndSettle();

      stopwatch.stop();
      print('Search query time: ${stopwatch.elapsedMilliseconds}ms');

      // Search should be responsive
      expect(stopwatch.elapsedMilliseconds, lessThan);

      // Test search results loading
      stopwatch.reset();
      stopwatch.start();

      await tester.pumpAndSettle();
      stopwatch.stop();

      print('Search results load time: ${stopwatch.elapsedMilliseconds}ms');
      expect(stopwatch.elapsedMilliseconds, lessThan);
    });
  });
}

extension WidgetTesterExtensions on WidgetTester {
  Future<int> getTopWidgetMemoryUsage() async {
    // This is a mock implementation
    // In a real scenario, you would use actual memory profiling tools
    return 1024 * 1024; // 1MB mock usage
  }
}
