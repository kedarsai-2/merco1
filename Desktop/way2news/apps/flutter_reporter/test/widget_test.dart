import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_reporter/app.dart';
import 'package:flutter_reporter/core/storage/storage_providers.dart';

void main() {
  testWidgets('Reporter app renders login when unauthenticated',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
        child: const ReporterApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Reporter Desk'), findsOneWidget);
    expect(find.text('Send OTP'), findsOneWidget);
    expect(find.text('Dashboard'), findsNothing);
  });
}
