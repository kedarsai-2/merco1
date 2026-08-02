import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_user/core/features/content/data/api_content_repository.dart';

/// Regression coverage for live-backend category resolution.
///
/// The repository used to resolve an article's category purely against
/// `SampleContentCatalog` (ids `'1'`..`'6'`) and seeded demo metadata. Against
/// a real deployment — which issues UUID category ids — nothing ever matched,
/// so every live article rendered as the generic "News" category and the
/// slug→id lookup that powers category chips always returned `null`, silently
/// dropping the filter and serving the unfiltered feed.
void main() {
  late Dio dio;
  late _ScriptedAdapter adapter;

  setUp(() {
    adapter = _ScriptedAdapter();
    dio = Dio(BaseOptions(baseUrl: 'http://api.local'))
      ..httpClientAdapter = adapter;
  });

  const politicsId = '7f1d5b64-1c2e-4f7a-9c3d-8b1f2e4a6c90';
  const sportsId = '2b9e7c31-55aa-4de1-8f02-6c3b9a17d4e5';

  String categoriesBody() => jsonEncode([
        {'id': politicsId, 'name': 'State Politics', 'slug': 'state-politics'},
        {'id': sportsId, 'name': 'Sports', 'slug': 'sports'},
      ]);

  group('category name resolution', () {
    test('uses the category name the article payload carries', () async {
      adapter.respondWith(
        '/articles/live-1',
        jsonEncode({
          'id': 'live-1',
          'title': 'Assembly clears budget',
          'categoryId': politicsId,
          'categoryName': 'State Politics',
          'categorySlug': 'state-politics',
        }),
      );
      final repo = ApiContentRepository(dio);

      final result = await repo.getArticleById('live-1');

      result.fold(
        (failure) => fail('Expected an article, got $failure'),
        (article) {
          expect(article.categoryName, 'State Politics');
          expect(article.categorySlug, 'state-politics');
          expect(article.categoryId, politicsId);
        },
      );
    });

    test(
        'resolves a UUID categoryId against categories fetched from /categories',
        () async {
      adapter.respondWith('/categories', categoriesBody());
      adapter.respondWith(
        '/articles/live-2',
        jsonEncode({
          'id': 'live-2',
          'title': 'Ranji final day',
          'categoryId': sportsId,
        }),
      );
      final repo = ApiContentRepository(dio);

      await repo.getCategories();
      final result = await repo.getArticleById('live-2');

      result.fold(
        (failure) => fail('Expected an article, got $failure'),
        (article) {
          expect(article.categoryName, 'Sports');
          expect(article.categorySlug, 'sports');
        },
      );
    });

    test('falls back to a nested category object when present', () async {
      adapter.respondWith(
        '/articles/live-3',
        jsonEncode({
          'id': 'live-3',
          'title': 'Harvest prices rise',
          'category': {'id': 'c-9', 'name': 'Agriculture', 'slug': 'agri'},
        }),
      );
      final repo = ApiContentRepository(dio);

      final result = await repo.getArticleById('live-3');

      result.fold(
        (failure) => fail('Expected an article, got $failure'),
        (article) {
          expect(article.categoryName, 'Agriculture');
          expect(article.categorySlug, 'agri');
        },
      );
    });

    test('derives a slug when the payload names a category without one',
        () async {
      adapter.respondWith(
        '/articles/live-4',
        jsonEncode({
          'id': 'live-4',
          'title': 'Museum reopens',
          'categoryName': 'Arts & Culture',
        }),
      );
      final repo = ApiContentRepository(dio);

      final result = await repo.getArticleById('live-4');

      result.fold(
        (failure) => fail('Expected an article, got $failure'),
        (article) => expect(article.categorySlug, 'arts-culture'),
      );
    });
  });

  group('category chip filtering', () {
    test('sends the backend category id for a slug published by /categories',
        () async {
      adapter.respondWith('/categories', categoriesBody());
      adapter.respondWith('/feed', '{"articles":[]}');
      final repo = ApiContentRepository(dio);

      await repo.getCategories();
      await repo.getFeed(categorySlug: 'state-politics');

      final query = adapter.requestFor('/feed')!.queryParameters;
      expect(query['categoryId'], politicsId);
      expect(query['feedType'], 'category');
    });

    test('still omits the filter for sample-catalog-only slugs', () async {
      adapter.respondWith('/feed', '{"articles":[]}');
      final repo = ApiContentRepository(dio);

      // No /categories call yet, so only the sample catalog knows this slug —
      // and its numeric ids must never be sent to a real API.
      await repo.getFeed(categorySlug: 'politics');

      final query = adapter.requestFor('/feed')!.queryParameters;
      expect(query.containsKey('categoryId'), isFalse);
      expect(query.containsKey('feedType'), isFalse);
    });

    test('omits the filter for the "all" pseudo-category', () async {
      adapter.respondWith('/categories', categoriesBody());
      adapter.respondWith('/feed', '{"articles":[]}');
      final repo = ApiContentRepository(dio);

      await repo.getCategories();
      await repo.getFeed(categorySlug: 'all');

      final query = adapter.requestFor('/feed')!.queryParameters;
      expect(query.containsKey('categoryId'), isFalse);
      expect(query.containsKey('feedType'), isFalse);
    });
  });

  group('demo seed metadata never overrides live payload values', () {
    // A docker-seeded id. Demo metadata may fill blanks, but anything the
    // backend actually sent wins — otherwise a live article that reused one
    // of these ids would render a stranger's image, byline, and summary.
    const seededId = 'aaaaaaaa-1111-4111-8111-111111111111';

    test('payload image, author, region, and summary take precedence',
        () async {
      adapter.respondWith(
        '/articles/$seededId',
        jsonEncode({
          'id': seededId,
          'title': 'Real headline from the API',
          'imageUrl': 'https://cdn.nexvaani.com/real.jpg',
          'authorName': 'Real Reporter',
          'regionName': 'Visakhapatnam',
          'aiSummary': 'Real summary from the API.',
          'categoryName': 'Business',
        }),
      );
      final repo = ApiContentRepository(dio);

      final result = await repo.getArticleById(seededId);

      result.fold(
        (failure) => fail('Expected an article, got $failure'),
        (article) {
          expect(article.imageUrl, 'https://cdn.nexvaani.com/real.jpg');
          expect(article.authorName, 'Real Reporter');
          expect(article.regionName, 'Visakhapatnam');
          expect(article.aiSummary, 'Real summary from the API.');
          expect(article.categoryName, 'Business');
        },
      );
    });

    test('demo metadata still fills fields the payload omits', () async {
      adapter.respondWith(
        '/articles/$seededId',
        jsonEncode({'id': seededId, 'title': 'Seeded story'}),
      );
      final repo = ApiContentRepository(dio);

      final result = await repo.getArticleById(seededId);

      result.fold(
        (failure) => fail('Expected an article, got $failure'),
        (article) {
          expect(article.categoryName, 'Politics');
          expect(article.authorName, 'R. Venkatesh');
        },
      );
    });
  });
}

class _ScriptedAdapter implements HttpClientAdapter {
  final Map<String, String> _bodies = {};
  final List<RequestOptions> calls = [];

  void respondWith(String path, String body) => _bodies[path] = body;

  RequestOptions? requestFor(String path) {
    for (final call in calls.reversed) {
      if (call.path == path) return call;
    }
    return null;
  }

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    calls.add(options);
    return ResponseBody.fromString(
      _bodies[options.path] ?? '{}',
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
