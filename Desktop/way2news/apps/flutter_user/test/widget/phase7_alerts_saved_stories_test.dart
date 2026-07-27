import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_user/core/database/database_service.dart';
import 'package:flutter_user/core/error/failures.dart';
import 'package:flutter_user/core/features/auth/presentation/providers/auth_providers.dart';
import 'package:flutter_user/core/features/auth/presentation/providers/repository_providers.dart';
import 'package:flutter_user/core/features/content/domain/entities/content_entities.dart';
import 'package:flutter_user/core/features/content/presentation/providers/content_providers.dart';
import 'package:flutter_user/core/network/network_info.dart';
import 'package:flutter_user/core/storage/storage_providers.dart';
import 'package:flutter_user/core/theme/app_theme.dart';
import 'package:flutter_user/features/bookmarks/pages/bookmarks_page.dart';
import 'package:flutter_user/features/content/domain/models/article_model.dart';
import 'package:flutter_user/features/notifications/pages/notifications_page.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/auth_helpers.dart';
import '../helpers/fake_content_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('alerts are grouped, distinguish unread, and deep-link to story',
      (tester) async {
    final now = DateTime.now();
    final content = FakeContentRepository(
      notifications: [
        NotificationItem(
          id: 'alert-new',
          title: 'గుంటూరు flood alert',
          body: 'Low-lying areas should stay alert.',
          createdAt: now,
          articleId: 'story-1',
          type: NotificationType.breaking,
        ),
        NotificationItem(
          id: 'alert-read',
          title: 'Market update',
          body: 'Prices changed yesterday.',
          createdAt: now.subtract(const Duration(days: 1)),
          isRead: true,
          type: NotificationType.general,
        ),
      ],
    );

    await _pumpRoute(
      tester,
      initialLocation: '/notifications',
      content: content,
      textScale: 2,
      locale: const Locale('te'),
      brightness: Brightness.dark,
      surfaceSize: const Size(320, 720),
    );

    expect(find.text('Today'), findsOneWidget);
    expect(find.text('Yesterday', skipOffstage: false), findsOneWidget);
    expect(find.text('Unread'), findsOneWidget);
    expect(find.text('Read sync unavailable'), findsWidgets);
    expect(find.text('Mark all read'), findsNothing);
    expect(
      find.bySemanticsLabel(RegExp('Unread alert.*గుంటూరు flood alert')),
      findsOneWidget,
    );

    await tester.tap(find.text('గుంటూరు flood alert'));
    await tester.pumpAndSettle();

    expect(find.text('Article story-1'), findsOneWidget);
  });

  testWidgets('alerts show offline state without raw backend text',
      (tester) async {
    await _pumpRoute(
      tester,
      initialLocation: '/notifications',
      content: FakeContentRepository(
        notificationsError: const Failure.network(message: 'socket closed'),
      ),
    );

    expect(find.text('No connection'), findsOneWidget);
    expect(find.text('Check your internet and try again.'), findsOneWidget);
    expect(find.textContaining('socket closed'), findsNothing);
  });

  testWidgets('saved stories show ID-only metadata and support undo removal',
      (tester) async {
    final bookmarks = FakeBookmarksRepository(['story-1']);
    await _pumpRoute(
      tester,
      initialLocation: '/bookmarks',
      bookmarks: bookmarks,
      content: FakeContentRepository(
        articleDetails: {
          'story-1': _detail(
            id: 'story-1',
            title: 'Saved గుంటూరు story',
            excerpt: 'A useful local update.',
          ),
        },
      ),
      textScale: 2,
      surfaceSize: const Size(320, 720),
    );

    expect(find.text('Saved గుంటూరు story'), findsOneWidget);
    expect(find.text('Saved'), findsOneWidget);
    expect(find.text('Needs connection for full story'), findsOneWidget);
    expect(find.text('Offline copy available'), findsNothing);

    await tester.tap(find.byTooltip('Remove from Saved'));
    await tester.pumpAndSettle();

    expect(bookmarks.isBookmarked('story-1'), isFalse);
    expect(find.text('Removed from Saved'), findsOneWidget);
    expect(find.text('Saved గుంటూరు story'), findsNothing);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();

    expect(bookmarks.isBookmarked('story-1'), isTrue);
    expect(find.text('Saved గుంటూరు story'), findsOneWidget);
  });

  testWidgets('saved stories render cached content when offline',
      (tester) async {
    await _pumpRoute(
      tester,
      initialLocation: '/bookmarks',
      bookmarks: FakeBookmarksRepository(['cached-1']),
      content: FakeContentRepository(
        articleError: const Failure.network(message: 'no route to host'),
      ),
      database: FakeSavedDatabaseService({
        'cached-1': Article(
          id: 'cached-1',
          headline: 'Cached civic story',
          excerpt: 'Stored full article summary.',
          content: 'Stored full article body.',
          category: 'Districts',
          location: 'Guntur',
          publishedAt: DateTime(2026, 7, 27),
          author: 'Local Desk',
        ),
      }),
    );

    expect(find.text('Cached civic story'), findsOneWidget);
    expect(find.text('Offline copy available'), findsOneWidget);
    expect(find.textContaining('no route'), findsNothing);
  });

  testWidgets('saved stories separate offline ID-only and missing content',
      (tester) async {
    await _pumpRoute(
      tester,
      initialLocation: '/bookmarks',
      bookmarks: FakeBookmarksRepository(['offline-id']),
      content: FakeContentRepository(
        articleError: const Failure.network(message: 'socket closed'),
      ),
    );

    expect(find.text('No connection'), findsOneWidget);
    expect(find.text('Offline copy available'), findsNothing);
    expect(find.textContaining('socket closed'), findsNothing);

    await _pumpRoute(
      tester,
      initialLocation: '/bookmarks',
      bookmarks: FakeBookmarksRepository(['missing-id']),
      content: FakeContentRepository(
        articleError: const Failure.notFound(message: 'raw missing id'),
      ),
    );

    expect(find.text('Saved stories unavailable'), findsOneWidget);
    expect(find.textContaining('expired or been removed'), findsOneWidget);
    expect(find.textContaining('raw missing id'), findsNothing);
  });
}

