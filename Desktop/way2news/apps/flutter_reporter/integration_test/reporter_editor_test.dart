import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'lib/main.dart';
import 'lib/core/router/app_router.dart';
import 'lib/features/reporter/presentation/screens.dart';

void main() {
  group('Reporter Editor Integration Tests', () {
    IntegrationTestWidgetsFlutterBinding.ensureInitialized();

    testWidgets('Create article with rich text editor', (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appRouterProvider.overrideWithValue(
              GoRouter(
                routes: [
                  GoRoute(
                    path: '/',
                    builder: (context, state) => const DashboardScreen(),
                  ),
                  GoRoute(
                    path: '/create',
                    builder: (context, state) => const StoryEditorScreen(),
                  ),
                ],
              ),
            ),
          ],
          child: const MaterialApp(home: DashboardScreen()),
        ),
      );

      await tester.pumpAndSettle();

      // Navigate to create article
      await tester.tap(find.byIcon(Icons.add));
      await tester.pumpAndSettle();

      // Verify editor screen
      expect(find.text('Create Story'), findsOneWidget);

      // Enter headline
      await tester.enterText(find.byType(TextField).first, 'Breaking News: Important Event');
      await tester.pumpAndSettle();

      // Select category
      await tester.tap(find.text('Politics'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Technology'));
      await tester.pumpAndSettle();

      // Enter summary
      await tester.enterText(
        find.byType(TextField).at(2),
        'A significant development in the tech sector affecting local businesses.',
      );
      await tester.pumpAndSettle();

      // Enter content using rich text editor
      await tester.enterText(
        find.byType(TextField).last,
        'This is the full article content with important details about the recent developments in the technology sector. Local businesses are affected by this new regulation.',
      );
      await tester.pumpAndSettle();

      // AI assistance panel should be visible
      expect(find.text('AI assistance'), findsOneWidget);

      // Save as draft
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      // Should show saved confirmation
      expect(find.text('Saved'), findsOneWidget);
    });

    testWidgets('Article validation and error handling', (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appRouterProvider.overrideWithValue(
              GoRouter(
                routes: [
                  GoRoute(
                    path: '/create',
                    builder: (context, state) => const StoryEditorScreen(),
                  ),
                ],
              ),
            ),
          ],
          child: const MaterialApp(home: StoryEditorScreen()),
        ),
      );

      await tester.pumpAndSettle();

      // Try to submit with empty content
      await tester.tap(find.text('Submit'));
      await tester.pumpAndSettle();

      // Should show error for empty content
      expect(find.text('Content cannot be empty'), findsOneWidget);

      // Fill in required fields
      await tester.enterText(find.byType(TextField).first, 'Test Headline');
      await tester.enterText(
        find.byType(TextField).last,
        'This is the article content.',
      );
      await tester.pumpAndSettle();

      // Now submit should work
      await tester.tap(find.text('Submit'));
      await tester.pumpAndSettle();

      // Should show success message
      expect(find.text('Submitted for review'), findsOneWidget);
    });

    testWidgets('Auto-save functionality works', (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appRouterProvider.overrideWithValue(
              GoRouter(
                routes: [
                  GoRoute(
                    path: '/create',
                    builder: (context, state) => const StoryEditorScreen(),
                  ),
                ],
              ),
            ),
          ],
          child: const MaterialApp(home: StoryEditorScreen()),
        ),
      );

      await tester.pumpAndSettle();

      // Start typing
      await tester.enterText(find.byType(TextField).first, 'Autosave Test');
      await tester.pumpAndSettle();

      // Wait for auto-save interval
      await tester.pump(const Duration(seconds: 30));

      // Should show saved indicator
      expect(find.text('Saved'), findsOneWidget);
    });
  });
}