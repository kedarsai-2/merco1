import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_user/core/storage/storage_providers.dart';
import 'package:flutter_user/core/theme/app_theme.dart';
import 'package:flutter_user/features/profile/pages/profile_page.dart';
import 'package:flutter_user/features/settings/pages/truthful_settings_page.dart';
import 'package:flutter_user/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('profile organizes account sections and reflects preferences',
      (tester) async {
    final prefs = await _prefs({
      'language_code': 'te',
      'district': 'Guntur',
      'interests-sports': 'Sports',
      'interests-weather': 'Weather',
      PreferencesStorage.notificationsEnabledKey: true,
    });

    await _pump(tester, prefs: prefs, child: const ProfilePage());

    expect(find.text('Profile'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('News preferences'),
      300,
      scrollable: find.byType(Scrollable),
    );
    expect(find.text('News preferences'), findsOneWidget);
    expect(find.text('తెలుగు'), findsOneWidget);
    expect(find.text('Guntur'), findsWidgets);
    expect(find.text('Sports, Weather'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Notifications'),
      300,
      scrollable: find.byType(Scrollable),
    );
    expect(find.text('Alerts enabled in this app'), findsOneWidget);
    for (final label in ['Appearance', 'Privacy and help', 'Account']) {
      await tester.scrollUntilVisible(
        find.text(label),
        300,
        scrollable: find.byType(Scrollable),
      );
      expect(find.text(label), findsOneWidget);
    }
  });

  testWidgets('settings exposes requested sections and accurate summaries',
      (tester) async {
    final prefs = await _prefs({
      'language_code': 'en',
      'district': 'Krishna',
      'interests-politics': 'Politics',
      PreferencesStorage.notificationsEnabledKey: false,
      'theme_mode': 'dark',
    });

    await _pump(tester, prefs: prefs, child: const ProductionSettingsPage());

    for (final label in ['Profile', 'News preferences']) {
      await tester.scrollUntilVisible(
        find.text(label),
        300,
        scrollable: find.byType(Scrollable),
      );
      expect(find.text(label), findsOneWidget);
    }
    expect(find.text('Krishna'), findsOneWidget);
    expect(find.text('Politics'), findsOneWidget);
    for (final label in ['Notifications', 'Appearance']) {
      await tester.scrollUntilVisible(
        find.text(label),
        300,
        scrollable: find.byType(Scrollable),
      );
      expect(find.text(label), findsOneWidget);
    }
    expect(find.text('Dark'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Privacy'),
      300,
      scrollable: find.byType(Scrollable),
    );
    expect(find.textContaining('Current in-app summary'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Clear temporary data'),
      300,
      scrollable: find.byType(Scrollable),
    );
    expect(find.textContaining('Destructive:'), findsOneWidget);
    for (final label in ['Help', 'Account']) {
      await tester.scrollUntilVisible(
        find.text(label),
        300,
        scrollable: find.byType(Scrollable),
      );
      expect(find.text(label), findsOneWidget);
    }
  });

  testWidgets('district and interests settings update saved preferences',
      (tester) async {
    final prefs = await _prefs({});

    await _pump(tester, prefs: prefs, child: const DistrictSettingsPage());
    await tester.scrollUntilVisible(
      find.text('Kadapa'),
      300,
      scrollable: find.byType(Scrollable),
    );
    await tester.tap(find.text('Kadapa'));
    await tester.pumpAndSettle();
    expect(prefs.getString('district'), 'Kadapa');

    await _pump(tester, prefs: prefs, child: const InterestsSettingsPage());
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Weather'),
      300,
      scrollable: find.byType(Scrollable),
    );
    await tester.ensureVisible(find.text('Weather'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Weather'));
    await tester.pumpAndSettle();
    expect(prefs.getString('interests-weather'), 'Weather');
  });
}

Future<SharedPreferences> _prefs(Map<String, Object> values) async {
  SharedPreferences.setMockInitialValues(values);
  return SharedPreferences.getInstance();
}

Future<void> _pump(
  WidgetTester tester, {
  required SharedPreferences prefs,
  required Widget child,
}) async {
  tester.view.physicalSize = const Size(320, 720);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: buildLightTheme(),
        darkTheme: buildDarkTheme(),
        builder: (context, routeChild) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: const TextScaler.linear(2),
          ),
          child: routeChild ?? const SizedBox.shrink(),
        ),
        home: child,
      ),
    ),
  );
  await tester.pumpAndSettle();
}
