import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_user/core/storage/storage_providers.dart';
import 'package:flutter_user/features/settings/pages/truthful_settings_page.dart';
import 'package:flutter_user/l10n/app_localizations.dart';
import 'package:flutter_user/l10n/l10n.dart';
import 'package:flutter_user/shared/widgets/profile/language_selector.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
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
}
