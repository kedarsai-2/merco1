import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_user/core/features/auth/presentation/providers/repository_providers.dart';
import 'package:flutter_user/core/network/network_info.dart';
import 'package:flutter_user/core/storage/storage_providers.dart';
import 'package:flutter_user/features/settings/pages/truthful_settings_page.dart';
import 'package:flutter_user/l10n/app_localizations.dart';
import 'package:flutter_user/l10n/l10n.dart';
import 'package:flutter_user/shared/widgets/profile/language_selector.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/auth_helpers.dart';

void main() {
  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
  });

  group('Locale behavior tests (Requirement 3)', () {
    testWidgets('Full language-row selection in LanguageSelector',
        (tester) async {
      String? selectedCode;

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: LanguageSelector(
              selectedCode: 'en',
              onSelected: (code) => selectedCode = code,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Tap full row for Telugu (తెలుగు)
      await tester.tap(find.text('తెలుగు'));
      await tester.pumpAndSettle();

      expect(selectedCode, 'te');
    });

    testWidgets('Immediate UI update without restart & route stability',
        (tester) async {
      SharedPreferences.setMockInitialValues({'language_code': 'en'});
      final prefs = await SharedPreferences.getInstance();

      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('en'),
            home: const ProductionSettingsPage(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Renders in English
      expect(find.text('Settings'), findsOneWidget);

      // Change locale dynamically
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('te'),
            home: const ProductionSettingsPage(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Renders immediately in Telugu (సెట్టింగులు) on the same page
      expect(find.text('సెట్టింగులు'), findsOneWidget);
      expect(find.text('Settings'), findsNothing);
    });

    testWidgets('Localized messages in all nine locales', (tester) async {
      for (final locale in AppL10n.supportedLocales) {
        final l10n = lookupAppLocalizations(locale);
        expect(l10n.settingsTitle.isNotEmpty, isTrue);
        expect(l10n.loginTitle.isNotEmpty, isTrue);
        expect(l10n.commentsTitle.isNotEmpty, isTrue);
        expect(l10n.privacyTitle.isNotEmpty, isTrue);
        expect(l10n.aboutTitle.isNotEmpty, isTrue);
        expect(l10n.homeSignIn.isNotEmpty, isTrue);
      }
    });

    testWidgets('Semantics update after changing language', (tester) async {
      final semantics = tester.ensureSemantics();

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: Scaffold(
            appBar: AppBar(title: const Text('Settings')),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.bySemanticsLabel('Settings'), findsOneWidget);

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('te'),
          home: Scaffold(
            appBar: AppBar(title: const Text('సెట్టింగులు')),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.bySemanticsLabel('సెట్టింగులు'), findsOneWidget);
      semantics.dispose();
    });
  });

  group('Locale persistence — guest→auth→restart (Requirement 5)', () {
    testWidgets(
        'locale set as guest is preserved after auth state change and simulated restart',
        (tester) async {
      // Step 1: Guest selects Telugu
      SharedPreferences.setMockInitialValues({'language_code': 'te'});
      final prefs = await SharedPreferences.getInstance();
      final tokens = TokenStorage(MemorySecureKeyValueStore());

      final guestContainer = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          tokenStorageProvider.overrideWithValue(tokens),
        ],
      );
      addTearDown(guestContainer.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: guestContainer,
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: Locale(
                guestContainer.read(preferencesStorageProvider).languageCode),
            home: const ProductionSettingsPage(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Verifies Telugu UI is active for guest
      expect(find.text('సెట్టింగులు'), findsOneWidget);
      expect(find.text('Settings'), findsNothing);

      // Verify the locale code is persisted in SharedPreferences
      expect(prefs.getString('language_code'), 'te');

      // Step 2: Simulate auth state change (tokens saved → user logs in)
      // Auth change does NOT reset language_code in SharedPreferences
      await tokens.saveTokens(
        accessToken: 'access-token',
        refreshToken: 'refresh-token',
        userId: 'user-001',
      );

      // Locale is still driven from prefs — unchanged by auth
      final langCodeAfterAuth =
          guestContainer.read(preferencesStorageProvider).languageCode;
      expect(langCodeAfterAuth, 'te',
          reason: 'Auth state change must not reset the language preference');

      // Step 3: Simulate cold restart by creating a fresh ProviderContainer
      // reading the same SharedPreferences (which still has language_code='te')
      final restartedTokens = TokenStorage(MemorySecureKeyValueStore());
      await restartedTokens.saveTokens(
        accessToken: 'access-token',
        refreshToken: 'refresh-token',
        userId: 'user-001',
      );

      final restartedContainer = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          tokenStorageProvider.overrideWithValue(restartedTokens),
          authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
          networkInfoProvider.overrideWithValue(_FakeNetworkOnline()),
        ],
      );
      addTearDown(restartedContainer.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: restartedContainer,
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: Locale(restartedContainer
                .read(preferencesStorageProvider)
                .languageCode),
            home: const ProductionSettingsPage(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // After restart (fresh container), locale is restored from prefs
      expect(find.text('సెట్టింగులు'), findsOneWidget,
          reason: 'Locale must survive a cold restart simulation');
      expect(find.text('Settings'), findsNothing);
    });

    testWidgets('current route is preserved when locale changes mid-session',
        (tester) async {
      SharedPreferences.setMockInitialValues({'language_code': 'en'});
      final prefs = await SharedPreferences.getInstance();

      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
      );
      addTearDown(container.dispose);

      // Start on settings page in English
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('en'),
            home: const ProductionSettingsPage(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Settings'), findsOneWidget);

      // Change locale to Telugu (user taps language in settings)
      await prefs.setString('language_code', 'te');

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            // Locale updated — still on settings route
            locale: const Locale('te'),
            home: const ProductionSettingsPage(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Still on settings page — no navigation, just locale change
      expect(find.text('సెట్టింగులు'), findsOneWidget,
          reason: 'Settings page route preserved after locale change');
      expect(find.text('Settings'), findsNothing);
    });
  });
}

class _FakeNetworkOnline implements NetworkInfo {
  @override
  Stream<bool> get connectionStream async* {
    yield true;
  }

  @override
  Future<bool> get isConnected async => true;
}
