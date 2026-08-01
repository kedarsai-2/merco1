import 'dart:async';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_user/core/features/content/data/api_content_repository.dart';

void main() {
  late Dio dio;
  late _CapturingAdapter adapter;

  setUp(() {
    adapter = _CapturingAdapter();
    dio = Dio(BaseOptions(baseUrl: 'http://api.local'))
      ..httpClientAdapter = adapter;
  });

  test('getFeed sends no personalization params when none are provided',
      () async {
    final repo = ApiContentRepository(dio);

    await repo.getFeed();

    final query = adapter.lastRequest!.queryParameters;
    expect(query.containsKey('languages'), isFalse);
    expect(query.containsKey('interests'), isFalse);
    expect(query.containsKey('district'), isFalse);
  });

  test('getFeed forwards languages, interests, and district as query params',
      () async {
    final repo = ApiContentRepository(dio);

    await repo.getFeed(
      languages: ['en', 'te'],
      interests: ['Politics', 'Sports'],
      district: 'Guntur',
    );

    final query = adapter.lastRequest!.queryParameters;
    expect(query['languages'], 'en,te');
    // Interests are lower-cased to match the backend allow-list, regardless
    // of the display-case strings PreferencesStorage stores them as.
    expect(query['interests'], 'politics,sports');
    expect(query['district'], 'Guntur');
  });

  test(
      'getFeed omits empty language/interest lists rather than sending empty params',
      () async {
    final repo = ApiContentRepository(dio);

    await repo.getFeed(languages: [], interests: [], district: '');

    final query = adapter.lastRequest!.queryParameters;
    expect(query.containsKey('languages'), isFalse);
    expect(query.containsKey('interests'), isFalse);
    expect(query.containsKey('district'), isFalse);
  });
}

class _CapturingAdapter implements HttpClientAdapter {
  RequestOptions? lastRequest;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    lastRequest = options;
    return ResponseBody.fromString(
      '{"articles":[]}',
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
