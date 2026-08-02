import 'dart:async';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_user/core/constants/api_constants.dart';
import 'package:flutter_user/core/features/content/data/api_content_repository.dart';

void main() {
  late Dio dio;
  late _CapturingAdapter adapter;

  setUp(() {
    adapter = _CapturingAdapter();
    dio = Dio(BaseOptions(baseUrl: 'http://api.local'))
      ..httpClientAdapter = adapter;
  });

  test('getFeed hits feed-service and sends no personalization params when none are provided',
      () async {
    final repo = ApiContentRepository(dio);

    await repo.getFeed();

    expect(adapter.lastRequest!.path, ApiConstants.feed);
    final query = adapter.lastRequest!.queryParameters;
    expect(query.containsKey('languages'), isFalse);
    expect(query.containsKey('interests'), isFalse);
    expect(query.containsKey('district'), isFalse);
    expect(query.containsKey('suppressedInterests'), isFalse);
    expect(query.containsKey('mandalId'), isFalse);
  });

  test('getFeed forwards languages, interests, district, and suppressedInterests',
      () async {
    final repo = ApiContentRepository(dio);

    await repo.getFeed(
      languages: ['en', 'te'],
      interests: ['Politics', 'Sports'],
      district: 'Guntur',
      mandalId: 'mandal-1',
      localityId: 'locality-1',
      mandalName: 'Tenali',
      localityName: 'Angalakuduru',
      suppressedInterests: ['Crime', 'Weather'],
    );

    expect(adapter.lastRequest!.path, ApiConstants.feed);
    final query = adapter.lastRequest!.queryParameters;
    expect(query['languages'], 'en,te');
    // Interests are lower-cased to match the backend allow-list, regardless
    // of the display-case strings PreferencesStorage stores them as.
    expect(query['interests'], 'politics,sports');
    expect(query['district'], 'Guntur');
    expect(query['mandalId'], 'mandal-1');
    expect(query['localityId'], 'locality-1');
    expect(query['mandalName'], 'Tenali');
    expect(query['localityName'], 'Angalakuduru');
    expect(query['suppressedInterests'], 'crime,weather');
  });

  test(
      'getFeed omits empty language/interest/suppression lists rather than sending empty params',
      () async {
    final repo = ApiContentRepository(dio);

    await repo.getFeed(
      languages: [],
      interests: [],
      district: '',
      suppressedInterests: [],
    );

    final query = adapter.lastRequest!.queryParameters;
    expect(query.containsKey('languages'), isFalse);
    expect(query.containsKey('interests'), isFalse);
    expect(query.containsKey('district'), isFalse);
    expect(query.containsKey('suppressedInterests'), isFalse);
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
