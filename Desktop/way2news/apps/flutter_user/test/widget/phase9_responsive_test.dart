import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_user/core/database/database_service.dart';
import 'package:flutter_user/core/design_system/design_system.dart';
import 'package:flutter_user/core/features/auth/presentation/providers/repository_providers.dart';
import 'package:flutter_user/core/features/content/presentation/providers/content_providers.dart';
import 'package:flutter_user/features/content/domain/models/article_model.dart';
import 'package:flutter_user/core/network/network_info.dart';
import 'package:flutter_user/core/storage/storage_providers.dart';
import 'package:flutter_user/core/theme/app_theme.dart';
import 'package:flutter_user/features/bookmarks/pages/bookmarks_page.dart';
import 'package:flutter_user/features/home/pages/home_page.dart';
import 'package:flutter_user/features/notifications/pages/notifications_page.dart';
import 'package:flutter_user/features/onboarding/pages/language_selection_page.dart';
import 'package:flutter_user/features/profile/pages/profile_page.dart';
import 'package:flutter_user/features/search/pages/search_page.dart';
import 'package:flutter_user/features/settings/pages/truthful_settings_page.dart';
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
      appName: 'Way2News',
      packageName: 'com.way2news.user',
      version: '1.0.0',
      buildNumber: '1',
      buildSignature: '',
    );
  });

  group('Responsive & Text Scaling Tests (Requirement 4)', () {
    testWidgets('Home category badges at 320dp and 200%', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('te'),
          home: MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(2.0)),
            child: SizedBox(
              width: 320,
              height: 700,
              child: Scaffold(
                body: Row(
                  children: const [
                    AppBadge(label: 'బ్రేకింగ్', tone: AppBadgeTone.breaking),
                    AppBadge(label: 'రాజకీయాలు', tone: AppBadgeTone.primary),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('Fixed-height buttons, chips and inputs at 200%',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('hi'),
          home: MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(2.0)),
            child: Scaffold(
              body: Column(
                children: [
                  AppButton.primary(label: 'जारी रखें', onPressed: () {}),
                  AppChip(
                      label: 'ट्रेंडिंग', selected: true, onSelected: (_) {}),
                  const AppTextField(
                      label: 'खाता ईमेल', hint: 'name@example.com'),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('Settings subtitles render at 320dp and 200%', (tester) async {
      final prefs = await SharedPreferences.getInstance();
      final tokens = TokenStorage(MemorySecureKeyValueStore());

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            tokenStorageProvider.overrideWithValue(tokens),
          ],
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('te'),
            home: MediaQuery(
              data: const MediaQueryData(textScaler: TextScaler.linear(2.0)),
              child: const SizedBox(
                width: 320,
                height: 700,
                child: ProductionSettingsPage(),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('Bottom-navigation labels across all nine locales',
        (tester) async {
      for (final locale in AppL10n.supportedLocales) {
        final l10n = lookupAppLocalizations(locale);
        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: locale,
            home: MediaQuery(
              data: const MediaQueryData(textScaler: TextScaler.linear(2.0)),
              child: Scaffold(
                bottomNavigationBar: BottomNavigationBar(
                  items: [
                    BottomNavigationBarItem(
                        icon: const Icon(Icons.home), label: l10n.home),
                    BottomNavigationBarItem(
                        icon: const Icon(Icons.bookmark),
                        label: l10n.bookmarks),
                    BottomNavigationBarItem(
                        icon: const Icon(Icons.settings),
                        label: l10n.settingsTitle),
                  ],
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
    });
  });

  group('Full-screen responsive tests at 320 / 360 / 390 / 430dp', () {
    for (final width in [320.0, 360.0, 390.0, 430.0]) {
      final dp = width.toInt();

      testWidgets('Onboarding LanguageSelectionPage at ${dp}dp',
          (tester) async {
        tester.view.physicalSize = Size(width, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final prefs = await SharedPreferences.getInstance();
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              sharedPreferencesProvider.overrideWithValue(prefs),
            ],
            child: MaterialApp(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              locale: const Locale('en'),
              theme: buildLightTheme(),
              home: const LanguageSelectionPage(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });

      testWidgets('Article StoryPage at ${dp}dp', (tester) async {
        tester.view.physicalSize = Size(width, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('en'),
            theme: buildLightTheme(),
            home: Scaffold(
              body: StoryPage(
                article: _goldenArticle(),
                body: 'Local story body text for responsive test.',
                pageIndex: 0,
                pageCount: 5,
                onSaveToggle: (_) {},
                onReactToggle: (_) {},
                onShare: () {},
                onReadMore: () {},
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });

      testWidgets('Search discovery at ${dp}dp', (tester) async {
        tester.view.physicalSize = Size(width, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final prefs = await SharedPreferences.getInstance();
        final tokens = TokenStorage(MemorySecureKeyValueStore());
        final container = _fullProviderContainer(prefs, tokens);
        addTearDown(container.dispose);

        final router = _searchRouter();
        addTearDown(router.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp.router(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              locale: const Locale('en'),
              theme: buildLightTheme(),
              routerConfig: router,
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });

      testWidgets('Settings at ${dp}dp', (tester) async {
        tester.view.physicalSize = Size(width, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final prefs = await SharedPreferences.getInstance();
        final tokens = TokenStorage(MemorySecureKeyValueStore());
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              sharedPreferencesProvider.overrideWithValue(prefs),
              tokenStorageProvider.overrideWithValue(tokens),
            ],
            child: MaterialApp(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              locale: const Locale('en'),
              theme: buildLightTheme(),
              home: const ProductionSettingsPage(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });

      testWidgets('Notifications (guest) at ${dp}dp', (tester) async {
        tester.view.physicalSize = Size(width, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final prefs = await SharedPreferences.getInstance();
        final tokens = TokenStorage(MemorySecureKeyValueStore());
        final container = _fullProviderContainer(prefs, tokens);
        addTearDown(container.dispose);

        final router = _notificationsRouter();
        addTearDown(router.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp.router(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              locale: const Locale('en'),
              theme: buildLightTheme(),
              routerConfig: router,
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });

      testWidgets('Saved Stories (guest) at ${dp}dp', (tester) async {
        tester.view.physicalSize = Size(width, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final prefs = await SharedPreferences.getInstance();
        final tokens = TokenStorage(MemorySecureKeyValueStore());
        final container = _fullProviderContainer(prefs, tokens);
        addTearDown(container.dispose);

        final router = _bookmarksRouter();
        addTearDown(router.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp.router(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              locale: const Locale('en'),
              theme: buildLightTheme(),
              routerConfig: router,
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });

      testWidgets('Profile (guest) at ${dp}dp', (tester) async {
        tester.view.physicalSize = Size(width, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final prefs = await SharedPreferences.getInstance();
        final tokens = TokenStorage(MemorySecureKeyValueStore());
        final container = _fullProviderContainer(prefs, tokens);
        addTearDown(container.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              locale: const Locale('en'),
              theme: buildLightTheme(),
              home: const ProfilePage(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });

      testWidgets('Home empty-feed at ${dp}dp', (tester) async {
        tester.view.physicalSize = Size(width, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final prefs = await SharedPreferences.getInstance();
        final tokens = TokenStorage(MemorySecureKeyValueStore());
        final container = _fullProviderContainer(prefs, tokens);
        addTearDown(container.dispose);

        final router = _homeRouter();
        addTearDown(router.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp.router(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              locale: const Locale('en'),
              theme: buildLightTheme(),
              routerConfig: router,
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('320dp/200% — nine locales full-screen', () {
    testWidgets('Onboarding LanguageSelectionPage — all locales at 320dp/200%',
        (tester) async {
      final prefs = await SharedPreferences.getInstance();

      for (final locale in AppL10n.supportedLocales) {
        tester.view.physicalSize = const Size(320, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              sharedPreferencesProvider.overrideWithValue(prefs),
            ],
            child: MaterialApp(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              locale: locale,
              theme: buildLightTheme(),
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: const TextScaler.linear(2.0)),
                child: child ?? const SizedBox.shrink(),
              ),
              home: const LanguageSelectionPage(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull,
            reason: 'Onboarding 320dp/200% locale=${locale.languageCode}');
      }
    });

    testWidgets('Article StoryPage — all locales at 320dp/200%',
        (tester) async {
      for (final locale in AppL10n.supportedLocales) {
        tester.view.physicalSize = const Size(320, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: locale,
            theme: buildLightTheme(),
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: const TextScaler.linear(2.0)),
              child: child ?? const SizedBox.shrink(),
            ),
            home: Scaffold(
              body: StoryPage(
                article: _goldenArticle(),
                body: 'Full story body for 320dp/200% locale test.',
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
        expect(tester.takeException(), isNull,
            reason: 'Article 320dp/200% locale=${locale.languageCode}');
      }
    });

    testWidgets('Search discovery — all locales at 320dp/200%', (tester) async {
      final prefs = await SharedPreferences.getInstance();
      final tokens = TokenStorage(MemorySecureKeyValueStore());

      for (final locale in AppL10n.supportedLocales) {
        tester.view.physicalSize = const Size(320, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final container = _fullProviderContainer(prefs, tokens);
        addTearDown(container.dispose);

        final router = _searchRouter();
        addTearDown(router.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp.router(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              locale: locale,
              theme: buildLightTheme(),
              routerConfig: router,
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: const TextScaler.linear(2.0)),
                child: child ?? const SizedBox.shrink(),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull,
            reason: 'Search 320dp/200% locale=${locale.languageCode}');
      }
    });

    testWidgets('Settings — all locales at 320dp/200%', (tester) async {
      final prefs = await SharedPreferences.getInstance();
      final tokens = TokenStorage(MemorySecureKeyValueStore());

      for (final locale in AppL10n.supportedLocales) {
        tester.view.physicalSize = const Size(320, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              sharedPreferencesProvider.overrideWithValue(prefs),
              tokenStorageProvider.overrideWithValue(tokens),
            ],
            child: MaterialApp(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              locale: locale,
              theme: buildLightTheme(),
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: const TextScaler.linear(2.0)),
                child: child ?? const SizedBox.shrink(),
              ),
              home: const ProductionSettingsPage(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull,
            reason: 'Settings 320dp/200% locale=${locale.languageCode}');
      }
    });

    testWidgets('Home empty-feed — all locales at 320dp/200%', (tester) async {
      final prefs = await SharedPreferences.getInstance();
      final tokens = TokenStorage(MemorySecureKeyValueStore());

      for (final locale in AppL10n.supportedLocales) {
        tester.view.physicalSize = const Size(320, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final container = _fullProviderContainer(prefs, tokens);
        addTearDown(container.dispose);

        final router = _homeRouter();
        addTearDown(router.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp.router(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              locale: locale,
              theme: buildLightTheme(),
              routerConfig: router,
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: const TextScaler.linear(2.0)),
                child: child ?? const SizedBox.shrink(),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull,
            reason: 'Home 320dp/200% locale=${locale.languageCode}');
      }
    });
  });
}

ArticlePreview _goldenArticle() {
  return ArticlePreview(
    id: 'responsive-test-article',
    title: 'Local news headline for responsive test — width verification',
    excerpt: 'Story excerpt that verifies no overflow at any supported width.',
    categoryName: 'Local',
    categorySlug: 'local',
    publishedAt: DateTime(2026, 7, 28),
    authorName: 'Editorial Desk',
  );
}

ProviderContainer _fullProviderContainer(
  SharedPreferences prefs,
  TokenStorage tokens,
) {
  return ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      tokenStorageProvider.overrideWithValue(tokens),
      authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
      networkInfoProvider.overrideWithValue(_OnlineNetworkInfo()),
      contentRepositoryProvider.overrideWithValue(FakeContentRepository()),
      bookmarksRepositoryProvider.overrideWithValue(FakeBookmarksRepository()),
      databaseServiceProvider.overrideWithValue(_EmptyDatabaseService()),
    ],
  );
}

GoRouter _searchRouter() {
  return GoRouter(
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
}

GoRouter _notificationsRouter() {
  return GoRouter(
    initialLocation: '/notifications',
    routes: [
      GoRoute(
        path: '/notifications',
        builder: (context, state) => const NotificationsPage(),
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
}

GoRouter _bookmarksRouter() {
  return GoRouter(
    initialLocation: '/bookmarks',
    routes: [
      GoRoute(
        path: '/bookmarks',
        builder: (context, state) => const BookmarksPage(),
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
}

GoRouter _homeRouter() {
  return GoRouter(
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
}

class _OnlineNetworkInfo implements NetworkInfo {
  @override
  Stream<bool> get connectionStream async* {
    yield true;
  }

  @override
  Future<bool> get isConnected async => true;
}

class _EmptyDatabaseService extends DatabaseService {
  @override
  Future<List<String>> getSearchHistory({int limit = 5}) async => const [];

  @override
  Future<int> addSearchHistory(String query, int resultsCount) async => 0;

  @override
  Future<void> removeSearchHistory(String query) async {}

  @override
  Future<void> clearSearchHistory() async {}

  @override
  Future<List<Article>> getBookmarks() async => const [];
}
