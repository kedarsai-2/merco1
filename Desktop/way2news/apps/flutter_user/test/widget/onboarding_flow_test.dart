import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_user/core/constants/app_constants.dart';
import 'package:flutter_user/core/notification/mobile_services.dart';
import 'package:flutter_user/core/storage/storage_providers.dart';
import 'package:flutter_user/features/onboarding/pages/district_selection_page.dart';
import 'package:flutter_user/features/onboarding/pages/interests_selection_page.dart';
import 'package:flutter_user/features/onboarding/pages/language_selection_page.dart';
import 'package:flutter_user/features/onboarding/pages/notification_permissions_page.dart';
import 'package:flutter_user/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<({SharedPreferences preferences, GoRouter router})> _pumpOnboarding(
  WidgetTester tester, {
  required String initialLocation,
  Map<String, Object> initialPreferences = const {},
  Locale locale = const Locale('en'),
  double textScale = 1,
  bool redirectRootToResume = false,
  List<Override> overrides = const [],
}) async {
  SharedPreferences.setMockInitialValues(initialPreferences);
  final preferences = await SharedPreferences.getInstance();
  final router = GoRouter(
    initialLocation: initialLocation,
    redirect: redirectRootToResume
        ? (_, state) {
            if (state.matchedLocation == '/') {
              return PreferencesStorage(preferences).onboardingResumePath;
            }
            return null;
          }
        : null,
    routes: [
      GoRoute(
        path: '/',
        builder: (_, __) => const Scaffold(body: Text('Splash placeholder')),
      ),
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
        builder: (_, __) => const NotificationPermissionsPage(),
      ),
      GoRoute(
        path: '/home',
        builder: (_, __) => const Scaffold(body: Text('Home destination')),
      ),
    ],
  );
  addTearDown(router.dispose);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(preferences),
        ...overrides,
      ],
      child: MaterialApp.router(
        routerConfig: router,
        locale: locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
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
  return (preferences: preferences, router: router);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('language selection persists before continuing to district', (
    tester,
  ) async {
    final harness = await _pumpOnboarding(
      tester,
      initialLocation: '/language',
    );

    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();

    expect(harness.router.state.matchedLocation, '/language');
    expect(PreferencesStorage(harness.preferences).languageCode, 'en');

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(harness.router.state.matchedLocation, '/district');
    expect(
      PreferencesStorage(harness.preferences).onboardingResumePath,
      '/district',
    );
  });

  testWidgets('saved district is selected, persists immediately, and advances',
      (
    tester,
  ) async {
    final harness = await _pumpOnboarding(
      tester,
      initialLocation: '/district',
      initialPreferences: const {'district': 'Guntur'},
    );

    expect(find.text('Required: choose exactly 1 district'), findsOneWidget);
    final continueButton = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Continue'),
    );
    expect(continueButton.onPressed, isNotNull);

    await tester.ensureVisible(find.text('Visakhapatnam'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Visakhapatnam'));
    await tester.pumpAndSettle();
    expect(PreferencesStorage(harness.preferences).district, 'Visakhapatnam');

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(harness.router.state.matchedLocation, '/interests');
  });

  testWidgets('interest minimum, maximum, skip, and progress are intentional', (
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

    expect(find.text('2 selected. Minimum 3, maximum 8.'), findsOneWidget);

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Please select at least 3 interests'), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();

    for (final label in [
      'Entertainment',
      'Technology',
      'Business',
      'Health',
      'Education',
      'Science',
    ]) {
      await tester.ensureVisible(find.text(label));
      await tester.pumpAndSettle();
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
    }
    expect(find.text('8 selected. Minimum 3, maximum 8.'), findsOneWidget);

    await tester.ensureVisible(find.text('Environment'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Environment'));
    await tester.pumpAndSettle();
    expect(find.text('You can select up to 8 interests'), findsOneWidget);
    expect(PreferencesStorage(harness.preferences).interests.length, 8);
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Continue without topics'));
    await tester.pumpAndSettle();
    expect(
      harness.router.state.matchedLocation,
      '/onboarding/notifications',
    );
    expect(PreferencesStorage(harness.preferences).interests, isEmpty);
  });

  testWidgets('Telugu long district labels tolerate 200 percent text', (
    tester,
  ) async {
    await _pumpOnboarding(
      tester,
      initialLocation: '/district',
      locale: const Locale('te'),
      textScale: 2,
    );

    expect(find.text('ఒక జిల్లాను ఎంచుకోండి'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('startup resumes the saved onboarding route', (tester) async {
    await _pumpOnboarding(
      tester,
      initialLocation: '/',
      redirectRootToResume: true,
      initialPreferences: const {
        AppConstants.onboardingCompleteKey: false,
        AppConstants.languageKey: 'en',
        'onboarding_resume_path': '/interests',
      },
    );

    expect(find.text('Choose topics you want easy access to'), findsOneWidget);
  });

  testWidgets('notification prompt waits for the intentional enable action', (
    tester,
  ) async {
    var calls = 0;
    final harness = await _pumpOnboarding(
      tester,
      initialLocation: '/onboarding/notifications',
      overrides: [
        notificationPermissionRequesterProvider.overrideWithValue(() async {
          calls++;
          return NotificationPermissionResult.allowed;
        }),
      ],
    );

    expect(calls, 0);

    await tester.tap(find.text('Enable alerts'));
    await tester.pumpAndSettle();

    expect(calls, 1);
    expect(
      harness.preferences.getBool(PreferencesStorage.notificationsEnabledKey),
      true,
    );
    expect(PreferencesStorage(harness.preferences).onboardingComplete, true);
    expect(harness.router.state.matchedLocation, '/home');
  });

  testWidgets('notification Not now finishes without native permission request',
      (
    tester,
  ) async {
    var calls = 0;
    final harness = await _pumpOnboarding(
      tester,
      initialLocation: '/onboarding/notifications',
      overrides: [
        notificationPermissionRequesterProvider.overrideWithValue(() async {
          calls++;
          return NotificationPermissionResult.allowed;
        }),
      ],
    );

    await tester.tap(find.text('Not now'));
    await tester.pumpAndSettle();

    expect(calls, 0);
    expect(
      harness.preferences.getBool(PreferencesStorage.notificationsEnabledKey),
      false,
    );
    expect(PreferencesStorage(harness.preferences).onboardingComplete, true);
  });

  testWidgets('notification denied and blocked states stay recoverable', (
    tester,
  ) async {
    var calls = 0;
    final denied = await _pumpOnboarding(
      tester,
      initialLocation: '/onboarding/notifications',
      overrides: [
        notificationPermissionRequesterProvider.overrideWithValue(() async {
          calls++;
          return NotificationPermissionResult.denied;
        }),
      ],
    );

    await tester.tap(find.text('Enable alerts'));
    await tester.pumpAndSettle();

    expect(calls, 1);
    expect(denied.router.state.matchedLocation, '/onboarding/notifications');
    expect(PreferencesStorage(denied.preferences).onboardingComplete, false);
    expect(find.textContaining('Alerts are off'), findsOneWidget);
    expect(find.text('Not now'), findsOneWidget);

    calls = 0;
    final blocked = await _pumpOnboarding(
      tester,
      initialLocation: '/onboarding/notifications',
      initialPreferences: const {
        PreferencesStorage.notificationPermissionRequestedKey: true,
      },
      overrides: [
        notificationPermissionRequesterProvider.overrideWithValue(() async {
          calls++;
          return NotificationPermissionResult.denied;
        }),
      ],
    );

    await tester.tap(find.text('Enable alerts'));
    await tester.pumpAndSettle();

    expect(calls, 1);
    expect(blocked.router.state.matchedLocation, '/onboarding/notifications');
    expect(PreferencesStorage(blocked.preferences).onboardingComplete, false);
    expect(find.textContaining('blocked in system settings'), findsOneWidget);
    expect(find.text('Not now'), findsOneWidget);
  });
}
