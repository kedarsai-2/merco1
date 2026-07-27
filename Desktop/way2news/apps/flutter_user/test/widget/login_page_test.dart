/**
 * Widget tests for LoginPage and OtpPage.
 */
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_user/features/auth/pages/login_page.dart';
import 'package:flutter_user/features/auth/pages/otp_page.dart';
import 'package:flutter_user/core/features/auth/presentation/providers/repository_providers.dart';
import 'package:flutter_user/core/storage/storage_providers.dart';
import 'package:flutter_user/core/network/network_info.dart';
import 'package:flutter_user/core/design_system/components/app_button.dart';
import 'package:flutter_user/core/design_system/components/app_text_field.dart';
import 'package:flutter_user/core/error/failures.dart';
import 'package:flutter_user/core/error/typedefs.dart';
import 'package:flutter_user/core/theme/app_theme.dart';
import 'package:flutter_user/l10n/app_localizations.dart';

import '../helpers/auth_helpers.dart';

class _TestNetworkInfo implements NetworkInfo {
  @override
  Future<bool> get isConnected async => true;

  @override
  Stream<bool> get connectionStream async* {}
}

Future<List<Override>> _authOverrides({FakeAuthRepository? repo}) async {
  SharedPreferences.setMockInitialValues({});
  FlutterSecureStorage.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  return [
    authRepositoryProvider.overrideWithValue(repo ?? FakeAuthRepository()),
    tokenStorageProvider.overrideWithValue(
      TokenStorage(FlutterSecureKeyValueStore(const FlutterSecureStorage())),
    ),
    preferencesStorageProvider.overrideWithValue(PreferencesStorage(prefs)),
    networkInfoProvider.overrideWithValue(_TestNetworkInfo()),
    sharedPreferencesProvider.overrideWithValue(prefs),
  ];
}

Future<Widget> _buildLoginApp({FakeAuthRepository? repo}) async {
  final overrides = await _authOverrides(repo: repo);
  final router = GoRouter(
    initialLocation: '/login',
    routes: [
      GoRoute(path: '/login', builder: (_, __) => const LoginPage()),
      GoRoute(
        path: '/otp',
        builder: (_, state) {
          final email = state.uri.queryParameters['email'] ?? kTestEmail;
          return OtpPage(email: Uri.decodeComponent(email));
        },
      ),
      GoRoute(
          path: '/home',
          builder: (_, __) => const Scaffold(body: Text('Home'))),
    ],
  );
  return ProviderScope(
    overrides: overrides,
    child: MaterialApp.router(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: buildLightTheme(),
      routerConfig: router,
    ),
  );
}

Future<Widget> _buildOtpApp({
  required String email,
  FakeAuthRepository? repo,
}) async {
  final overrides = await _authOverrides(repo: repo);
  final router = GoRouter(
    initialLocation: '/otp?email=${Uri.encodeComponent(email)}',
    routes: [
      GoRoute(path: '/login', builder: (_, __) => const LoginPage()),
      GoRoute(
        path: '/otp',
        builder: (_, state) {
          final e = state.uri.queryParameters['email'] ?? email;
          return OtpPage(email: Uri.decodeComponent(e));
        },
      ),
      GoRoute(
          path: '/home',
          builder: (_, __) => const Scaffold(body: Text('Home'))),
    ],
  );
  return ProviderScope(
    overrides: overrides,
    child: MaterialApp.router(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: buildLightTheme(),
      routerConfig: router,
    ),
  );
}

Finder get _emailField => find.byType(AppTextField);
Finder get _continueButton => find.widgetWithText(AppButton, 'Send code');
Finder get _otpField => find.byType(AppTextField);
Finder get _verifyButton => find.widgetWithText(AppButton, 'Verify');

