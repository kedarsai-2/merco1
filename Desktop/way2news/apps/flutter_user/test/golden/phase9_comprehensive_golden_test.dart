import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_user/core/design_system/design_system.dart';
import 'package:flutter_user/core/storage/storage_providers.dart';
import 'package:flutter_user/core/theme/app_theme.dart';
import 'package:flutter_user/features/settings/pages/truthful_settings_page.dart';
import 'package:flutter_user/l10n/app_localizations.dart';
import 'package:flutter_user/l10n/l10n.dart';
import 'package:flutter_user/shared/widgets/feedback/empty_state.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    PackageInfo.setMockInitialValues(
      appName: 'NexVaani',
      packageName: 'com.nexvaani.user',
      version: '1.0.0',
      buildNumber: '1',
      buildSignature: '',
    );
  });

  testWidgets('Phase 9 comprehensive golden tests across 9 locales',
      (tester) async {
    final prefs = await SharedPreferences.getInstance();
    final tokens = TokenStorage(MemorySecureKeyValueStore());

    final locales = AppL10n.supportedLocales;

    for (final locale in locales) {
      final langCode = locale.languageCode;

      for (final isDark in [false, true]) {
        final themeMode = isDark ? 'dark' : 'light';
        final theme = isDark ? buildDarkTheme() : buildLightTheme();

        for (final width in [320.0, 390.0]) {
          for (final scale in [1.0, 2.0]) {
            await tester.pumpWidget(
              ProviderScope(
                overrides: [
                  sharedPreferencesProvider.overrideWithValue(prefs),
                  tokenStorageProvider.overrideWithValue(tokens),
                ],
                child: MaterialApp(
                  localizationsDelegates:
                      AppLocalizations.localizationsDelegates,
                  supportedLocales: AppLocalizations.supportedLocales,
                  locale: locale,
                  theme: theme,
                  home: MediaQuery(
                    data: MediaQueryData(textScaler: TextScaler.linear(scale)),
                    child: SizedBox(
                      width: width,
                      height: 700,
                      child: const ProductionSettingsPage(),
                    ),
                  ),
                ),
              ),
            );
            await tester.pumpAndSettle();

            final goldenName =
                'goldens/settings_${langCode}_${themeMode}_w${width.toInt()}_s${scale.toInt()}.png';
            await expectLater(
              find.byType(ProductionSettingsPage),
              matchesGoldenFile(goldenName),
            );
          }
        }
      }
    }
  });

  testWidgets('Phase 9 offline/error state golden tests across 9 locales',
      (tester) async {
    for (final locale in AppL10n.supportedLocales) {
      final langCode = locale.languageCode;
      for (final isDark in [false, true]) {
        final themeMode = isDark ? 'dark' : 'light';
        final theme = isDark ? buildDarkTheme() : buildLightTheme();

        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: locale,
            theme: theme,
            home: Scaffold(
              body: Center(
                child: AppEmptyState(
                  title: lookupAppLocalizations(locale).offline,
                  message: lookupAppLocalizations(locale).error,
                  icon: Icons.wifi_off_rounded,
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final goldenName = 'goldens/offline_${langCode}_${themeMode}.png';
        await expectLater(
          find.byType(Scaffold),
          matchesGoldenFile(goldenName),
        );
      }
    }
  });
}
