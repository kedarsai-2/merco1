import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:flutter_user/main.dart';
import 'package:flutter_user/core/router/app_router.dart';
import 'package:flutter_user/core/features/auth/presentation/providers/auth_providers.dart';
import 'package:flutter_user/core/storage/storage_providers.dart';

void main() {
  group('Onboarding Flow Integration Tests', () {
    IntegrationTestWidgetsFlutterBinding.ensureInitialized();

    testWidgets('Complete onboarding flow with all steps',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appRouterProvider.overrideWithValue(
              GoRouter(
                routes: [
                  GoRoute(
                    path: '/',
                    builder: (context, state) => const SplashPage(),
                  ),
                  GoRoute(
                    path: '/language',
                    builder: (context, state) => const LanguageSelectionPage(),
                  ),
                  GoRoute(
                    path: '/district',
                    builder: (context, state) => const DistrictSelectionPage(),
                  ),
                  GoRoute(
                    path: '/interests',
                    builder: (context, state) => const InterestsSelectionPage(),
                  ),
                  GoRoute(
                    path: '/onboarding/notifications',
                    builder: (context, state) =>
                        const NotificationPermissionsPage(),
                  ),
                  GoRoute(
                    path: '/home',
                    builder: (context, state) => const HomePage(),
                  ),
                ],
              ),
            ),
          ],
          child: const MyApp(),
        ),
      );

      // Start with splash screen
      await tester.pumpAndSettle();
      expect(find.text('Way2News'), findsOneWidget);

      // Navigate to language selection
      await tester.pumpAndSettle();
      await tester.tap(find.text('English'));
      await tester.pumpAndSettle();

      // Verify navigation to district selection
      expect(find.text('Select your district'), findsOneWidget);

      // Select a district
      await tester.tap(find.text('Guntur'));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(FilledButton));
      await tester.pumpAndSettle();

      // Verify navigation to interests selection
      expect(find.text('Choose your interests'), findsOneWidget);

      // Select interests (minimum 3)
      await tester.tap(find.text('Politics'));
      await tester.tap(find.text('Sports'));
      await tester.tap(find.text('Technology'));
      await tester.pumpAndSettle();

      // Continue to notification permissions
      await tester.tap(find.byType(FilledButton));
      await tester.pumpAndSettle();

      // Verify navigation to notification permissions
      expect(find.text('Get breaking news alerts'), findsOneWidget);

      // Finish without requesting a fake system permission.
      await tester.tap(find.text('Not now'));
      await tester.pumpAndSettle();

      // Verify navigation to home
      expect(find.text('Way2News'), findsOneWidget);
    });

    testWidgets('Onboarding respects saved preferences',
        (WidgetTester tester) async {
      // Test that saved preferences skip onboarding steps
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            preferencesStorageProvider.overrideWithValue(
              MockPreferencesStorage(
                languageCode: 'en',
                onboardingComplete: true,
                isAuthenticated: true,
              ),
            ),
            appRouterProvider.overrideWithValue(
              GoRouter(
                routes: [
                  GoRoute(
                    path: '/',
                    builder: (context, state) => const SplashPage(),
                  ),
                  GoRoute(
                    path: '/home',
                    builder: (context, state) => const HomePage(),
                  ),
                ],
              ),
            ),
          ],
          child: const MyApp(),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.text('Way2News'), findsOneWidget);

      // Should not show onboarding screens
      expect(find.text('Select your district'), findsNothing);
      expect(find.text('Choose your interests'), findsNothing);
    });

    testWidgets('Onboarding validation - minimum 3 interests required',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appRouterProvider.overrideWithValue(
              GoRouter(
                routes: [
                  GoRoute(
                    path: '/',
                    builder: (context, state) => const SplashPage(),
                  ),
                  GoRoute(
                    path: '/language',
                    builder: (context, state) => const LanguageSelectionPage(),
                  ),
                  GoRoute(
                    path: '/interests',
                    builder: (context, state) => const InterestsSelectionPage(),
                  ),
                ],
              ),
            ),
          ],
          child: const MyApp(),
        ),
      );

      await tester.pumpAndSettle();

      // Navigate to interests selection
      await tester.tap(find.text('English'));
      await tester.pumpAndSettle();

      // Try to continue with only 1 interest selected
      await tester.tap(find.text('Politics'));
      await tester.pumpAndSettle();

      await tester.tap(find.byType(FilledButton));
      await tester.pumpAndSettle();

      // Should show error message
      expect(find.text('Please select at least 3 interests'), findsOneWidget);
    });
  });
}

class MockPreferencesStorage extends MockStorage {
  MockPreferencesStorage({
    String languageCode = 'en',
    bool onboardingComplete = false,
    bool isAuthenticated = false,
  }) : super(
          languageCode: languageCode,
          onboardingComplete: onboardingComplete,
          isAuthenticated: isAuthenticated,
        );
}

class MockStorage extends ChangeNotifier {
  String languageCode;
  bool onboardingComplete;
  bool isAuthenticated;

  MockStorage({
    required this.languageCode,
    required this.onboardingComplete,
    required this.isAuthenticated,
  });
}
