import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_user/core/features/content/presentation/providers/content_providers.dart';
import 'package:flutter_user/core/network/network_info.dart';
import 'package:flutter_user/core/theme/app_theme.dart';
import 'package:flutter_user/shared/widgets/navigation/app_bottom_nav.dart';
import 'package:flutter_user/shared/widgets/navigation/app_shell.dart';
import 'package:go_router/go_router.dart';

void main() {
  group('Phase 2 shell navigation', () {
    testWidgets('switching tabs preserves branch state and scroll position',
        (tester) async {
      final router = await _pumpShell(tester);

      await tester.drag(
        find.byKey(const ValueKey('Home-list'), skipOffstage: false),
        const Offset(0, -600),
      );
      await tester.pumpAndSettle();
      final before = _probeState(tester, 'Home').offset;
      expect(before, greaterThan(0));

      router.go('/search');
      await tester.pumpAndSettle();
      expect(find.text('Search screen'), findsOneWidget);

      router.go('/home');
      await tester.pumpAndSettle();
      expect(_probeState(tester, 'Home').offset, before);
    });

    testWidgets('Android back from a secondary root tab returns to Home',
        (tester) async {
      await _pumpShell(tester, initialLocation: '/search');
      expect(find.text('Search screen'), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(find.text('Home screen'), findsOneWidget);
    });

    testWidgets('deep links open the requested shell destinations',
        (tester) async {
      final router = await _pumpShell(tester);

      for (final entry in {
        '/profile': 'Profile screen',
        '/notifications': 'Alerts screen',
        '/bookmarks': 'Saved screen',
      }.entries) {
        router.go(entry.key);
        await tester.pumpAndSettle();
        expect(find.text(entry.value), findsOneWidget);
      }
    });

    testWidgets('keyboard inset does not remove bottom navigation',
        (tester) async {
      tester.view.viewInsets = const FakeViewPadding(bottom: 600);
      addTearDown(tester.view.resetViewInsets);

      await _pumpShell(tester, initialLocation: '/search');
      await tester.tap(find.byKey(const ValueKey('Search-field')));
      await tester.pump();

      expect(find.byType(AppBottomNav), findsOneWidget);
      expect(find.bySemanticsLabel('Search tab'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('renders at small and large phone widths in light and dark',
        (tester) async {
      for (final width in [320.0, 430.0]) {
        tester.view.physicalSize = Size(width * 2, 1688);
        tester.view.devicePixelRatio = 2;
        for (final mode in [ThemeMode.light, ThemeMode.dark]) {
          await _pumpShell(tester, themeMode: mode);
          expect(find.byType(AppBottomNav), findsOneWidget);
          expect(tester.takeException(), isNull);
        }
      }
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
    });

    testWidgets('bottom navigation supports 200 percent text scaling',
        (tester) async {
      await _pumpShell(tester, textScale: 2);

      expect(find.byType(AppBottomNav), findsOneWidget);
      expect(find.bySemanticsLabel('Home tab'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('screen-reader labels expose ordered tab destinations',
        (tester) async {
      final semantics = tester.ensureSemantics();
      try {
        await _pumpShell(tester, unreadCount: 12);

        expect(find.bySemanticsLabel('Home tab'), findsOneWidget);
        expect(find.bySemanticsLabel('Search tab'), findsOneWidget);
        expect(find.bySemanticsLabel('Alerts tab, 12 unread'), findsOneWidget);
        expect(find.bySemanticsLabel('Saved stories tab'), findsOneWidget);
        expect(find.bySemanticsLabel('Profile tab'), findsOneWidget);
      } finally {
        semantics.dispose();
      }
    });

    testWidgets('offline shell banner is global and above tab content',
        (tester) async {
      await _pumpShell(tester, isOnline: false);

      expect(find.text('Offline - showing available stories'), findsOneWidget);
      expect(find.text('Home screen'), findsOneWidget);
    });
  });

  group('Phase 2 bottom navigation states', () {
    testWidgets('selected, disabled, and badged states are readable',
        (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: buildLightTheme(),
            home: Scaffold(
              bottomNavigationBar: AppBottomNav(
                selectedIndex: 2,
                disabledIndexes: const {4},
                unreadNotificationCount: 105,
                onDestinationSelected: (_) {},
              ),
            ),
          ),
        ),
      );

      expect(find.text('Alerts'), findsOneWidget);
      expect(find.text('99+'), findsOneWidget);
      expect(find.bySemanticsLabel('Profile tab'), findsOneWidget);
      expect(tester.getSize(find.byType(InkWell).first).height,
          greaterThanOrEqualTo(48));
    });
  });
}

Future<GoRouter> _pumpShell(
  WidgetTester tester, {
  String initialLocation = '/home',
  ThemeMode themeMode = ThemeMode.light,
  bool isOnline = true,
  int unreadCount = 0,
  double textScale = 1,
}) async {
  final router = _router(initialLocation);
  addTearDown(router.dispose);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        isOnlineProvider.overrideWith((ref) => Stream.value(isOnline)),
        unreadNotificationsCountProvider.overrideWithValue(unreadCount),
      ],
      child: MaterialApp.router(
        theme: buildLightTheme(),
        darkTheme: buildDarkTheme(),
        themeMode: themeMode,
        routerConfig: router,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(textScale),
          ),
          child: AppSystemBars(child: child ?? const SizedBox.shrink()),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return router;
}

GoRouter _router(String initialLocation) {
  return GoRouter(
    initialLocation: initialLocation,
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AppShellScaffold(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (_, __) => const _ProbePage(
                  key: ValueKey('Home-probe'),
                  label: 'Home',
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/search',
                builder: (_, __) => const _ProbePage(
                  key: ValueKey('Search-probe'),
                  label: 'Search',
                  includeField: true,
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/notifications',
                builder: (_, __) => const _ProbePage(
                  key: ValueKey('Alerts-probe'),
                  label: 'Alerts',
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/bookmarks',
                builder: (_, __) => const _ProbePage(
                  key: ValueKey('Saved-probe'),
                  label: 'Saved',
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (_, __) => const _ProbePage(
                  key: ValueKey('Profile-probe'),
                  label: 'Profile',
                ),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}

_ProbePageState _probeState(WidgetTester tester, String label) {
  return tester.state<_ProbePageState>(
    find.byKey(ValueKey('$label-probe'), skipOffstage: false),
  );
}

class _ProbePage extends StatefulWidget {
  const _ProbePage({
    super.key,
    required this.label,
    this.includeField = false,
  });

  final String label;
  final bool includeField;

  @override
  State<_ProbePage> createState() => _ProbePageState();
}

class _ProbePageState extends State<_ProbePage> {
  late final ScrollController controller;

  double get offset => controller.offset;

  @override
  void initState() {
    super.initState();
    controller = ScrollController();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppShellAppBar(title: widget.label),
      body: ListView.builder(
        key: ValueKey('${widget.label}-list'),
        controller: controller,
        itemCount: 40,
        itemBuilder: (context, index) {
          if (index == 0) {
            return Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Text('${widget.label} screen'),
                  if (widget.includeField)
                    const TextField(key: ValueKey('Search-field')),
                ],
              ),
            );
          }
          return SizedBox(
            height: 72,
            child: Center(child: Text('${widget.label} row $index')),
          );
        },
      ),
    );
  }
}
