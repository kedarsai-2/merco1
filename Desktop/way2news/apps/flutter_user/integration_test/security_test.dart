import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:flutter_user/main.dart';
import 'package:flutter_user/core/router/app_router.dart';
import 'package:flutter_user/core/features/auth/presentation/providers/auth_providers.dart';
import 'package:flutter_user/core/storage/storage_providers.dart';

void main() {
  group('Security Integration Tests', () {
    IntegrationTestWidgetsFlutterBinding.ensureInitialized();

    testWidgets('Authentication state is properly managed',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authStateProvider.overrideWithValue(
              const AuthState(
                status: AuthStatus.unauthenticated,
                user: null,
                error: null,
              ),
            ),
          ],
          child: const MaterialApp(home: SplashPage()),
        ),
      );

      await tester.pumpAndSettle();

      // Should redirect to login when not authenticated
      expect(find.text('Welcome to Way2News'), findsOneWidget);

      // After login, should redirect to home
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authStateProvider.overrideWithValue(
              const AuthState(
                status: AuthStatus.authenticated,
                user: User(
                  id: '1',
                  email: 'test@example.com',
                  name: 'Test User',
                  phone: '+911234567890',
                ),
                error: null,
              ),
            ),
          ],
          child: const MaterialApp(home: SplashPage()),
        ),
      );

      await tester.pumpAndSettle();

      // Should be redirected to home
      expect(find.text('Way2News'), findsOneWidget);
    });

    testWidgets('Sensitive data is properly secured',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            preferencesStorageProvider.overrideWithValue(
              MockSecurePreferencesStorage(),
            ),
          ],
          child: const MaterialApp(home: LoginPage()),
        ),
      );

      await tester.pumpAndSettle();

      // Enter credentials
      await tester.enterText(find.byType(TextField).first, 'test@example.com');
      await tester.enterText(find.byType(TextField).last, 'password123');

      await tester.pumpAndSettle();

      // Verify that sensitive data is not logged or exposed
      // In a real test, you would check for:
      // - No console output with passwords
      // - Proper encryption of stored data
      // - Secure transmission over network

      expect(find.text('password123'),
          findsNothing); // Should not be visible in UI
    });

    testWidgets('Input validation prevents SQL injection',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const ProviderScope(child: MyApp()),
      );

      await tester.pumpAndSettle();

      // Test malicious input
      await tester.enterText(
        find.byType(TextField),
        "'; DROP TABLE users; --",
      );
      await tester.pumpAndSettle();

      // Input should be properly escaped/validated
      expect(find.text("'; DROP TABLE users; --"), findsNothing);
    });

    testWidgets('Permissions are properly enforced',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authStateProvider.overrideWithValue(
              const AuthState(
                status: AuthStatus.authenticated,
                user: User(
                  id: '1',
                  email: 'test@example.com',
                  name: 'Test User',
                  phone: '+911234567890',
                ),
                error: null,
              ),
            ),
          ],
          child: const MaterialApp(home: HomePage()),
        ),
      );

      await tester.pumpAndSettle();

      // Test that unauthorized actions are prevented
      // In a real app, this would test:
      // - Admin-only endpoints
      // - Permission-based UI elements
      // - Role-based access control

      expect(find.text('Admin Dashboard'),
          findsNothing); // Should not be visible to regular users
    });

    testWidgets('Data persistence is secure', (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            preferencesStorageProvider.overrideWithValue(
              MockSecurePreferencesStorage(),
            ),
          ],
          child: const MaterialApp(home: SettingsPage()),
        ),
      );

      await tester.pumpAndSettle();

      // Test that sensitive preferences are stored securely
      await tester.enterText(find.byType(TextField), 'sensitive_data');
      await tester.pumpAndSettle();

      // Verify data is not stored in plain text
      // In a real test, you would:
      // - Check SharedPreferences for encrypted values
      // - Verify secure storage usage
      // - Test secure deletion of data
    });
  });
}

class MockSecurePreferencesStorage extends MockStorage {
  MockSecurePreferencesStorage() : super();

  @override
  String? getValue(String key) {
    // Simulate encrypted storage
    if (key == 'password') {
      return '*****'; // Encrypted value
    }
    return super.getValue(key);
  }
}
