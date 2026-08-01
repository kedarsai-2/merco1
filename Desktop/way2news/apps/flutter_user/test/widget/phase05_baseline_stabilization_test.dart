import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_user/app.dart';
import 'package:flutter_user/core/constants/app_constants.dart';
import 'package:flutter_user/core/error/failures.dart';
import 'package:flutter_user/core/features/content/domain/entities/content_entities.dart';
import 'package:flutter_user/core/features/content/domain/repositories/content_repository.dart';
import 'package:flutter_user/core/features/content/presentation/providers/content_providers.dart';
import 'package:flutter_user/core/network/network_info.dart';
import 'package:flutter_user/core/notification/mobile_services.dart';
import 'package:flutter_user/core/router/app_router.dart';
import 'package:flutter_user/core/storage/storage_providers.dart';
import 'package:flutter_user/core/theme/app_colors.dart';
import 'package:flutter_user/core/theme/app_theme.dart';
import 'package:flutter_user/core/theme/theme_provider.dart';
import 'package:flutter_user/l10n/l10n.dart';
import 'package:flutter_user/shared/models/article_preview.dart';
import 'package:flutter_user/shared/widgets/feed/page_turn_feed.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/fake_content_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<ProviderContainer> pumpApp(
    WidgetTester tester, {
    String? pendingOtpEmail,
    ContentRepository? contentRepository,
  }) async {
    SharedPreferences.setMockInitialValues({
      AppConstants.onboardingCompleteKey: true,
      AppConstants.languageKey: 'en',
      AppConstants.themeKey: 'light',
      'district': 'Guntur',
      if (pendingOtpEmail != null) 'pending_otp_email': pendingOtpEmail,
    });
    final prefs = await SharedPreferences.getInstance();
    final repo = contentRepository ?? _routeRepository();
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        contentRepositoryProvider.overrideWithValue(repo),
        networkInfoProvider.overrideWithValue(_OnlineNetworkInfo()),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const NexVaaniApp(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 1300));
    await tester.pump();
    return container;
  }

  group('Phase 0.5 router restoration', () {
    testWidgets('shell and detail URLs open requested destinations',
        (tester) async {
      final container = await pumpApp(tester);
      final router = container.read(appRouterProvider);

      for (final entry in <String, String>{
        '/profile': 'Profile',
        '/settings': 'Settings',
        '/article/art-001': 'Route restoration story',
        '/category/politics?name=Politics': 'Politics',
      }.entries) {
        router.go(entry.key);
        await tester.pumpAndSettle();
        expect(find.text(entry.value), findsWidgets);
      }
    });

    testWidgets(
        'notification article destinations restore through article route',
        (tester) async {
      final articleId = MobileServices.articleIdFromData({
        'articleId': 'notification-story',
      });
      expect(articleId, 'notification-story');

      final container = await pumpApp(tester);
      container.read(appRouterProvider).go('/article/$articleId');
      await tester.pumpAndSettle();

      expect(find.text('Notification opened story'), findsOneWidget);
    });
  });

  group('Phase 0.5 OTP restoration', () {
    testWidgets('reloads OTP from pending local auth context', (tester) async {
      final container = await pumpApp(
        tester,
        pendingOtpEmail: 'restore@example.com',
      );

      container.read(appRouterProvider).go('/otp');
      await tester.pumpAndSettle();

      expect(find.text('Verify code'), findsOneWidget);
      expect(find.textContaining('restore@example.com'), findsOneWidget);
    });

    testWidgets('missing OTP context redirects without using URL codes',
        (tester) async {
      final container = await pumpApp(tester);

      container.read(appRouterProvider).go('/otp?otp=123456');
      await tester.pumpAndSettle();

      expect(find.text('Sign in'), findsWidgets);
      expect(find.text('123456'), findsNothing);
    });
  });

  group('Phase 0.5 localization and theme persistence', () {
    test('nine interface locales are selectable release locales', () {
      expect(
        AppL10n.supportedLocales.map((locale) => locale.languageCode),
        ['en', 'hi', 'te', 'ta', 'kn', 'ml', 'mr', 'bn', 'gu'],
      );
    });

    testWidgets('language and theme preferences survive app restart',
        (tester) async {
      SharedPreferences.setMockInitialValues({
        AppConstants.onboardingCompleteKey: true,
      });
      final prefs = await SharedPreferences.getInstance();
      final storage = PreferencesStorage(prefs);
      await storage.setLanguageCode('te');
      await storage.setThemeMode(ThemeMode.dark);

      final container = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const NexVaaniApp(),
        ),
      );
      await tester.pump(const Duration(milliseconds: 1300));
      await tester.pump();

      expect(container.read(preferencesStorageProvider).languageCode, 'te');
      expect(container.read(themeModeProvider), ThemeMode.dark);
      expect(tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
          ThemeMode.dark);
    });
  });

  group('Phase 0.5 dark contrast semantics', () {
    testWidgets('shared dark foregrounds meet AA contrast on dark surfaces',
        (tester) async {
      late BuildContext capturedContext;
      await tester.pumpWidget(
        MaterialApp(
          theme: buildDarkTheme(),
          home: Builder(
            builder: (context) {
              capturedContext = context;
              return const SizedBox.shrink();
            },
          ),
        ),
      );

      final surface = AppColors.surfaceRaisedOf(capturedContext);
      expect(
        _contrastRatio(AppColors.onSurfaceOf(capturedContext), surface),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(
          AppColors.onSurfaceSecondaryOf(capturedContext),
          surface,
        ),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(AppColors.onSurfaceMutedOf(capturedContext), surface),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(
          AppColors.categoryForegroundOf(capturedContext, 'politics'),
          Color.alphaBlend(
            AppColors.categoryContainerOf(capturedContext, 'politics'),
            surface,
          ),
        ),
        greaterThanOrEqualTo(4.5),
      );
    });
  });

  testWidgets('API-unavailable feed shows sample-content disclosure',
      (tester) async {
    final repo = FakeContentRepository(
      categories: const [
        CategoryItem(id: '1', name: 'Politics', slug: 'politics'),
      ],
      feedPages: [
        [
          ArticlePreview(
            id: 'sample-1',
            title: 'Sample fallback story',
            categoryName: 'Politics',
            categorySlug: 'politics',
          ),
        ],
      ],
    );
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        contentRepositoryProvider.overrideWithValue(repo),
        feedProvider.overrideWith(
          (ref) => FeedNotifier(
            ref,
            repo,
            BookmarkedIdsNotifier(FakeBookmarksRepository()),
            Dio(),
            null,
          ),
        ),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: PageTurnFeed()),
      ),
    );
    await tester.pumpAndSettle();
    // ignore: invalid_use_of_protected_member
    container.read(feedProvider.notifier).state = FeedState(
      articles: repo.feedPages.first,
      issue: FeedIssue.fromFailure(
        const Failure.network(message: 'Network request timed out'),
      ),
      isFallbackContent: true,
    );
    await tester.pump();

    expect(find.text('API timeout - showing sample stories'), findsOneWidget);
  });
}

