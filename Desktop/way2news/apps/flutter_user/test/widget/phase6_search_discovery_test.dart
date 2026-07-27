import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_user/core/database/database_service.dart';
import 'package:flutter_user/core/error/failures.dart';
import 'package:flutter_user/core/features/content/domain/entities/content_entities.dart';
import 'package:flutter_user/core/features/content/presentation/providers/content_providers.dart';
import 'package:flutter_user/core/storage/storage_providers.dart';
import 'package:flutter_user/core/theme/app_theme.dart';
import 'package:flutter_user/features/search/pages/search_page.dart';
import 'package:flutter_user/shared/models/article_preview.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/fake_content_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('initial discovery uses real recents and configured sources only',
      (tester) async {
    final db = FakeSearchDatabaseService(['rain update', 'ఎన్నికలు']);

    await _pumpSearch(
      tester,
      database: db,
      district: 'Guntur',
      content: FakeContentRepository(
        categories: const [
          CategoryItem(id: '1', name: 'Politics', slug: 'politics'),
          CategoryItem(id: '2', name: 'వ్యాపారం', slug: 'business'),
        ],
      ),
    );

    expect(find.text('Search news'), findsOneWidget);
    expect(find.text('Recent searches'), findsOneWidget);
    expect(find.text('rain update'), findsOneWidget);
    expect(find.text('ఎన్నికలు'), findsOneWidget);
    expect(find.text('Politics'), findsOneWidget);
    expect(find.text('వ్యాపారం'), findsOneWidget);
    expect(find.text('Guntur'), findsOneWidget);
    expect(
      find.textContaining('Trending topics require a configured source'),
      findsOneWidget,
    );

    await tester.tap(find.byTooltip('Remove recent search').first);
    await tester.pumpAndSettle();
    expect(db.history, ['ఎన్నికలు']);

    await tester.tap(find.text('Clear all'));
    await tester.pumpAndSettle();
    expect(db.history, isEmpty);
    expect(
      find.text('Your searches will appear here after you use Search.'),
      findsOneWidget,
    );
  });

  testWidgets('debounces mixed Telugu input and records intentional search',
      (tester) async {
    final db = FakeSearchDatabaseService();

    await _pumpSearch(
      tester,
      database: db,
      textScale: 2,
      surfaceSize: const Size(320, 720),
      locale: const Locale('te'),
      content: FakeContentRepository(
        searchSuggestionsByQuery: const {
          'గుంటూరు rain': ['గుంటూరు rain alerts'],
        },
        searchResultsByQuery: {
          'గుంటూరు rain': [
            const ArticlePreview(
              id: 'mixed',
              title: 'గుంటూరు rain update',
              excerpt: 'Mixed-script search result summary.',
              categoryName: 'Weather',
              categorySlug: 'weather',
              locationName: 'Guntur',
            ),
          ],
        },
      ),
    );

    await tester.tap(find.byType(TextFormField));
    await tester.enterText(find.byType(TextFormField), 'గుంటూరు rain');
    await tester.pump();

    expect(find.text('Searching as you type...'), findsOneWidget);
    expect(find.text('గుంటూరు rain update'), findsNothing);

    await tester.pump(const Duration(milliseconds: 351));
    await tester.pumpAndSettle();

    expect(find.text('గుంటూరు rain update'), findsOneWidget);
    expect(
      find.bySemanticsLabel('1 search results for గుంటూరు rain'),
      findsOneWidget,
    );

    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();

    expect(db.history, contains('గుంటూరు rain'));
  });

  testWidgets('no result, offline, and server failures use helpful states',
      (tester) async {
    await _pumpSearch(
      tester,
      content: FakeContentRepository(
        searchErrorsByQuery: const {
          'offline': Failure.network(message: 'socket closed'),
          'server': Failure.server(message: 'SQLSTATE raw backend message'),
        },
      ),
    );

    await _runSearch(tester, 'missing');
    expect(find.text('No results for "missing"'), findsOneWidget);
    expect(find.textContaining('Try a shorter phrase'), findsOneWidget);

    await _runSearch(tester, 'offline');
    expect(find.text('No connection'), findsOneWidget);
    expect(find.text('Check your internet and try again.'), findsOneWidget);
    expect(find.textContaining('socket closed'), findsNothing);

    await _runSearch(tester, 'server');
    expect(find.text('Search unavailable'), findsOneWidget);
    expect(
      find.text('We could not load search results. Please try again.'),
      findsOneWidget,
    );
    expect(find.textContaining('SQLSTATE'), findsNothing);
  });

  testWidgets('query and result position survive article navigation',
      (tester) async {
    final articles = List.generate(
      24,
      (index) => ArticlePreview(
        id: 'story-$index',
        title: 'District story $index',
        excerpt: 'Useful local update $index',
        categoryName: 'Districts',
        categorySlug: 'districts',
        locationName: 'Guntur',
      ),
    );
    final result = await _pumpSearch(
      tester,
      content: FakeContentRepository(
        searchResultsByQuery: {'district': articles},
      ),
    );

    await _runSearch(tester, 'district');
    await tester.scrollUntilVisible(
      find.text('District story 10'),
      400,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
    final savedOffset = result.container.read(searchProvider).savedScrollOffset;
    expect(savedOffset, greaterThan(0));

    await tester.tap(find.text('District story 10'));
    await tester.pumpAndSettle();
    expect(find.text('Article story-10'), findsOneWidget);

    result.router.pop();
    await tester.pumpAndSettle();

    expect(find.widgetWithText(TextFormField, 'district'), findsOneWidget);
    expect(find.text('District story 10'), findsOneWidget);
    expect(
      result.container.read(searchProvider).savedScrollOffset,
      greaterThan(0),
    );
  });
}

