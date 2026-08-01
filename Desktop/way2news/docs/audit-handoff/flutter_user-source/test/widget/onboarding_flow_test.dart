import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_user/core/storage/storage_providers.dart';
import 'package:flutter_user/features/onboarding/pages/district_selection_page.dart';
import 'package:flutter_user/features/onboarding/pages/interests_selection_page.dart';
import 'package:flutter_user/features/onboarding/pages/language_selection_page.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<({SharedPreferences preferences, GoRouter router})> _pumpOnboarding(
  WidgetTester tester, {
  required String initialLocation,
  Map<String, Object> initialPreferences = const {},
}) async {
  SharedPreferences.setMockInitialValues(initialPreferences);
  final preferences = await SharedPreferences.getInstance();
  final router = GoRouter(
    initialLocation: initialLocation,
    routes: [
      GoRoute(
        path: '/language',
        builder: (_, __) => const LanguageSelectionPage(),
      ),
      GoRoute(
        path: '/district',
        builder: (_, __) => const DistrictSelectionPage(),
      ),
      GoRoute(
        path: '/interests',
        builder: (_, __) => const InterestsSelectionPage(),
      ),
      GoRoute(
        path: '/onboarding/notifications',
        builder: (_, __) =>
            const Scaffold(body: Text('Notification setup destination')),
      ),
    ],
  );
  addTearDown(router.dispose);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(preferences),
      ],
      child: MaterialApp.router(routerConfig: router),
    ),
  );
  await tester.pumpAndSettle();
  return (preferences: preferences, router: router);
}

void main() {
  testWidgets('language selection persists before advancing to district', (
    tester,
  ) async {
    final harness = await _pumpOnboarding(
      tester,
      initialLocation: '/language',
    );

    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();

    expect(harness.router.state.matchedLocation, '/district');
    expect(
      PreferencesStorage(harness.preferences).languageCode,
      'en',
    );
  });

  testWidgets('saved district is selectable and can advance', (tester) async {
    final harness = await _pumpOnboarding(
      tester,
      initialLocation: '/district',
      initialPreferences: const {'district': 'Guntur'},
    );

    final continueButton = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Continue'),
    );
    expect(continueButton.onPressed, isNotNull);

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(harness.router.state.matchedLocation, '/interests');
  });

  testWidgets('Skip is truly optional and clears saved interests', (
    tester,
  ) async {
    final harness = await _pumpOnboarding(
      tester,
      initialLocation: '/interests',
      initialPreferences: const {
        'interests-politics': 'Politics',
        'interests-sports': 'Sports',
      },
    );

    expect(find.text('2 of 8 selected'), findsOneWidget);
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    expect(
      harness.router.state.matchedLocation,
      '/onboarding/notifications',
    );
    expect(PreferencesStorage(harness.preferences).interests, isEmpty);
  });
}
