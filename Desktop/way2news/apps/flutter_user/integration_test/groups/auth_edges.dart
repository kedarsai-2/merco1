import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import '../helpers/test_harness.dart';

void registerAuthEdgeTests() {
  group('1 · Auth edge cases (unauthenticated)', () {
    testWidgets('fresh session shows language onboarding', (tester) async {
      await launchFreshApp(tester);
      await pumpUntilFound(tester, find.text('Choose your language'));
      expect(
          find.text('Read news in your preferred language.'), findsOneWidget);
    });

    testWidgets('onboarding language tap reaches home as guest',
        (tester) async {
      await launchFreshApp(tester);
      await completeOnboarding(tester);
      expect(find.text('Way2News'), findsOneWidget);
      expect(find.text('Home'), findsWidgets);
    });

    testWidgets('login rejects empty email', (tester) async {
      await launchFreshApp(tester);
      await completeOnboarding(tester, goToLogin: true);

      await tester.tap(find.text('Continue'));
      await pumpFrames(tester);
      expect(find.text('Enter a valid email'), findsOneWidget);
    });

    testWidgets('login rejects malformed email (no @)', (tester) async {
      await launchFreshApp(tester);
      await completeOnboarding(tester, goToLogin: true);

      await tester.enterText(find.byType(TextFormField).first, 'not-an-email');
      await tester.tap(find.text('Continue'));
      await pumpFrames(tester);
      expect(find.text('Enter a valid email'), findsOneWidget);
    });

    testWidgets('login accepts thin email with @ without crashing',
        (tester) async {
      await launchFreshApp(tester);
      await completeOnboarding(tester, goToLogin: true);

      await tester.enterText(find.byType(TextFormField).first, 'almost@');
      await tester.pump();
      expect(find.text('Sign in'), findsWidgets);
    });

    testWidgets('OTP page rejects short codes', (tester) async {
      if (!await BackendFixture.isUp()) return;

      await launchFreshApp(tester);
      await completeOnboarding(tester, goToLogin: true);

      final email = IntegrationConfig.uniqueEmail('otp-short');
      await openOtpScreen(tester, email: email);

      await tester.enterText(find.byType(TextFormField).first, '123');
      await tester.tap(find.text('Verify'));
      await pumpFrames(tester);
      expect(find.text('Enter the 6-digit code'), findsOneWidget);
    });

    testWidgets('OTP page rejects wrong code and stays on verify screen',
        (tester) async {
      if (!await BackendFixture.isUp()) return;

      await launchFreshApp(tester);
      await completeOnboarding(tester, goToLogin: true);

      final email = IntegrationConfig.uniqueEmail('otp-wrong');
      await openOtpScreen(tester, email: email);

      final bad = await http.post(
        Uri.parse('${IntegrationConfig.apiBaseUrl}/auth/otp/verify'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'otp': '000000'}),
      );
      expect(bad.statusCode, greaterThanOrEqualTo(400));
      expect(bad.statusCode, lessThan(500));

      await tester.enterText(find.byType(TextFormField).first, '000000');
      await tester.tap(find.text('Verify'));
      await pumpFrames(tester, maxDuration: const Duration(seconds: 5));
      expect(find.text('Verify code'), findsOneWidget);
      expect(find.text('Home'), findsNothing);
    });

    testWidgets('guest can browse home feed without signing in',
        (tester) async {
      await launchFreshApp(tester);
      await completeOnboarding(tester);
      expect(find.text('Way2News'), findsOneWidget);
      expect(find.text('Sign in'), findsNothing);
    });

    testWidgets('continue as guest from login reaches home', (tester) async {
      await launchFreshApp(tester);
      await completeOnboarding(tester, goToLogin: true);

      await tester.tap(find.text('Continue as guest'));
      await pumpUntilHomeShell(tester);
    });
  });

  group('3 · Full UI OTP login (happy path)', () {
    setUpAll(() async {
      await BackendFixture.isUp();
      await BackendFixture.hasSeededArticles();
    });

    testWidgets('email → OTP → home with test code', (tester) async {
      if (!await BackendFixture.isUp()) return;

      await launchFreshApp(tester);
      await completeOnboarding(tester, goToLogin: true);

      final email = IntegrationConfig.uniqueEmail('ui-login');
      await openOtpScreen(tester, email: email);

      await tester.enterText(
        find.byType(TextFormField).first,
        IntegrationConfig.testOtp,
      );
      await tester.tap(find.text('Verify'));
      await pumpUntilHomeShell(tester);
      expect(find.text('Home'), findsWidgets);
    });
  });
}