Future<void> _pumpRoute(
  WidgetTester tester, {
  required String initialLocation,
  FakeContentRepository? content,
  FakeBookmarksRepository? bookmarks,
  DatabaseService? database,
  Brightness brightness = Brightness.light,
  Locale locale = const Locale('en'),
  double textScale = 1,
  Size surfaceSize = const Size(390, 844),
}) async {
  tester.view.physicalSize = surfaceSize;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  SharedPreferences.setMockInitialValues({
    'onboarding_complete': true,
    'language_code': locale.languageCode,
  });
  final prefs = await SharedPreferences.getInstance();
  final tokens = TokenStorage(MemorySecureKeyValueStore());
  await tokens.saveTokens(
    accessToken: 'access',
    refreshToken: 'refresh',
    userId: 'user-1',
  );

  final router = GoRouter(
    initialLocation: initialLocation,
    routes: [
      GoRoute(
        path: '/notifications',
        builder: (context, state) => const NotificationsPage(),
      ),
      GoRoute(
        path: '/bookmarks',
        builder: (context, state) => const BookmarksPage(),
      ),
      GoRoute(
        path: '/home',
        builder: (context, state) => const Scaffold(body: Text('Home')),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const Scaffold(body: Text('Login')),
      ),
      GoRoute(
        path: '/article/:id',
        builder: (context, state) {
          final id = Uri.decodeComponent(state.pathParameters['id'] ?? '');
          return Scaffold(body: Center(child: Text('Article $id')));
        },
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
        contentRepositoryProvider.overrideWithValue(
          content ?? FakeContentRepository(),
        ),
        bookmarksRepositoryProvider.overrideWithValue(
          bookmarks ?? FakeBookmarksRepository(),
        ),
        databaseServiceProvider.overrideWithValue(
          database ?? FakeSavedDatabaseService(),
        ),
      ],
      child: MaterialApp.router(
        theme: buildLightTheme(),
        darkTheme: buildDarkTheme(),
        themeMode:
            brightness == Brightness.dark ? ThemeMode.dark : ThemeMode.light,
        locale: locale,
        routerConfig: router,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(textScale),
          ),
          child: child ?? const SizedBox.shrink(),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

ArticleDetail _detail({
  required String id,
  required String title,
  String? excerpt,
}) {
  return ArticleDetail(
    id: id,
    title: title,
    slug: id,
    excerpt: excerpt,
    content: 'Full story body',
    categoryId: 'districts',
    categoryName: 'Districts',
    categorySlug: 'districts',
    regionName: 'Guntur',
    publishedAt: DateTime(2026, 7, 27),
    authorName: 'Local Desk',
  );
}

class FakeSavedDatabaseService extends DatabaseService {
  FakeSavedDatabaseService([Map<String, Article> cached = const {}])
      : _cached = cached;

  final Map<String, Article> _cached;

  @override
  Future<Article?> getArticle(String id) async => _cached[id];
}

class _OnlineNetworkInfo implements NetworkInfo {
  @override
  Stream<bool> get connectionStream async* {
    yield true;
  }

  @override
  Future<bool> get isConnected async => true;
}
