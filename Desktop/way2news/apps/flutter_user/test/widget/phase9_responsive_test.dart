import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_user/core/design_system/design_system.dart';
import 'package:flutter_user/core/storage/storage_providers.dart';
import 'package:flutter_user/features/settings/pages/truthful_settings_page.dart';
import 'package:flutter_user/l10n/app_localizations.dart';
import 'package:flutter_user/l10n/l10n.dart';

void main() {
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

    testWidgets('Fixed-height buttons, chips and inputs at 200%', (tester) async {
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
                  AppChip(label: 'ट्रेंडिंग', selected: true, onSelected: (_) {}),
                  const AppTextField(label: 'खाता ईमेल', hint: 'name@example.com'),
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
      await tester.pumpWidget(
        ProviderScope(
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

    testWidgets('Bottom-navigation labels across all nine locales', (tester) async {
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
                    BottomNavigationBarItem(icon: const Icon(Icons.home), label: l10n.home),
                    BottomNavigationBarItem(icon: const Icon(Icons.bookmark), label: l10n.bookmarks),
                    BottomNavigationBarItem(icon: const Icon(Icons.settings), label: l10n.settingsTitle),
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
}