Future<_PumpSearchResult> _pumpSearch(
  WidgetTester tester, {
  FakeSearchDatabaseService? database,
  FakeContentRepository? content,
  String? district,
  Locale locale = const Locale('en'),
  double textScale = 1,
  Size surfaceSize = const Size(390, 844),
}) async {
  tester.view.physicalSize = surfaceSize;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  SharedPreferences.setMockInitialValues({
    if (district != null) 'district': district,
    'language_code': locale.languageCode,
  });
  final prefs = await SharedPreferences.getInstance();
  final router = GoRouter(
    initialLocation: '/search',
    routes: [
      GoRoute(
        path: '/search',
        builder: (context, state) => const SearchPage(),
      ),
      GoRoute(
        path: '/article/:id',
        builder: (context, state) {
          final id = Uri.decodeComponent(state.pathParameters['id'] ?? '');
          return Scaffold(body: Center(child: Text('Article $id')));
        },
      ),
    ],
  );
  addTearDown(router.dispose);

  final container = ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      databaseServiceProvider.overrideWithValue(
        database ?? FakeSearchDatabaseService(),
      ),
      contentRepositoryProvider.overrideWithValue(
        content ?? FakeContentRepository(),
      ),
      bookmarksRepositoryProvider.overrideWithValue(FakeBookmarksRepository()),
    ],
  );
  addTearDown(container.dispose);

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(
        theme: buildLightTheme(),
        darkTheme: buildDarkTheme(),
        locale: locale,
        routerConfig: router,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(textScale),
          ),
          child: child ?? const SizedBox.shrink(),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return _PumpSearchResult(container: container, router: router);
}

Future<void> _runSearch(WidgetTester tester, String query) async {
  await tester.tap(find.byType(TextFormField));
  await tester.enterText(find.byType(TextFormField), query);
  await tester.testTextInput.receiveAction(TextInputAction.search);
  await tester.pumpAndSettle();
}

class _PumpSearchResult {
  const _PumpSearchResult({required this.container, required this.router});

  final ProviderContainer container;
  final GoRouter router;
}

class FakeSearchDatabaseService extends DatabaseService {
  FakeSearchDatabaseService([List<String>? initialHistory])
      : history = [...?initialHistory];

  final List<String> history;

  @override
  Future<int> addSearchHistory(String query, int resultsCount) async {
    final normalized = query.toLowerCase().trim();
    history.removeWhere((item) => item.toLowerCase().trim() == normalized);
    history.insert(0, normalized);
    return 1;
  }

  @override
  Future<List<String>> getSearchHistory({int limit = 5}) async {
    return history.take(limit).toList(growable: false);
  }

  @override
  Future<void> removeSearchHistory(String query) async {
    final normalized = query.toLowerCase().trim();
    history.removeWhere((item) => item.toLowerCase().trim() == normalized);
  }

  @override
  Future<void> clearSearchHistory() async {
    history.clear();
  }
}
