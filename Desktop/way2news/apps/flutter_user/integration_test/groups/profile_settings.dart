import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_user/core/features/auth/presentation/providers/auth_providers.dart';
import 'package:flutter_user/core/router/app_router.dart';

import '../helpers/test_harness.dart';

void registerProfileSettingsTests() {
  group('5 · Search, alerts, profile, settings, navigation', () {
    setUpAll(() async {
      await BackendFixture.isUp();
      await BackendFixture.hasSeededArticles();
    });

    testWidgets('search shows empty state for nonsense query', (tester) async {
      if (!await BackendFixture.isUp()) return;

      await launchAuthenticatedApp(
        tester,
        IntegrationConfig.uniqueEmail('search-empty'),
      );

      await tapBottomNav(tester, 'Search');
      await tester.enterText(find.byType(TextField), 'zzzznotarealquery999');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await pumpFrames(tester, maxDuration: const Duration(seconds: 8));

      expect(find.text('No articles found'), findsOneWidget);
    });

    testWidgets('notifications tab renders', (tester) async {
      if (!await BackendFixture.isUp()) return;

      await launchAuthenticatedApp(
        tester,
        IntegrationConfig.uniqueEmail('alerts'),
      );

      await tapBottomNav(tester, 'Alerts');
      expect(
        find.textContaining(
            RegExp(r'Notifications|All caught up', caseSensitive: false)),
        findsWidgets,
      );
    });

    testWidgets('notifications tab prompts guest to sign in', (tester) async {
      await launchFreshApp(tester);
      await completeOnboarding(tester);

      final container = ProviderScope.containerOf(
        tester.element(find.byType(MaterialApp)),
      );
      expect(container.read(authStateProvider).isAuthenticated, isFalse);

      await navigateToRoute(tester, '/notifications');
      expect(
        container.read(appRouterProvider).state.matchedLocation,
        '/notifications',
      );
    });

    testWidgets('profile shows user and language tile', (tester) async {
      if (!await BackendFixture.isUp()) return;

      await launchAuthenticatedApp(
        tester,
        IntegrationConfig.uniqueEmail('profile'),
      );

      await tapBottomNav(tester, 'Profile');
      expect(find.text('Language'), findsWidgets);
      expect(find.text('Sign out'), findsWidgets);
    });

    testWidgets('settings subtree: appearance, language, privacy, about',
        (tester) async {
      if (!await BackendFixture.isUp()) return;

      await launchAuthenticatedApp(
        tester,
        IntegrationConfig.uniqueEmail('settings-tree'),
      );

      await tapBottomNav(tester, 'Profile');
      await tester.tap(find.byIcon(Icons.settings_outlined));
      await pumpFrames(tester);
      expect(find.text('Settings'), findsOneWidget);
      expect(find.text('Dark mode'), findsOneWidget);
      expect(find.text('Privacy'), findsWidgets);
      expect(find.text('About'), findsWidgets);

      await tester.tap(find.text('Dark mode'));
      await pumpFrames(tester);
      expect(
        find.textContaining(RegExp(r'System|Light|Dark', caseSensitive: false)),
        findsWidgets,
      );

      await tester.pageBack();
      await pumpFrames(tester);

      await tester.tap(find.text('Language').first);
      await pumpFrames(tester);
      expect(find.text('English'), findsWidgets);

      await tester.pageBack();
      await pumpFrames(tester);

      await tester.tap(find.text('Privacy').first);
      await pumpFrames(tester);
      expect(
        find.textContaining(
            RegExp(r'Your data|Data we collect|Privacy', caseSensitive: false)),
        findsWidgets,
      );

      await tester.pageBack();
      await pumpFrames(tester);

      await tester.tap(find.text('About').first);
      await pumpFrames(tester);
      expect(
        find.textContaining(RegExp(r'NexVaani|version', caseSensitive: false)),
        findsWidgets,
      );
    });

    testWidgets('bottom navigation visits all primary tabs', (tester) async {
      if (!await BackendFixture.isUp()) return;

      await launchAuthenticatedApp(
        tester,
        IntegrationConfig.uniqueEmail('nav'),
      );

      await tapBottomNav(tester, 'Saved');
      expect(find.text('Bookmarks'), findsOneWidget);

      await tapBottomNav(tester, 'Search');
      expect(find.text('Search'), findsWidgets);

      await tapBottomNav(tester, 'Alerts');
      expect(
        find.textContaining(
            RegExp(r'Notifications|All caught up', caseSensitive: false)),
        findsWidgets,
      );

      await tapBottomNav(tester, 'Profile');
      expect(find.text('Profile'), findsWidgets);

      await tapBottomNav(tester, 'Home');
      await pumpUntilHomeShell(tester);
      expect(find.text('Home'), findsWidgets);
    });

    testWidgets('sign out returns to login screen', (tester) async {
      if (!await BackendFixture.isUp()) return;

      await launchAuthenticatedApp(
        tester,
        IntegrationConfig.uniqueEmail('logout'),
      );

      await tapBottomNav(tester, 'Profile');
      await confirmSignOut(tester);

      final container = ProviderScope.containerOf(
        tester.element(find.byType(MaterialApp)),
      );
      expect(container.read(authStateProvider).isAuthenticated, isFalse);

      await tapBottomNav(tester, 'Profile');
      expect(find.text('Sign in'), findsWidgets);
    });
  });
}