void main() {
  group('LoginPage', () {
    testWidgets('renders email field and Send code button', (tester) async {
      await tester.pumpWidget(await _buildLoginApp());
      await tester.pumpAndSettle();

      expect(_emailField, findsOneWidget);
      expect(find.text('Sign in'), findsOneWidget);
      expect(find.text('Send code'), findsOneWidget);
    });

    testWidgets('shows validation error for invalid email', (tester) async {
      await tester.pumpWidget(await _buildLoginApp());
      await tester.pumpAndSettle();

      await tester.enterText(_emailField, 'not-an-email');
      await tester.tap(_continueButton);
      await tester.pumpAndSettle();

      expect(find.text('Enter a valid email address'), findsOneWidget);
    });

    testWidgets('navigates to OTP on successful send', (tester) async {
      await tester.pumpWidget(await _buildLoginApp());
      await tester.pumpAndSettle();

      await tester.enterText(_emailField, 'user@example.com');
      await tester.tap(_continueButton);
      await tester.pumpAndSettle();

      expect(find.text('Verify code'), findsOneWidget);
    });

    testWidgets('shows error snackbar when sendOtp fails', (tester) async {
      final repo = FakeAuthRepository(
        sendOtpResult:
            const Left(Failure.server(message: 'Service unavailable')),
      );
      await tester.pumpWidget(await _buildLoginApp(repo: repo));
      await tester.pumpAndSettle();

      await tester.enterText(_emailField, 'user@example.com');
      await tester.tap(_continueButton);
      await tester.pumpAndSettle();

      expect(
        find.text(
            'We could not send a sign-in code. Check the email and try again.'),
        findsOneWidget,
      );
    });

    testWidgets('calls sendOtp with entered email', (tester) async {
      final repo = FakeAuthRepository();
      await tester.pumpWidget(await _buildLoginApp(repo: repo));
      await tester.pumpAndSettle();

      await tester.enterText(_emailField, 'user@example.com');
      await tester.tap(_continueButton);
      await tester.pumpAndSettle();

      expect(repo.sentOtps, contains('user@example.com'));
    });
  });

  group('OtpPage', () {
    testWidgets('renders OTP field and Verify button', (tester) async {
      await tester.pumpWidget(await _buildOtpApp(email: kTestEmail));
      await tester.pumpAndSettle();

      expect(_otpField, findsOneWidget);
      expect(find.text('Verify'), findsOneWidget);
      expect(find.text('Resend in 30s'), findsOneWidget);
    });

    testWidgets('shows error when OTP is too short', (tester) async {
      await tester.pumpWidget(await _buildOtpApp(email: kTestEmail));
      await tester.pumpAndSettle();

      await tester.enterText(_otpField, '12345');
      await tester.tap(_verifyButton);
      await tester.pumpAndSettle();

      expect(find.text('Enter the 6-digit code'), findsWidgets);
    });

    testWidgets('verify succeeds with valid OTP', (tester) async {
      await tester.pumpWidget(await _buildOtpApp(email: kTestEmail));
      await tester.pumpAndSettle();

      await tester.enterText(_otpField, kValidOtp);
      await tester.tap(_verifyButton);
      await tester.pumpAndSettle();

      expect(find.text('Home'), findsOneWidget);
    });

    testWidgets('shows error snackbar when verifyOtp fails', (tester) async {
      final repo = FakeAuthRepository(
        verifyOtpResult:
            const Left(Failure.unauthorized(message: 'Invalid code')),
      );
      await tester
          .pumpWidget(await _buildOtpApp(email: kTestEmail, repo: repo));
      await tester.pumpAndSettle();

      await tester.enterText(_otpField, kWrongOtp);
      await tester.tap(_verifyButton);
      await tester.pumpAndSettle();

      expect(
        find.text(
            'That code did not work. Check the latest code and try again.'),
        findsOneWidget,
      );
    });

    testWidgets('resend button triggers sendOtp', (tester) async {
      final repo = FakeAuthRepository();
      await tester
          .pumpWidget(await _buildOtpApp(email: kTestEmail, repo: repo));
      await tester.pumpAndSettle();

      await tester.pump(const Duration(seconds: 31));
      await tester.tap(find.text('Resend code'));
      await tester.pump();

      expect(repo.sentOtps, contains(kTestEmail));
    });
  });
}
