@Tags(['accessibility'])
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_user/core/design_system/design_system.dart';
import 'package:flutter_user/core/theme/app_theme.dart';
import 'package:flutter_user/shared/widgets/feedback/loading_widgets.dart';

double _contrastRatio(Color foreground, Color background) {
  final lighter = foreground.computeLuminance() > background.computeLuminance()
      ? foreground
      : background;
  final darker = foreground == lighter ? background : foreground;
  return (lighter.computeLuminance() + 0.05) /
      (darker.computeLuminance() + 0.05);
}

void main() {
  test('semantic color pairs meet WCAG AA for normal text', () {
    expect(_contrastRatio(AppColors.onPrimary, AppColors.brand),
        greaterThanOrEqualTo(4.5));
    expect(_contrastRatio(Colors.white, AppColors.danger),
        greaterThanOrEqualTo(4.5));
    expect(_contrastRatio(Colors.white, AppColors.warning),
        greaterThanOrEqualTo(4.5));
    expect(_contrastRatio(AppColors.onSurfaceMuted, Colors.white),
        greaterThanOrEqualTo(4.5));

    final darkScheme = buildDarkTheme().colorScheme;
    expect(
      _contrastRatio(darkScheme.onPrimary, darkScheme.primary),
      greaterThanOrEqualTo(4.5),
    );
  });

  testWidgets('AppButton activates from the keyboard and exposes loading',
      (tester) async {
    var presses = 0;
    final semantics = tester.ensureSemantics();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppButton(
            label: 'Continue',
            onPressed: () => presses++,
          ),
        ),
      ),
    );

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(presses, 1);

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: AppButton(
            label: 'Continue',
            onPressed: null,
            isLoading: true,
          ),
        ),
      ),
    );
    expect(find.bySemanticsLabel('Continue'), findsOneWidget);
    final node = tester.getSemantics(find.bySemanticsLabel('Continue'));
    expect(node.value, 'Loading');
    semantics.dispose();
  });

  testWidgets('AppDialog.confirm returns once without popping its page',
      (tester) async {
    bool? result;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => Column(
              children: [
                const Text('Host page'),
                TextButton(
                  onPressed: () async {
                    result = await AppDialog.confirm(
                      context: context,
                      title: 'Remove item?',
                    );
                  },
                  child: const Text('Open'),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();

    expect(result, isTrue);
    expect(find.text('Host page'), findsOneWidget);
    expect(find.text('Remove item?'), findsNothing);
  });

  testWidgets('AppSnackbar announces its message and labels dismissal',
      (tester) async {
    final semantics = tester.ensureSemantics();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => AppSnackbar.show(
                context,
                message: 'Saved',
                showClose: true,
              ),
              child: const Text('Show'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Show'));
    await tester.pump(const Duration(milliseconds: 500));
    final liveMessage =
        tester.widgetList<Semantics>(find.byType(Semantics)).any(
              (widget) =>
                  widget.properties.liveRegion == true &&
                  widget.properties.label == 'Saved',
            );
    expect(liveMessage, isTrue);
    expect(find.text('Dismiss'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('AppLoadingView exposes a live loading label', (tester) async {
    final semantics = tester.ensureSemantics();

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: AppLoadingView(message: 'Loading stories')),
      ),
    );

    expect(find.bySemanticsLabel('Loading stories'), findsOneWidget);
    semantics.dispose();
  });
}
