import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_user/core/storage/storage_providers.dart';
import 'package:flutter_user/features/settings/pages/truthful_settings_page.dart';
import 'package:flutter_user/l10n/app_localizations.dart';
import 'package:flutter_user/l10n/l10n.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('only localized release languages are selectable', () {
    expect(
      AppL10n.supportedLocales.map((locale) => locale.languageCode),
      ['en', 'hi', 'te', 'ta', 'kn', 'ml', 'mr', 'bn', 'gu'],
    );
  });

  testWidgets('settings exposes only functioning release controls at 200%', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    PackageInfo.setMockInitialValues(
      appName: 'NexVaani',
      packageName: 'com.nexvaani.user',
      version: '1.2.3',
      buildNumber: '45',
      buildSignature: '',
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(2)),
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
    await tester.scrollUntilVisible(
      find.text('Appearance'),
      300,
      scrollable: find.byType(Scrollable),
    );
    expect(find.text('Appearance'), findsOneWidget);
    expect(find.text('Language'), findsOneWidget);
    expect(find.text('Notifications'), findsOneWidget);
    expect(find.text('Auto-play'), findsNothing);
    expect(find.text('Parental Control'), findsNothing);
    await tester.scrollUntilVisible(
      find.text('Version 1.2.3 (45)'),
      300,
      scrollable: find.byType(Scrollable),
    );
    expect(find.text('Version 1.2.3 (45)'), findsOneWidget);
  });
}
