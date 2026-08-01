import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_user/core/database/database_service.dart';
import 'package:flutter_user/core/features/auth/presentation/providers/repository_providers.dart';
import 'package:flutter_user/core/features/content/presentation/providers/content_providers.dart';
import 'package:flutter_user/core/network/network_info.dart';
import 'package:flutter_user/core/storage/storage_providers.dart';
import 'package:flutter_user/core/theme/app_theme.dart';
import 'package:flutter_user/features/home/pages/home_page.dart';
import 'package:flutter_user/features/onboarding/pages/language_selection_page.dart';
import 'package:flutter_user/features/search/pages/search_page.dart';
import 'package:flutter_user/l10n/app_localizations.dart';
import 'package:flutter_user/l10n/l10n.dart';
import 'package:flutter_user/shared/models/article_preview.dart';
import 'package:flutter_user/shared/widgets/feed/story_page.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/auth_helpers.dart';
import '../helpers/fake_content_repository.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({
      'language_code': 'en',
      'onboarding_complete': true,
    });
    FlutterSecureStorage.setMockInitialValues({});
    PackageInfo.setMockInitialValues(
      appName: 'NexVaani',
      packageName: 'com.nexvaani.user',
      version: '1.0.0',
      buildNumber: '1',
      buildSignature: '',
    );
  });

  testWidgets('Onboarding LanguageSelectionPage — 9 locales × light/dark',
      (tester) async {
    final prefs = await SharedPreferences.getInstance();

    for (final locale in AppL10n.supportedLocales) {
      final langCode = locale.languageCode;
      for (final isDark in [false, true]) {
        final themeStr = isDark ? 'dark' : 'light';
        final theme = isDark ? buildDarkTheme() : buildLightTheme();

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              sharedPreferencesProvider.overrideWithValue(prefs),
            ],
            child: MaterialApp(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              locale: locale,
              theme: theme,
              home: const LanguageSelectionPage(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await expectLater(
          find.byType(LanguageSelectionPage),
          matchesGoldenFile('goldens/onboarding_${langCode}_$themeStr.png'),
        );
      }
    }
  });

  testWidgets('Article StoryPage — 9 locales × light/dark', (tester) async {
    final article = ArticlePreview(
      id: 'golden-article',
      title: 'NexVaani: Local News Fast',
      excerpt: 'A short preview of the top local story of the day.',
      categoryName: 'Local',
      categorySlug: 'local',
      publishedAt: DateTime(2026, 7, 28),
      authorName: 'Editorial Desk',
    );

    for (final locale in AppL10n.supportedLocales) {
      final langCode = locale.languageCode;
      for (final isDark in [false, true]) {
        final themeStr = isDark ? 'dark' : 'light';
        final theme = isDark ? buildDarkTheme() : buildLightTheme();

        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: locale,
            theme: theme,
            home: Scaffold(
              body: StoryPage(
                article: article,
                body: 'Full story body text for golden rendering in $langCode.',
                pageIndex: 0,
                pageCount: 3,
                onSaveToggle: (_) {},
                onReactToggle: (_) {},
                onShare: () {},
                onReadMore: () {},
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await expectLater(
          find.byType(StoryPage),
          matchesGoldenFile('goldens/article_${langCode}_$themeStr.png'),
        );
      }
    }
  });

  testWidgets('Search discovery — 9 locales × light/dark', (tester) async {
    final prefs = await SharedPreferences.getInstance();
    final tokens = TokenStorage(MemorySecureKeyValueStore());

    for (final locale in AppL10n.supportedLocales) {
      final langCode = locale.languageCode;
      for (final isDark in [false, true]) {
        final themeStr = isDark ? 'dark' : 'light';
        final theme = isDark ? buildDarkTheme() : buildLightTheme();

        final router = GoRouter(
          initialLocation: '/search',
          routes: [
            GoRoute(
              path: '/search',
              builder: (context, state) => const SearchPage(),
            ),
            GoRoute(
              path: '/article/:id',
              builder: (context, state) => const Scaffold(
                body: Center(child: Text('Article')),
              ),
            ),
          ],
        );
        addTearDown(router.dispose);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              sharedPreferencesProvider.overrideWithValue(prefs),
              tokenStorageProvider.overrideWithValue(tokens),
              authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
              networkInfoProvider.overrideWithValue(_OnlineNetworkInfo()),
              contentRepositoryProvider
                  .overrideWithValue(FakeContentRepository()),
              bookmarksRepositoryProvider
                  .overrideWithValue(FakeBookmarksRepository()),
              databaseServiceProvider.overrideWithValue(_EmptySearchDatabase()),
            ],
            child: MaterialApp.router(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              locale: locale,
              theme: theme,
              routerConfig: router,
            ),
          ),
        );
        await tester.pumpAndSettle();

        await expectLater(
          find.byType(SearchPage),
          matchesGoldenFile('goldens/search_${langCode}_$themeStr.png'),
        );
      }
    }
  });

  testWidgets('Home empty feed — 9 locales × light/dark', (tester) async {
    final prefs = await SharedPreferences.getInstance();
    final tokens = TokenStorage(MemorySecureKeyValueStore());

    for (final locale in AppL10n.supportedLocales) {
      final langCode = locale.languageCode;
      for (final isDark in [false, true]) {
        final themeStr = isDark ? 'dark' : 'light';
        final theme = isDark ? buildDarkTheme() : buildLightTheme();

        final router = GoRouter(
          initialLocation: '/home',
          routes: [
            GoRoute(
              path: '/home',
              builder: (context, state) => const HomePage(),
            ),
            GoRoute(
              path: '/article/:id',
              builder: (context, state) => const Scaffold(
                body: Center(child: Text('Article')),
              ),
            ),
            GoRoute(
              path: '/login',
              builder: (context, state) => const Scaffold(
                body: Center(child: Text('Login')),
              ),
            ),
          ],
        );
        addTearDown(router.dispose);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              sharedPreferencesProvider.overrideWithValue(prefs),
              tokenStorageProvider.overrideWithValue(tokens),
              authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
              networkInfoProvider.overrideWithValue(_OnlineNetworkInfo()),
              contentRepositoryProvider
                  .overrideWithValue(FakeContentRepository()),
              bookmarksRepositoryProvider
                  .overrideWithValue(FakeBookmarksRepository()),
              databaseServiceProvider.overrideWithValue(_EmptySearchDatabase()),
            ],
            child: MaterialApp.router(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              locale: locale,
              theme: theme,
              routerConfig: router,
            ),
          ),
        );
        await tester.pumpAndSettle();

        await expectLater(
          find.byType(HomePage),
          matchesGoldenFile('goldens/home_${langCode}_$themeStr.png'),
        );
      }
    }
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

class _EmptySearchDatabase extends DatabaseService {
  @override
  Future<List<String>> getSearchHistory({int limit = 5}) async => const [];

  @override
  Future<int> addSearchHistory(String query, int resultsCount) async => 0;

  @override
  Future<void> removeSearchHistory(String query) async {}

  @override
  Future<void> clearSearchHistory() async {}
}
