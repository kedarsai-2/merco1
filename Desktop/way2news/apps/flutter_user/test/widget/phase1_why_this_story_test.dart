import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_user/core/analytics/differentiation_analytics.dart';
import 'package:flutter_user/core/network/dio_client.dart';
import 'package:flutter_user/core/theme/app_theme.dart';
import 'package:flutter_user/l10n/app_localizations.dart';
import 'package:flutter_user/shared/models/feed_reason.dart';
import 'package:flutter_user/shared/widgets/article/why_this_story_sheet.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_user/core/storage/storage_providers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
  });

  Future<void> openSheet(
    WidgetTester tester, {
    required FeedReason reason,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final dio = Dio(BaseOptions(baseUrl: 'http://api.local'));

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          dioProvider.overrideWithValue(dio),
          differentiationAnalyticsProvider.overrideWithValue(
            DifferentiationAnalytics(dio),
          ),
        ],
        child: MaterialApp(
          theme: buildLightTheme(),
          locale: const Locale('en'),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: Consumer(
            builder: (context, ref, _) {
              return Scaffold(
                body: TextButton(
                  onPressed: () => WhyThisStorySheet.show(
                    context: context,
                    ref: ref,
                    reason: reason,
                    articleId: 'story-1',
                    categorySlug: 'politics',
                  ),
                  child: const Text('Open'),
                ),
              );
            },
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
  }

  testWidgets('shows district explanation and location action', (tester) async {
    await openSheet(
      tester,
      reason: const FeedReason(
        reasonCode: FeedReasonCode.selectedDistrict,
        displayParameters: {'districtName': 'Guntur'},
        availableActions: [FeedReasonAction.changeLocation],
      ),
    );

    expect(find.text("Why you're seeing this"), findsOneWidget);
    expect(
      find.text('You selected Guntur as your district'),
      findsOneWidget,
    );
    expect(find.text('Update my location'), findsOneWidget);
  });

  testWidgets('breaking news shows public-importance note and no tune-down actions',
      (tester) async {
    await openSheet(
      tester,
      reason: const FeedReason(
        reasonCode: FeedReasonCode.breakingNews,
        availableActions: [FeedReasonAction.showFewer],
      ),
    );

    expect(
      find.text('This is a breaking news story of public importance'),
      findsOneWidget,
    );
    expect(
      find.text(
        'Important public news may appear regardless of your preferences',
      ),
      findsOneWidget,
    );
    expect(find.text('Show fewer like this'), findsNothing);
  });
}
