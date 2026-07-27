import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_user/app.dart';
import 'package:flutter_user/core/storage/storage_providers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Way2News app renders splash branding', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: const Way2NewsApp(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1300));

    expect(find.text('Way2News'), findsOneWidget);
  });
}