FakeContentRepository _routeRepository() {
  return FakeContentRepository(
    categories: const [
      CategoryItem(id: '1', name: 'Politics', slug: 'politics'),
    ],
    feedPages: [
      [
        ArticlePreview(
          id: 'art-001',
          title: 'Route restoration story',
          categoryName: 'Politics',
          categorySlug: 'politics',
        ),
      ],
    ],
    articleDetails: {
      'art-001': _article('art-001', 'Route restoration story'),
      'notification-story': _article(
        'notification-story',
        'Notification opened story',
      ),
    },
  );
}

ArticleDetail _article(String id, String title) {
  return ArticleDetail(
    id: id,
    title: title,
    slug: id,
    content: 'Baseline route restoration content.',
    categoryId: '1',
    categoryName: 'Politics',
    categorySlug: 'politics',
    publishedAt: DateTime(2026, 7, 26),
  );
}

double _contrastRatio(Color a, Color b) {
  final lighter = a.computeLuminance() > b.computeLuminance() ? a : b;
  final darker = lighter == a ? b : a;
  return (lighter.computeLuminance() + 0.05) /
      (darker.computeLuminance() + 0.05);
}

class _OnlineNetworkInfo implements NetworkInfo {
  @override
  Stream<bool> get connectionStream async* {
    yield true;
  }

  @override
  Future<bool> get isConnected async => true;
}
