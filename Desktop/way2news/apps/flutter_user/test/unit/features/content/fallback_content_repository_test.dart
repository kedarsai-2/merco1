import 'dart:async';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_user/core/features/content/data/api_content_repository.dart';
import 'package:flutter_user/core/features/content/data/fallback_content_repository.dart';
import 'package:flutter_user/core/features/content/data/local_content_repository.dart';
import 'package:flutter_user/core/error/failure_user_message.dart';

void main() {
  test('getFeed falls back to sample content after bounded API timeout',
      () async {
    final dio = Dio(BaseOptions(baseUrl: 'http://api-down.local'));
    dio.httpClientAdapter = _NeverRespondingAdapter();
    final repository = FallbackContentRepository(
      ApiContentRepository(dio),
      LocalContentRepository(),
      allowSampleFallback: true,
    );

    final started = DateTime.now();
    final read = await repository.getFeedWithFallbackStatus(limit: 3);
    final elapsed = DateTime.now().difference(started);

    expect(elapsed, lessThan(const Duration(seconds: 3)));
    expect(read.usedFallback, isTrue);
    expect(read.fallbackCause?.userMessage, 'Network request timed out');
    read.result.fold(
      (failure) => fail('Expected local fallback content, got $failure'),
      (articles) => expect(articles, isNotEmpty),
    );
  });

  test('getFeed does not present sample content when fallback is disabled',
      () async {
    final dio = Dio(BaseOptions(baseUrl: 'http://api-down.local'));
    dio.httpClientAdapter = _NeverRespondingAdapter();
    final repository = FallbackContentRepository(
      ApiContentRepository(dio),
      LocalContentRepository(),
      // With fallback disabled the read budget tracks the transport receive
      // timeout (30s), which is deliberately too long to wait for in a unit
      // test — see fallback_content_repository_timeout_test.dart for why the
      // production ceiling is no longer the 1.5s sample-swap budget.
      readTimeout: const Duration(milliseconds: 200),
    );

    final read = await repository.getFeedWithFallbackStatus(limit: 3);

    expect(read.usedFallback, isFalse);
    expect(read.fallbackCause?.userMessage, 'Network request timed out');
    read.result.fold(
      (failure) => expect(failure.userMessage, 'Network request timed out'),
      (articles) => fail('Expected API failure, got ${articles.length} items'),
    );
  });
}

class _NeverRespondingAdapter implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    return Completer<ResponseBody>().future;
  }

  @override
  void close({bool force = false}) {}
}
