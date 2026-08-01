import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_user/app.dart' as app;
import 'package:flutter_user/core/constants/app_constants.dart';
import 'package:flutter_user/core/features/auth/presentation/providers/auth_providers.dart';
import 'package:flutter_user/core/router/app_router.dart';
import 'package:flutter_user/core/storage/storage_providers.dart';

/// Stable seeded article ids from `scripts/seed-flutter-user-e2e.sh`.
abstract final class SeededArticles {
  static const irrigationId = 'aaaaaaaa-1111-4111-8111-111111111111';
  static const metroId = 'aaaaaaaa-2222-4222-8222-222222222222';
  static const healthId = 'aaaaaaaa-3333-4333-8333-333333333333';

  static const irrigationTitle = 'State cabinet approves irrigation package';
  static const metroTitle = 'Hyderabad metro Phase 2';
  static const healthTitle = 'Startup accelerator opens applications';
}

/// Integration test configuration — override via `--dart-define`.
abstract final class IntegrationConfig {
  /// Prefer gateway (:8080). Override with `--dart-define=API_BASE_URL=...`.
  static const apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:8081/v1',
  );

  static const testOtp = String.fromEnvironment(
    'OTP_TEST_CODE',
    defaultValue: '123456',
  );

  static const testEmailSuffix = '@integration.nexvaani.test';

  static String uniqueEmail([String prefix = 'runner']) =>
      '$prefix-${DateTime.now().millisecondsSinceEpoch}$testEmailSuffix';
}

/// Shared Docker backend gate — skips UI tests when the stack is offline.
abstract final class BackendFixture {
  static bool? _reachable;
  static bool? _seeded;

  static Future<bool> isUp() async {
    _reachable ??= await isBackendReachable();
    return _reachable!;
  }

  static Future<bool> hasSeededArticles() async {
    if (!await isUp()) return false;
    if (_seeded != null) return _seeded!;

    try {
      final res = await http.get(
        Uri.parse(
            '${IntegrationConfig.apiBaseUrl}/articles?status=published&limit=10'),
      );
      if (res.statusCode != 200) {
        _seeded = false;
        return false;
      }
      final body = jsonDecode(res.body) as Map<String, dynamic>;
      final articles = body['articles'] as List<dynamic>? ?? [];
      final ids = articles.map((a) => (a as Map)['id'] as String).toSet();
      _seeded = ids.contains(SeededArticles.irrigationId) &&
          ids.contains(SeededArticles.metroId);
      return _seeded!;
    } catch (_) {
      _seeded = false;
      return false;
    }
  }

  static void requireUp() {
    expect(
      _reachable,
      isTrue,
      reason: 'Start Docker: docker compose -f docker-compose.prod.yml up -d',
    );
  }

  static void requireSeeded() {
    requireUp();
    expect(
      _seeded,
      isTrue,
      reason: 'Seed articles: bash scripts/seed-flutter-user-e2e.sh',
    );
  }

  /// Clears cached reachability (e.g. after Docker starts mid-run).
  static void reset() {
    _reachable = null;
    _seeded = null;
  }
}

Future<void> resetAppStorage() async {
  SharedPreferences.setMockInitialValues({});
  FlutterSecureStorage.setMockInitialValues({});
  await MemorySecureKeyValueStore.integrationInstance.clear();
  final prefs = await SharedPreferences.getInstance();
  await prefs.clear();
  try {
    const secure = FlutterSecureStorage();
    await secure.deleteAll();
  } catch (_) {
    // Keychain entitlements may be unavailable in desktop/web test runners.
  }
}

Future<SharedPreferences> launchFreshApp(WidgetTester tester) async {
  await resetAppStorage();
  final prefs = await SharedPreferences.getInstance();
  await app.bootstrapApp(prefs: prefs);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
  return prefs;
}

Future<void> pumpUntilFound(
  WidgetTester tester,
  Finder finder, {
  Duration timeout = const Duration(seconds: 30),
  Duration pumpInterval = const Duration(milliseconds: 100),
}) async {
  final deadline = DateTime.now().add(timeout);
  while (DateTime.now().isBefore(deadline)) {
    await tester.pump(pumpInterval);
    if (finder.evaluate().isNotEmpty) return;
  }
  fail('Timed out waiting for $finder');
}

Future<void> pumpUntilGone(
  WidgetTester tester,
  Finder finder, {
  Duration timeout = const Duration(seconds: 30),
}) async {
  final deadline = DateTime.now().add(timeout);
  while (DateTime.now().isBefore(deadline)) {
    await tester.pump(const Duration(milliseconds: 100));
    if (finder.evaluate().isEmpty) return;
  }
  fail('Timed out waiting for $finder to disappear');
}

Future<void> pumpFrames(
  WidgetTester tester, {
  Duration maxDuration = const Duration(seconds: 3),
}) async {
  final deadline = DateTime.now().add(maxDuration);
  while (DateTime.now().isBefore(deadline)) {
    await tester.pump(const Duration(milliseconds: 100));
    if (!tester.binding.hasScheduledFrame) return;
  }
}

Future<void> pumpUntilHomeShell(WidgetTester tester) async {
  await pumpUntilFound(
    tester,
    find.byType(NavigationBar),
    timeout: const Duration(seconds: 60),
  );
}

Future<void> completeOnboarding(WidgetTester tester,
    {bool goToLogin = false}) async {
  await pumpUntilFound(tester, find.text('Choose your language'));
  await tester.tap(find.text('English'));
  await pumpFrames(tester);
  await pumpUntilHomeShell(tester);
  if (goToLogin) {
    await navigateToLogin(tester);
  }
}

