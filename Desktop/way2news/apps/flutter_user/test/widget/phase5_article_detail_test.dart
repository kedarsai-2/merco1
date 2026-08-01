import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_user/core/error/failures.dart';
import 'package:flutter_user/core/features/content/domain/entities/content_entities.dart';
import 'package:flutter_user/core/features/content/presentation/providers/content_providers.dart';
import 'package:flutter_user/core/network/network_info.dart';
import 'package:flutter_user/core/storage/storage_providers.dart';
import 'package:flutter_user/core/theme/app_theme.dart';
import 'package:flutter_user/features/article/pages/story_detail_page.dart';
import 'package:flutter_user/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/fake_content_repository.dart';

Future<SharedPreferences> _pumpArticle(
  WidgetTester tester, {
  ArticleDetail? article,
  Failure? articleError,
  String articleId = 'phase5-story',
  Brightness brightness = Brightness.light,
  Locale locale = const Locale('en'),
  double textScale = 1,
  Future<bool> Function(Uri uri)? sourceLauncher,
  Size surfaceSize = const Size(390, 844),
}) async {
  tester.view.physicalSize = surfaceSize;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final content = FakeContentRepository(
    articleDetails: article == null ? const {} : {article.id: article},
    articleError: articleError,
  );
  final bookmarks = FakeBookmarksRepository();

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        contentRepositoryProvider.overrideWithValue(content),
        bookmarksRepositoryProvider.overrideWithValue(bookmarks),
        networkInfoProvider.overrideWithValue(_OnlineNetworkInfo()),
        if (sourceLauncher != null)
          articleSourceLauncherProvider.overrideWithValue(sourceLauncher),
      ],
      child: MaterialApp(
        theme: buildLightTheme(),
        darkTheme: buildDarkTheme(),
        themeMode:
            brightness == Brightness.dark ? ThemeMode.dark : ThemeMode.light,
        locale: locale,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(textScale),
          ),
          child: child ?? const SizedBox.shrink(),
        ),
        home: StoryDetailPage(articleId: articleId),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return prefs;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('renders complete editorial metadata only when it exists', (
    tester,
  ) async {
    final article = _article(
      sourceName: 'Civic Desk',
      sourceUrl: 'https://news.example/source/story',
      imageCaption: 'Residents gather near the new water tank.',
      imageAltText: 'A water tank beside a district road',
      updatedAt: DateTime(2026, 7, 27, 14, 30),
    );

    await _pumpArticle(tester, article: article);

    expect(find.text(article.title), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('Source: Civic Desk')), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('Author: Reporter A')), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('Location: Guntur')), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('Published:')), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('Updated:')), findsOneWidget);
    expect(
        find.text('Residents gather near the new water tank.'), findsOneWidget);
    expect(find.bySemanticsLabel('A water tank beside a district road'),
        findsOneWidget);
  });

  testWidgets('does not fabricate missing author, source, media, or trust copy',
      (
    tester,
  ) async {
    final article = _article(
      authorName: null,
      sourceName: null,
      imageUrl: null,
      imageCaption: null,
      imageAltText: null,
    );

    await _pumpArticle(tester, article: article);

    expect(find.text(article.title), findsOneWidget);
    expect(find.textContaining('Author', findRichText: true), findsNothing);
    expect(find.textContaining('Source', findRichText: true), findsNothing);
    expect(find.textContaining('verified', findRichText: true), findsNothing);
    expect(find.byType(Image), findsNothing);
  });

  testWidgets('persists adjustable article text size', (tester) async {
    final prefs = await _pumpArticle(tester, article: _article());

    await tester.tap(find.byIcon(Icons.text_fields_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Text size: Extra large'));
    await tester.pumpAndSettle();

    expect(prefs.getDouble('article_reading_text_scale'), 1.25);
  });

  testWidgets('source link confirms external destination before launch', (
    tester,
  ) async {
    final launches = <Uri>[];
    await _pumpArticle(
      tester,
      article: _article(sourceUrl: 'https://source.example/story-1'),
      sourceLauncher: (uri) async {
        launches.add(uri);
        return true;
      },
    );

    await tester.tap(find.text('Source link'));
    await tester.pumpAndSettle();

    expect(launches, isEmpty);
    expect(find.text('Open external source?'), findsOneWidget);
    expect(find.textContaining('source.example'), findsOneWidget);
    expect(
        find.textContaining('https://source.example/story-1'), findsOneWidget);

    await tester.tap(find.text('Open source'));
    await tester.pumpAndSettle();
    expect(launches.single.toString(), 'https://source.example/story-1');
  });

  testWidgets('long Telugu content at 200 percent remains scrollable', (
    tester,
  ) async {
    final longTelugu = List.filled(
      80,
      'గుంటూరు జిల్లాలో తాగునీటి సరఫరాపై అధికారులు సమీక్ష నిర్వహించారు.',
    ).join('\n\n');

    await _pumpArticle(
      tester,
      article: _article(
        title: 'జిల్లా తాగునీటి పనులపై సమీక్ష',
        content: longTelugu,
        imageUrl: null,
      ),
      locale: const Locale('te'),
      textScale: 2,
      surfaceSize: const Size(320, 568),
    );

    expect(tester.takeException(), isNull);
    expect(find.byType(CustomScrollView), findsOneWidget);

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -500));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets('handles missing body and malformed media without clipping', (
    tester,
  ) async {
    await _pumpArticle(
      tester,
      article: _article(
        content: '<p>  </p>',
        imageUrl: 'not a usable image url',
      ),
    );

    expect(find.text('Story text is unavailable for this article.'),
        findsOneWidget);
    expect(find.byType(Image), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('renders not found, offline, and server error states', (
    tester,
  ) async {
    await _pumpArticle(tester);
    expect(find.text("This story isn't available anymore."), findsOneWidget);

    await _pumpArticle(
      tester,
      articleError: const Failure.network(),
    );
    expect(find.text('No connection'), findsOneWidget);

    await _pumpArticle(
      tester,
      articleError: const Failure.server(),
    );
    expect(find.text('Server error'), findsOneWidget);
  });

  testWidgets('save, share, report, and screen reader landmarks are present', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();

    await _pumpArticle(tester, article: _article());

    expect(find.text('Save'), findsOneWidget);
    expect(find.text('Share'), findsOneWidget);
    expect(find.text('Report'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('Article body')), findsOneWidget);

    await tester.tap(find.text('Report'));
    await tester.pumpAndSettle();
    expect(find.text('Report story'), findsOneWidget);
    semantics.dispose();
  });
}

ArticleDetail _article({
  String id = 'phase5-story',
  String title =
      'District water board approves repairs after residents report low supply',
  String content =
      'Residents reported low water pressure for three days.\n\nOfficials said repair work will begin tonight and continue ward by ward.',
  String? excerpt = 'Repair work will begin tonight in affected wards.',
  String categoryName = 'Local News',
  String categorySlug = 'local',
  String? regionName = 'Guntur',
  String? imageUrl = 'https://images.example/water.jpg',
  String? authorName = 'Reporter A',
  String? sourceName,
  String? sourceUrl,
  String? imageCaption,
  String? imageAltText,
  DateTime? updatedAt,
}) {
  return ArticleDetail(
    id: id,
    title: title,
    slug: 'district-water-board-repairs',
    excerpt: excerpt,
    content: content,
    categoryId: 'local',
    categoryName: categoryName,
    categorySlug: categorySlug,
    regionName: regionName,
    imageUrl: imageUrl,
    authorName: authorName,
    sourceName: sourceName,
    sourceUrl: sourceUrl,
    imageCaption: imageCaption,
    imageAltText: imageAltText,
    publishedAt: DateTime(2026, 7, 27, 9, 15),
    updatedAt: updatedAt,
  );
}

class _OnlineNetworkInfo implements NetworkInfo {
  @override
  Stream<bool> get connectionStream async* {
    yield true;
  }

  @override
  Future<bool> get isConnected async => true;
}
