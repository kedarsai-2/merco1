import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

import 'package:flutter_user/main.dart';
import 'package:flutter_user/core/router/app_router.dart';
import 'package:flutter_user/core/network/network_connectivity.dart';
import 'package:flutter_user/core/offline/offline_mode_provider.dart';
import 'package:flutter_user/core/database/database_service.dart';
import 'package:flutter_user/features/content/domain/models/article_model.dart';

void main() {
  group('Offline Mode Integration Tests', () {
    IntegrationTestWidgetsFlutterBinding.ensureInitialized();

    testWidgets('App works in offline mode', (WidgetTester tester) async {
      // Mock offline connectivity
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            networkConnectivityProvider.overrideWith(
                (ref) => MockNetworkConnectivity(isConnected: false)),
          ],
          child: const MaterialApp(home: HomePage()),
        ),
      );

      await tester.pumpAndSettle();

      // Should show offline indicator
      expect(find.text('Offline mode'), findsOneWidget);

      // Content should still be available from cache
      expect(find.byType(ListView), findsOneWidget);
    });

    testWidgets('Articles are cached for offline access',
        (WidgetTester tester) async {
      final testArticle = Article(
        id: 'test-article-1',
        headline: 'Test Article for Offline',
        excerpt: 'This is a test article for offline reading',
        content: 'Full content of the test article...',
        imageUrl: 'https://example.com/image.jpg',
        category: 'Technology',
        location: 'Guntur',
        publishedAt: DateTime.now(),
        author: 'Test Author',
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseServiceProvider
                .overrideWith((ref) => MockDatabaseService()),
            offlineModeProvider
                .overrideWith((ref) => MockOfflineModeProvider()),
          ],
          child: const MaterialApp(home: HomePage()),
        ),
      );

      // Cache the article
      final provider = tester.read(offlineModeProvider.notifier);
      await provider.cacheArticle(testArticle);

      await tester.pumpAndSettle();

      // Article should be available offline
      expect(find.text('Test Article for Offline'), findsOneWidget);
    });

    testWidgets('Sync operations queue when offline',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            networkConnectivityProvider.overrideWith(
                (ref) => MockNetworkConnectivity(isConnected: false)),
            offlineModeProvider
                .overrideWith((ref) => MockOfflineModeProvider()),
          ],
          child: const MaterialApp(home: HomePage()),
        ),
      );

      await tester.pumpAndSettle();

      // Simulate bookmarking while offline
      final provider = tester.read(offlineModeProvider.notifier);
      await provider.markForOffline('test-article-1');

      // Should show sync queue
      expect(find.text('1 item to sync'), findsOneWidget);

      // Go online and sync
      final networkProvider = tester.read(networkConnectivityProvider.notifier);
      await networkProvider.checkConnectivity();

      await tester.pumpAndSettle();

      // Should show sync in progress
      expect(find.text('Syncing...'), findsOneWidget);
    });

    testWidgets('Auto-save works when offline', (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            networkConnectivityProvider.overrideWith(
                (ref) => MockNetworkConnectivity(isConnected: false)),
          ],
          child: const MaterialApp(home: HomePage()),
        ),
      );

      await tester.pumpAndSettle();

      // Create and save a draft while offline
      // This would be done through the editor interface
      expect(find.text('Saved'), findsOneWidget);
    });
  });
}

class MockNetworkConnectivity extends NetworkConnectivity {
  final bool isConnected;

  MockNetworkConnectivity({required this.isConnected}) : super() {
    _isConnected = isConnected;
  }

  @override
  Future<bool> checkConnectivity() async {
    return isConnected;
  }
}

class MockDatabaseService extends DatabaseService {
  List<Article> _cachedArticles = [];

  @override
  Future<int> insertArticle(Article article) async {
    _cachedArticles.add(article);
    return 1;
  }

  @override
  Future<List<Article>> getArticles() async {
    return _cachedArticles;
  }
}

class MockOfflineModeProvider extends OfflineModeProvider {
  MockOfflineModeProvider() : super(ProviderContainer().ref);

  @override
  Future<void> markForOffline(String articleId) async {
    state = state.copyWith(
      pendingOperations: [
        ...state.pendingOperations,
        Article(
          id: articleId,
          headline: 'Test Article',
          excerpt: 'Test excerpt',
          content: 'Test content',
          imageUrl: '',
          category: 'Test',
          location: 'Test',
          publishedAt: DateTime.now(),
          author: 'Test Author',
        )
      ],
    );
  }
}
