import 'dart:async';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_user/core/constants/api_constants.dart';
import 'package:flutter_user/core/error/failure_user_message.dart';
import 'package:flutter_user/core/features/content/data/api_content_repository.dart';
import 'package:flutter_user/core/features/content/data/fallback_content_repository.dart';
import 'package:flutter_user/core/features/content/data/local_content_repository.dart';

/// Regression coverage for the production read budget.
///
/// Every read used to be wrapped in a hard 1.5s `Future.timeout`. That is the
/// right budget for *swapping in sample content* — but sample fallback is off
/// in every production build, so the short ceiling did not degrade to cached
/// content, it hard-failed the read. Any response slower than 1.5s (routine on
/// mobile data, and on the first TLS handshake after a cold start) surfaced as
/// "API timeout" even though the response was already on its way.
void main() {
  group('production reads (sample fallback disabled)', () {
    test('do not fail a response that arrives after the sample-swap budget',
        () async {
      final dio = Dio(BaseOptions(baseUrl: 'http://api.local'))
        ..httpClientAdapter = _SlowAdapter(
          delay: FallbackContentRepository.sampleSwapTimeout +
              const Duration(milliseconds: 400),
        );
      final repository = FallbackContentRepository(
        ApiContentRepository(dio),
        LocalContentRepository(),
      );

      final read = await repository.getFeedWithFallbackStatus(limit: 3);

      expect(read.fallbackCause, isNull,
          reason: 'a slow-but-successful response is not a timeout');
      read.result.fold(
        (failure) =>
            fail('Expected the slow response to succeed, got $failure'),
        (articles) => expect(articles, hasLength(1)),
      );
    });

    test('use the transport receive budget, not the sample-swap budget', () {
      expect(
        FallbackContentRepository.liveReadTimeout,
        ApiConstants.receiveTimeout,
      );
      expect(
        FallbackContentRepository.liveReadTimeout,
        greaterThan(FallbackContentRepository.sampleSwapTimeout),
      );
    });

    test('still report a timeout when the read exceeds its budget', () async {
      final dio = Dio(BaseOptions(baseUrl: 'http://api-down.local'))
        ..httpClientAdapter = _NeverRespondingAdapter();
      final repository = FallbackContentRepository(
        ApiContentRepository(dio),
        LocalContentRepository(),
        readTimeout: const Duration(milliseconds: 100),
      );

      final read = await repository.getFeedWithFallbackStatus(limit: 3);

      read.result.fold(
        (failure) => expect(failure.userMessage, 'Network request timed out'),
        (articles) => fail('Expected a timeout, got ${articles.length} items'),
      );
    });
  });

  group('sample-fallback builds', () {
    test('swap to local content on the short budget', () async {
      final dio = Dio(BaseOptions(baseUrl: 'http://api-down.local'))
        ..httpClientAdapter = _NeverRespondingAdapter();
      final repository = FallbackContentRepository(
        ApiContentRepository(dio),
        LocalContentRepository(),
        allowSampleFallback: true,
      );

      final started = DateTime.now();
      final read = await repository.getFeedWithFallbackStatus(limit: 3);
      final elapsed = DateTime.now().difference(started);

      expect(read.usedFallback, isTrue);
      expect(
        elapsed,
        lessThan(FallbackContentRepository.liveReadTimeout),
        reason: 'sample swap must not wait for the full transport budget',
      );
    });
  });
}

class _SlowAdapter implements HttpClientAdapter {
  _SlowAdapter({required this.delay});

  final Duration delay;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    await Future<void>.delayed(delay);
    return ResponseBody.fromString(
      '{"articles":[{"id":"slow-1","title":"Arrived late but arrived"}]}',
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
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
