import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_user/core/analytics/differentiation_analytics.dart';
import 'package:flutter_user/core/features/content/domain/entities/content_entities.dart';
import 'package:flutter_user/core/network/dio_client.dart';
import 'package:flutter_user/core/theme/app_theme.dart';
import 'package:flutter_user/l10n/app_localizations.dart';
import 'package:flutter_user/shared/widgets/article/local_impact_section.dart';

Widget _wrap(Widget child, {required Dio dio}) {
  return ProviderScope(
    overrides: [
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
      home: Scaffold(body: SingleChildScrollView(child: child)),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('renders section heading and active impact title', (tester) async {
    final dio = Dio(BaseOptions(baseUrl: 'http://api.local'));
    final impact = LocalImpact(
      id: 'impact-1',
      impactType: ImpactType.serviceInterruption,
      status: ImpactStatus.confirmed,
      title: 'Water supply paused in Ward 12',
      verifiedAt: DateTime.now().subtract(const Duration(hours: 2)),
      expiresAt: DateTime.now().add(const Duration(days: 2)),
    );

    await tester.pumpWidget(
      _wrap(
        LocalImpactSection(impacts: [impact], articleId: 'story-1'),
        dio: dio,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Local Impact'), findsOneWidget);
    expect(find.text('Water supply paused in Ward 12'), findsOneWidget);
  });
}
