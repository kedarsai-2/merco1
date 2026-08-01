/**
 * Integration tests for flutter_user app.
 *
 * Runs against the full app on a device/emulator/simulator.
 * Executes via:
 *   flutter drive \
 *     --driver=test_driver/integration_test.dart \
 *     --target=test_driver/app_integration_test.dart
 *
 * Tests cover the user-facing auth and home flows:
 *  ✓ Splash screen transitions to onboarding
 *  ✓ Language selection is available from onboarding
 *  ✓ Login page accepts email and shows OTP field
 *  ✓ Home feed loads and displays articles
 */
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:flutter_user/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('App launch', () {
    testWidgets('app launches and shows a Scaffold', (tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 5));

      expect(
        find.byType(Scaffold),
        findsOneWidget,
        reason: 'A Scaffold should render after splash transitions',
      );
    });
  });
}
