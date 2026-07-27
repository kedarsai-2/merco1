import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import '../helpers/test_harness.dart';

void registerApiContractTests() {
  group('2 · API contracts (Docker gateway)', () {
    setUpAll(() async {
      await BackendFixture.isUp();
      await BackendFixture.hasSeededArticles();
    });

    test('gateway categories endpoint responds', () async {
      if (!await BackendFixture.isUp()) return;
      final res = await http
          .get(Uri.parse('${IntegrationConfig.apiBaseUrl}/categories'));
      expect(res.statusCode, 200);
      expect(jsonDecode(res.body), isA<List<dynamic>>());
    });

    test('districts endpoint responds', () async {
      if (!await BackendFixture.isUp()) return;
      final res = await http
          .get(Uri.parse('${IntegrationConfig.apiBaseUrl}/districts'));
      expect(res.statusCode, 200);
      expect(jsonDecode(res.body), isA<List<dynamic>>());
    });

    test('unauthenticated /users/me is rejected', () async {
      if (!await BackendFixture.isUp()) return;
      final res =
          await http.get(Uri.parse('${IntegrationConfig.apiBaseUrl}/users/me'));
      expect(res.statusCode, greaterThanOrEqualTo(401));
    });

    test('garbage Bearer token is rejected', () async {
      if (!await BackendFixture.isUp()) return;
      final res = await http.get(
        Uri.parse('${IntegrationConfig.apiBaseUrl}/users/me'),
        headers: {'Authorization': 'Bearer not.a.jwt'},
      );
      expect(res.statusCode, greaterThanOrEqualTo(401));
    });

    test('verify without send returns client error (not 500)', () async {
      if (!await BackendFixture.isUp()) return;
      final res = await http.post(
        Uri.parse('${IntegrationConfig.apiBaseUrl}/auth/otp/verify'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': IntegrationConfig.uniqueEmail('no-send'),
          'otp': IntegrationConfig.testOtp,
        }),
      );
      expect(res.statusCode, greaterThanOrEqualTo(400));
      expect(res.statusCode, lessThan(500));
    });

    test('test OTP auth issues JWT tokens and /users/me works', () async {
      if (!await BackendFixture.isUp()) return;

      final email = IntegrationConfig.uniqueEmail('api');
      final tokens = await authenticateViaApi(email);
      expect(tokens['access'], isNotEmpty);
      expect(tokens['refresh'], isNotEmpty);

      final me = await http.get(
        Uri.parse('${IntegrationConfig.apiBaseUrl}/users/me'),
        headers: {'Authorization': 'Bearer ${tokens['access']}'},
      );
      expect(me.statusCode, 200);
    });

    test('published articles list returns seeded stories', () async {
      if (!await BackendFixture.hasSeededArticles()) return;

      final tokens =
          await authenticateViaApi(IntegrationConfig.uniqueEmail('articles'));
      final res = await http.get(
        Uri.parse(
            '${IntegrationConfig.apiBaseUrl}/articles?status=published&limit=20'),
        headers: {'Authorization': 'Bearer ${tokens['access']}'},
      );
      expect(res.statusCode, 200);
      final body = jsonDecode(res.body) as Map<String, dynamic>;
      final ids = (body['articles'] as List)
          .map((a) => (a as Map)['id'] as String)
          .toList();
      expect(ids, contains(SeededArticles.irrigationId));
      expect(ids, contains(SeededArticles.metroId));
    });

    test('article detail by id returns seeded story', () async {
      if (!await BackendFixture.hasSeededArticles()) return;

      final tokens =
          await authenticateViaApi(IntegrationConfig.uniqueEmail('detail'));
      final res = await http.get(
        Uri.parse(
            '${IntegrationConfig.apiBaseUrl}/articles/${SeededArticles.metroId}'),
        headers: {'Authorization': 'Bearer ${tokens['access']}'},
      );
      expect(res.statusCode, 200);
      final body = jsonDecode(res.body) as Map<String, dynamic>;
      expect((body['title'] as String).toLowerCase(), contains('metro'));
    });

    test('search returns empty for unknown query when authenticated', () async {
      if (!await BackendFixture.isUp()) return;

      final anon = await http.get(
        Uri.parse(
          '${IntegrationConfig.apiBaseUrl}/search?q=${Uri.encodeComponent('zzzznotarealquery999')}',
        ),
      );
      if (anon.statusCode == 200) {
        final body = jsonDecode(anon.body) as Map<String, dynamic>;
        expect((body['articles'] as List?)?.length ?? 0, 0);
        return;
      }
      expect([401, 403], contains(anon.statusCode));

      final tokens =
          await authenticateViaApi(IntegrationConfig.uniqueEmail('search-api'));
      final authed = await http.get(
        Uri.parse(
          '${IntegrationConfig.apiBaseUrl}/search?q=${Uri.encodeComponent('zzzznotarealquery999')}',
        ),
        headers: {'Authorization': 'Bearer ${tokens['access']}'},
      );
      expect(authed.statusCode, 200);
      final body = jsonDecode(authed.body) as Map<String, dynamic>;
      expect((body['articles'] as List?)?.length ?? 0, 0);
    });

    test('unauthenticated published article detail is readable', () async {
      if (!await BackendFixture.hasSeededArticles()) return;

      final res = await http.get(
        Uri.parse(
            '${IntegrationConfig.apiBaseUrl}/articles/${SeededArticles.irrigationId}'),
      );
      expect(res.statusCode, 200);
      final body = jsonDecode(res.body) as Map<String, dynamic>;
      expect(body['status'], 'published');
    });
  });
}
