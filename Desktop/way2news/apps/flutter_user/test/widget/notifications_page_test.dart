import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_user/core/error/failures.dart';
import 'package:flutter_user/core/features/auth/presentation/providers/repository_providers.dart';
import 'package:flutter_user/core/features/content/domain/entities/content_entities.dart';
import 'package:flutter_user/core/features/content/presentation/providers/content_providers.dart';
import 'package:flutter_user/core/network/network_info.dart';
import 'package:flutter_user/core/storage/storage_providers.dart';
import 'package:flutter_user/core/theme/app_theme.dart';
import 'package:flutter_user/features/notifications/pages/notifications_page.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/auth_helpers.dart';
import '../helpers/fake_content_repository.dart';

class _OnlineNetworkInfo implements NetworkInfo {
  @override
  Future<bool> get isConnected async => true;
  @override
  Stream<bool> get connectionStream async* {
    yield true;
  }
}

Future<void> _pumpNotificationsPage(
  WidgetTester tester, {
  required FakeContentRepository content,
}) async {
  SharedPreferences.setMockInitialValues({
    'onboarding_complete': true,
    'language_code': 'en',
  });
  final prefs = await SharedPreferences.getInstance();
  final tokens = TokenStorage(MemorySecureKeyValueStore());
  await tokens.saveTokens(
    accessToken: 'access',
    refreshToken: 'refresh',
    userId: 'user-1',
  );

  final router = GoRouter(
    initialLocation: '/notifications',
    routes: [
      GoRoute(
        path: '/notifications',
        builder: (context, state) => const NotificationsPage(),
      ),
      GoRoute(
        path: '/article/:id',
        builder: (context, state) => const Scaffold(body: Text('Article')),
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
        contentRepositoryProvider.overrideWithValue(content),
      ],
      child: MaterialApp.router(
        theme: buildLightTheme(),
        routerConfig: router,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
      'tapping the mark-read icon clears the unread badge immediately, before the server confirms',
      (tester) async {
    final item = NotificationItem(
      id: 'alert-1',
      title: 'Road closure',
      body: 'Diversions are in place.',
      createdAt: DateTime.now(),
    );
    await _pumpNotificationsPage(
      tester,
      content: FakeContentRepository(
        notifications: [item],
        unreadCount: 1,
        // Delayed so the widget test can observe the optimistic frame before
        // the (fake) server response arrives.
        markReadDelay: const Duration(milliseconds: 50),
      ),
    );

    expect(find.text('Unread'), findsOneWidget);

    await tester.tap(find.byTooltip('Mark alert as read'));
    await tester.pump(); // optimistic frame — the fake repo hasn't resolved yet

    expect(find.text('Unread'), findsNothing);
    expect(find.text('Syncing read state'), findsOneWidget);

    await tester.pumpAndSettle();

    expect(find.text('Unread'), findsNothing);
    expect(find.text('Syncing read state'), findsNothing);
  });

  testWidgets(
      'a failed mark-read rolls the badge back and surfaces a retry affordance',
      (tester) async {
    final item = NotificationItem(
      id: 'alert-1',
      title: 'Road closure',
      body: 'Diversions are in place.',
      createdAt: DateTime.now(),
    );
    await _pumpNotificationsPage(
      tester,
      content: FakeContentRepository(
        notifications: [item],
        unreadCount: 1,
        markReadDelay: const Duration(milliseconds: 50),
        markNotificationError:
            const Failure.server(message: 'SQLSTATE raw backend error'),
      ),
    );

    await tester.tap(find.byTooltip('Mark alert as read'));
    await tester.pump(); // optimistic frame
    expect(find.text('Unread'), findsNothing);

    await tester.pumpAndSettle(); // server rejects — rolls back

    expect(find.text('Unread'), findsOneWidget);
    expect(find.text('Retry read sync'), findsOneWidget);
    // The raw backend error string must never reach the UI.
    expect(find.textContaining('SQLSTATE'), findsNothing);
  });

  testWidgets('retrying a failed mark-read succeeds once the server recovers',
      (tester) async {
    final item = NotificationItem(
      id: 'alert-1',
      title: 'Road closure',
      body: 'Diversions are in place.',
      createdAt: DateTime.now(),
    );
    final content = FakeContentRepository(
      notifications: [item],
      unreadCount: 1,
      markNotificationError: const Failure.server(message: 'boom'),
    );
    await _pumpNotificationsPage(tester, content: content);

    await tester.tap(find.byTooltip('Mark alert as read'));
    await tester.pumpAndSettle();
    expect(find.text('Retry read sync'), findsOneWidget);

    content.markNotificationError = null;
    await tester.tap(find.text('Retry read sync'));
    await tester.pumpAndSettle();

    expect(find.text('Unread'), findsNothing);
    expect(find.text('Retry read sync'), findsNothing);
  });

  testWidgets('mark all read clears every unread badge', (tester) async {
    final items = [
      NotificationItem(
        id: 'a',
        title: 'A',
        body: 'a',
        createdAt: DateTime.now(),
      ),
      NotificationItem(
        id: 'b',
        title: 'B',
        body: 'b',
        createdAt: DateTime.now(),
      ),
    ];
    final content = FakeContentRepository(
      notifications: items,
      unreadCount: 2,
      markReadDelay: const Duration(milliseconds: 50),
    );
    await _pumpNotificationsPage(tester, content: content);

    expect(find.text('Unread'), findsNWidgets(2));

    await tester.tap(find.byTooltip('Mark all read'));
    await tester.pump(); // optimistic frame

    expect(find.text('Unread'), findsNothing);

    await tester.pumpAndSettle();
    expect(content.markAllReadCallCount, 1);
    expect(find.text('Unread'), findsNothing);
  });

  testWidgets('guest users never see the mark-read affordances',
      (tester) async {
    // No token saved — bootstrap resolves unauthenticated.
    SharedPreferences.setMockInitialValues({
      'onboarding_complete': true,
      'language_code': 'en',
    });
    final prefs = await SharedPreferences.getInstance();
    final router = GoRouter(
      initialLocation: '/notifications',
      routes: [
        GoRoute(
          path: '/notifications',
          builder: (context, state) => const NotificationsPage(),
        ),
        GoRoute(
          path: '/login',
          builder: (context, state) => const Scaffold(body: Text('Login')),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          tokenStorageProvider
              .overrideWithValue(TokenStorage(MemorySecureKeyValueStore())),
          authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
          networkInfoProvider.overrideWithValue(_OnlineNetworkInfo()),
          contentRepositoryProvider.overrideWithValue(FakeContentRepository()),
        ],
        child: MaterialApp.router(
          theme: buildLightTheme(),
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byTooltip('Mark all read'), findsNothing);
    expect(find.byTooltip('Mark alert as read'), findsNothing);
  });
}