Future<void> navigateToRoute(WidgetTester tester, String path) async {
  await tester.pump();
  final container = ProviderScope.containerOf(
    tester.element(find.byType(MaterialApp)),
  );
  container.read(appRouterProvider).go(path);
  await pumpFrames(tester);
  await tester.pump(const Duration(milliseconds: 300));
}

Future<void> navigateToLogin(WidgetTester tester) async {
  if (find.text('Sign in').evaluate().isNotEmpty) return;
  // Home header (with login icon) is off-screen until expanded — use routing.
  await navigateToRoute(tester, '/login');
  await pumpUntilFound(tester, find.text('Sign in'));
}

Future<void> loginWithTestOtp(
  WidgetTester tester, {
  required String email,
}) async {
  await pumpUntilFound(tester, find.text('Sign in'));
  await tester.enterText(find.byType(TextFormField).first, email);
  await tester.tap(find.text('Continue'));
  await pumpUntilFound(tester, find.text('Verify code'));
  await tester.enterText(
    find.byType(TextFormField).first,
    IntegrationConfig.testOtp,
  );
  await tester.tap(find.text('Verify'));
  await pumpUntilHomeShell(tester);
}

Future<void> openOtpScreen(
  WidgetTester tester, {
  required String email,
}) async {
  final send = await http.post(
    Uri.parse('${IntegrationConfig.apiBaseUrl}/auth/otp/send'),
    headers: {'Content-Type': 'application/json'},
    body: jsonEncode({'email': email}),
  );
  expect(send.statusCode, lessThan(400));

  await navigateToRoute(tester, '/otp?email=${Uri.encodeComponent(email)}');
  await pumpUntilFound(tester, find.text('Verify code'));
}

Future<bool> isBackendReachable() async {
  try {
    final uri = Uri.parse('${IntegrationConfig.apiBaseUrl}/categories');
    final response = await http.get(uri).timeout(const Duration(seconds: 5));
    return response.statusCode == 200;
  } catch (_) {
    return false;
  }
}

Future<Map<String, String>> authenticateViaApi(String email) async {
  final base = IntegrationConfig.apiBaseUrl;
  final send = await http.post(
    Uri.parse('$base/auth/otp/send'),
    headers: {'Content-Type': 'application/json'},
    body: jsonEncode({'email': email}),
  );
  if (send.statusCode >= 400) {
    throw StateError('OTP send failed (${send.statusCode}): ${send.body}');
  }

  final verify = await http.post(
    Uri.parse('$base/auth/otp/verify'),
    headers: {'Content-Type': 'application/json'},
    body: jsonEncode({'email': email, 'otp': IntegrationConfig.testOtp}),
  );
  if (verify.statusCode >= 400) {
    throw StateError(
        'OTP verify failed (${verify.statusCode}): ${verify.body}');
  }

  final payload = jsonDecode(verify.body) as Map<String, dynamic>;
  final access = payload['accessToken'] as String;
  final refresh = payload['refreshToken'] as String;

  final me = await http.get(
    Uri.parse('$base/users/me'),
    headers: {'Authorization': 'Bearer $access'},
  );
  if (me.statusCode >= 400) {
    throw StateError('/users/me failed (${me.statusCode}): ${me.body}');
  }
  final user = jsonDecode(me.body) as Map<String, dynamic>;

  return {
    'access': access,
    'refresh': refresh,
    'userId': user['id'] as String,
    'email': user['email'] as String? ?? email,
  };
}

Future<void> seedAuthenticatedPrefs(String email) async {
  final tokens = await authenticateViaApi(email);
  final prefs = await SharedPreferences.getInstance();
  await prefs.setBool(AppConstants.onboardingCompleteKey, true);
  await prefs.setString(AppConstants.languageKey, 'en');
  final storage = TokenStorage(MemorySecureKeyValueStore.integrationInstance);
  await storage.saveTokens(
    accessToken: tokens['access']!,
    refreshToken: tokens['refresh']!,
    userId: tokens['userId'],
  );
}

Future<void> launchAuthenticatedApp(WidgetTester tester, String email) async {
  await resetAppStorage();
  await seedAuthenticatedPrefs(email);
  final prefs = await SharedPreferences.getInstance();
  await app.bootstrapApp(prefs: prefs);
  await tester.pump();
  await pumpUntilHomeShell(tester);
}

Future<void> tapBottomNav(WidgetTester tester, String label) async {
  const paths = {
    'Home': '/home',
    'Search': '/search',
    'Alerts': '/notifications',
    'Saved': '/bookmarks',
    'Profile': '/profile',
  };
  final path = paths[label];
  if (path == null) {
    throw ArgumentError('Unknown tab: $label');
  }
  await navigateToRoute(tester, path);
}

Future<void> waitForSeededFeed(WidgetTester tester) async {
  await pumpUntilFound(
    tester,
    find.textContaining(SeededArticles.irrigationTitle),
    timeout: const Duration(seconds: 45),
  );
}

Future<void> bookmarkFirstSeededStory(WidgetTester tester) async {
  await waitForSeededFeed(tester);
  final bookmark = find.bySemanticsLabel('Bookmark');
  expect(bookmark, findsWidgets);
  await tester.tap(bookmark.first);
  await pumpFrames(tester);
}

Future<void> openSeededStory(
  WidgetTester tester, {
  String titleFragment = SeededArticles.irrigationTitle,
}) async {
  await waitForSeededFeed(tester);
  // Full story is shown in the page-turn feed — no drill-down tap required.
  if (titleFragment != SeededArticles.irrigationTitle) {
    await pumpUntilFound(tester, find.textContaining(titleFragment));
  }
}

Future<void> confirmSignOut(WidgetTester tester) async {
  final container = ProviderScope.containerOf(
    tester.element(find.byType(MaterialApp)),
  );
  await container.read(authStateProvider.notifier).logout();
  await navigateToRoute(tester, '/home');
}
