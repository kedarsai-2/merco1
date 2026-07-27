import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_user/core/theme/app_theme.dart';
import 'package:flutter_user/features/internal/component_gallery_page.dart';
import 'package:flutter_user/l10n/app_localizations.dart';

void main() {
  final cases = [
    (ThemeMode.light, const Locale('en'), 'light_en'),
    (ThemeMode.dark, const Locale('en'), 'dark_en'),
    (ThemeMode.light, const Locale('te'), 'light_te'),
    (ThemeMode.dark, const Locale('te'), 'dark_te'),
  ];

  for (final (mode, locale, name) in cases) {
    testWidgets('Phase 1 component gallery buttons golden $name',
        (tester) async {
      tester.view.physicalSize = const Size(780, 1688);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          locale: locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          theme: buildLightTheme(),
          darkTheme: buildDarkTheme(),
          themeMode: mode,
          home: const ComponentGalleryPage(section: 'buttons'),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));

      await expectLater(
        find.byType(ComponentGalleryPage),
        matchesGoldenFile('goldens/phase1_component_gallery_buttons_$name.png'),
      );
    });
  }
}
