import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_user/core/design_system/design_system.dart';
import 'package:flutter_user/core/theme/app_theme.dart';
import 'package:flutter_user/features/internal/component_gallery_page.dart';
import 'package:flutter_user/l10n/app_localizations.dart';
import 'package:flutter_user/shared/widgets/feedback/empty_state.dart';
import 'package:flutter_user/shared/widgets/feedback/error_widget.dart';
import 'package:flutter_user/shared/widgets/feedback/loading_widgets.dart';

void main() {
  group('Phase 1 theme construction', () {
    test('light and dark themes expose semantic color extensions', () {
      final light = buildLightTheme();
      final dark = buildDarkTheme();

      expect(light.colorScheme.primary, AppColors.primary);
      expect(dark.colorScheme.primary, AppColors.primaryDark);
      expect(light.extension<AppThemeColors>()?.brandForeground,
          AppColors.brandForeground);
      expect(dark.extension<AppThemeColors>()?.surfaceElevated,
          AppColors.surfaceElevatedDark);
    });

    test('contrast-critical semantic pairs meet WCAG AA', () {
      for (final colors in [AppThemeColors.light, AppThemeColors.dark]) {
        final aaPairs = [
          (colors.textPrimary, colors.background),
          (colors.textPrimary, colors.surface),
          (colors.textSecondary, colors.surface),
          (colors.textMuted, colors.surface),
          (colors.textPrimary, colors.surfaceSubtle),
          (colors.error, colors.surface),
          (colors.success, colors.surface),
          (colors.information, colors.surface),
          (colors.onPrimary, colors.primary),
        ];

        for (final (foreground, background) in aaPairs) {
          expect(_contrast(foreground, background), greaterThanOrEqualTo(4.5));
        }
      }
    });

    test('layout and motion tokens match Phase 1 bounds', () {
      expect(AppSpacing.xs, 4);
      expect(AppSpacing.sm, 8);
      expect(AppSpacing.md, 12);
      expect(AppSpacing.base, 16);
      expect(AppSpacing.lg, 20);
      expect(AppSpacing.xl, 24);
      expect(AppSpacing.xxl, 32);
      expect(AppSpacing.xxxl, 40);
      expect(AppRadius.card.topLeft.x, 16);
      expect(AppRadius.button.topLeft.x, inInclusiveRange(10, 12));
      expect(AppRadius.bottomSheet.topLeft.x, 24);
      expect(AppTouchTarget.min, 48);
      expect(AppDurations.fast.inMilliseconds, inInclusiveRange(180, 250));
      expect(AppDurations.page.inMilliseconds, inInclusiveRange(180, 250));
    });
  });

  group('Phase 1 component rendering', () {
    testWidgets('gallery renders component state sections in light English',
        (tester) async {
      await _pumpGallery(
        tester,
        ThemeMode.light,
        const Locale('en'),
        section: 'buttons',
      );

      expect(find.text('Design system'), findsOneWidget);
      expect(find.text('Buttons'), findsWidgets);
      expect(find.byType(AppButton), findsWidgets);

      await _pumpGallery(
        tester,
        ThemeMode.light,
        const Locale('en'),
        section: 'selection',
      );
      expect(find.byType(AppChip), findsWidgets);
      expect(find.byType(AppBadge), findsWidgets);

      await _pumpGallery(
        tester,
        ThemeMode.light,
        const Locale('en'),
        section: 'fields',
      );
      expect(find.byType(AppTextField), findsWidgets);

      await _pumpGallery(
        tester,
        ThemeMode.light,
        const Locale('en'),
        section: 'banners',
      );
      expect(find.byType(AppBanner), findsWidgets);

      await _pumpGallery(
        tester,
        ThemeMode.light,
        const Locale('en'),
        section: 'icons',
      );
      await _scrollTo(tester, 'Icon button states');
      expect(find.byType(AppIconButton), findsWidgets);

      await _pumpGallery(
        tester,
        ThemeMode.light,
        const Locale('en'),
        section: 'feedback',
      );
      expect(find.byType(AppLoadingView), findsWidgets);
      expect(find.byType(AppEmptyState), findsWidgets);
      expect(find.byType(AppErrorView), findsWidgets);
      expect(tester.takeException(), isNull);
    });

    testWidgets('gallery renders Telugu without uppercasing Telugu samples',
        (tester) async {
      await _pumpGallery(
        tester,
        ThemeMode.dark,
        const Locale('te'),
        section: 'selection',
      );

      expect(find.text('డిజైన్ వ్యవస్థ'), findsOneWidget);
      expect(find.text('ఎంచుకుంది'), findsWidgets);
      expect(find.text('బ్రేకింగ్'), findsWidgets);
      expect(find.textContaining('చిన్న ఫోన్'), findsWidgets);
      expect(tester.takeException(), isNull);
    });

    testWidgets('gallery sections render at supported phone widths',
        (tester) async {
      const widths = [320.0, 360.0, 390.0, 430.0];
      const sections = [
        'buttons',
        'selection',
        'fields',
        'banners',
        'icons',
        'feedback',
        'feedbackFull',
      ];

      for (final width in widths) {
        tester.view.physicalSize = Size(width * 2, 1688);
        tester.view.devicePixelRatio = 2;
        for (final section in sections) {
          await _pumpGallery(
            tester,
            ThemeMode.light,
            const Locale('en'),
            section: section,
          );
          expect(
            tester.takeException(),
            isNull,
            reason: 'No overflow at ${width}px for $section',
          );
        }
      }
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
    });

    testWidgets('gallery remains usable at 200 percent text scaling',
        (tester) async {
      tester.view.physicalSize = const Size(640, 1688);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await _pumpGallery(
        tester,
        ThemeMode.dark,
        const Locale('te'),
        textScaleFactor: 2,
        section: 'buttons',
      );

      expect(find.text('డిజైన్ వ్యవస్థ'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('Phase 1 accessibility', () {
    testWidgets('interactive components maintain 48dp touch targets',
        (tester) async {
      await _pumpControls(
        tester,
        Column(
          children: [
            AppButton.primary(label: 'Button', onPressed: () {}),
            AppChip(label: 'Chip', selected: true, onSelected: (_) {}),
            AppIconButton(
              icon: Icons.bookmark_border_rounded,
              semanticLabel: 'Icon',
              onPressed: () {},
            ),
          ],
        ),
      );

      expect(tester.getSize(find.byType(AppButton).first).height,
          greaterThanOrEqualTo(48));
      expect(tester.getSize(find.byType(AppChip).first).height,
          greaterThanOrEqualTo(48));
      final iconSize = tester.getSize(find.byType(AppIconButton).first);
      expect(iconSize.width, greaterThanOrEqualTo(48));
      expect(iconSize.height, greaterThanOrEqualTo(48));
    });

    testWidgets('keyboard focus reaches ordered controls', (tester) async {
      await _pumpControls(
        tester,
        Column(
          children: [
            AppButton.primary(label: 'First', onPressed: () {}),
            AppButton.secondary(label: 'Second', onPressed: () {}),
            AppIconButton(
              icon: Icons.bookmark_border_rounded,
              semanticLabel: 'Third',
              onPressed: () {},
            ),
          ],
        ),
      );

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      final firstFocus = FocusManager.instance.primaryFocus;
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      final secondFocus = FocusManager.instance.primaryFocus;
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      final thirdFocus = FocusManager.instance.primaryFocus;

      expect(firstFocus, isNotNull);
      expect(secondFocus, isNotNull);
      expect(thirdFocus, isNotNull);
      expect(secondFocus, isNot(firstFocus));
      expect(thirdFocus, isNot(secondFocus));
    });

    testWidgets('reduced motion removes button press animation duration',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: buildLightTheme(),
          home: MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: Scaffold(
              body: AppButton.primary(
                label: 'Reduced motion',
                visualState: AppControlState.pressed,
                onPressed: () {},
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(tester.widget<AnimatedScale>(find.byType(AnimatedScale)).duration,
          Duration.zero);
    });
  });
}

Future<void> _scrollTo(WidgetTester tester, String text) async {
  await tester.scrollUntilVisible(
    find.text(text),
    600,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.pump(const Duration(milliseconds: 300));
}

Future<void> _pumpGallery(
  WidgetTester tester,
  ThemeMode mode,
  Locale locale, {
  double textScaleFactor = 1,
  String? section,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      theme: buildLightTheme(),
      darkTheme: buildDarkTheme(),
      themeMode: mode,
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(textScaleFactor),
          ),
          child: child!,
        );
      },
      home: ComponentGalleryPage(section: section),
    ),
  );
  await tester.pump(const Duration(milliseconds: 300));
}

Future<void> _pumpControls(WidgetTester tester, Widget child) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: buildLightTheme(),
      home: Scaffold(
        body: FocusTraversalGroup(
          child: Padding(
            padding: AppSpacing.pagePadding,
            child: child,
          ),
        ),
      ),
    ),
  );
  await tester.pump();
}

double _contrast(Color a, Color b) {
  final lighter = a.computeLuminance() > b.computeLuminance() ? a : b;
  final darker = lighter == a ? b : a;
  return (lighter.computeLuminance() + 0.05) /
      (darker.computeLuminance() + 0.05);
}
