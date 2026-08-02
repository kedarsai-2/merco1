import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_user/core/features/content/domain/entities/content_entities.dart';
import 'package:flutter_user/core/theme/app_theme.dart';
import 'package:flutter_user/l10n/app_localizations.dart';
import 'package:flutter_user/shared/widgets/article/trust_indicator.dart';

Widget _wrap(Widget child) {
  return MaterialApp(
    theme: buildLightTheme(),
    locale: const Locale('en'),
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: child),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('verified source exposes localized semantics', (tester) async {
    await tester.pumpWidget(
      _wrap(const TrustIndicator(state: VerificationState.verifiedSource)),
    );

    expect(find.byIcon(Icons.verified_rounded), findsOneWidget);
    expect(
      tester.getSemantics(find.byType(TrustIndicator)),
      matchesSemantics(label: 'Verified source'),
    );
  });

  testWidgets('disputed source exposes caution semantics', (tester) async {
    await tester.pumpWidget(
      _wrap(const TrustIndicator(state: VerificationState.disputed)),
    );

    expect(find.byIcon(Icons.report_problem_rounded), findsOneWidget);
    expect(
      tester.getSemantics(find.byType(TrustIndicator)),
      matchesSemantics(label: 'Disputed content — read with care'),
    );
  });

  testWidgets('unverified renders nothing', (tester) async {
    await tester.pumpWidget(
      _wrap(const TrustIndicator(state: VerificationState.unverified)),
    );

    expect(find.byType(SizedBox), findsOneWidget);
    expect(find.byIcon(Icons.verified_rounded), findsNothing);
    expect(find.byIcon(Icons.report_problem_rounded), findsNothing);
  });
}
