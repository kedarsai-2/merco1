import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_user/core/constants/api_constants.dart';
import 'package:flutter_user/core/network/interceptors.dart';

void main() {
  late Dio dio;
  late _ScriptedAdapter adapter;
  late List<String> savedAccessTokens;
  late List<String> savedRefreshTokens;
  late int clearTokensCalls;
  late String? currentRefreshToken;

  setUp(() {
    adapter = _ScriptedAdapter();
    savedAccessTokens = [];
    savedRefreshTokens = [];
    clearTokensCalls = 0;
    currentRefreshToken = 'valid-refresh-token';

    dio = Dio(BaseOptions(baseUrl: 'http://test.local'))
      ..httpClientAdapter = adapter
      ..interceptors.add(
        RefreshTokenInterceptor(
          refreshTokenProvider: () async => currentRefreshToken,
          saveTokens: (access, refresh) async {
            savedAccessTokens.add(access);
            savedRefreshTokens.add(refresh);
            currentRefreshToken = refresh;
          },
          clearTokens: () async {
            clearTokensCalls++;
            currentRefreshToken = null;
          },
          baseUrl: 'http://test.local',
          refreshDio: Dio(BaseOptions(baseUrl: 'http://test.local'))
            ..httpClientAdapter = adapter,
        ),
      );
  });

  String refreshBody({
    String accessToken = 'new-access',
    String refreshToken = 'new-refresh',
  }) =>
      jsonEncode({
        'accessToken': accessToken,
        'refreshToken': refreshToken,
        'expiresIn': 900,
      });

  test('a single 401 refreshes the token and retries the original request',
      () async {
    adapter.on(
      '/protected',
      (call) => call == 0
          ? _FakeResult(401, '{"message":"expired"}')
          : _FakeResult(200, '{"ok":true}'),
    );
    adapter.on('/auth/refresh', (_) => _FakeResult(200, refreshBody()));

    final response = await dio.get<dynamic>('/protected');

    expect(response.statusCode, 200);
    expect(response.data, {'ok': true});
    expect(adapter.callCount(ApiConstants.refresh), 1);
    expect(adapter.callCount('/protected'), 2);
    expect(savedAccessTokens, ['new-access']);
    expect(savedRefreshTokens, ['new-refresh']);

    final retriedCall = adapter.calls.where((o) => o.path == '/protected').last;
    expect(retriedCall.headers['Authorization'], 'Bearer new-access');
  });

  test('concurrent 401 responses trigger exactly one refresh call', () async {
    for (final path in ['/a', '/b', '/c']) {
      adapter.on(
        path,
        (call) => call == 0
            ? _FakeResult(401, '{}')
            : _FakeResult(200, jsonEncode({'path': path})),
      );
    }
    // A small delay on the refresh call widens the window in which the
    // other two 401s must observe the same in-flight refresh.
    adapter.on(
      ApiConstants.refresh,
      (_) => _FakeResult(
        200,
        refreshBody(),
        delay: const Duration(milliseconds: 30),
      ),
    );

    final results = await Future.wait([
      dio.get<dynamic>('/a'),
      dio.get<dynamic>('/b'),
      dio.get<dynamic>('/c'),
    ]);

    expect(results.map((r) => r.statusCode), everyElement(200));
    expect(adapter.callCount(ApiConstants.refresh), 1);
    expect(savedAccessTokens, ['new-access']);
  });

  test('refresh failure rejects every queued request and nothing hangs',
      () async {
    adapter.on('/a', (_) => _FakeResult(401, '{}'));
    adapter.on('/b', (_) => _FakeResult(401, '{}'));
    adapter.on(
      ApiConstants.refresh,
      (_) => _FakeResult(
        500,
        '{"message":"boom"}',
        delay: const Duration(milliseconds: 20),
      ),
    );

    final outcomes = await Future.wait([
      dio.get<dynamic>('/a').then<Object?>((r) => r).catchError((e) => e),
      dio.get<dynamic>('/b').then<Object?>((r) => r).catchError((e) => e),
    ]).timeout(const Duration(seconds: 5));

    expect(outcomes, everyElement(isA<DioException>()));
    expect(adapter.callCount(ApiConstants.refresh), 1);
    expect(clearTokensCalls, 1);
    expect(savedAccessTokens, isEmpty);
  });

  test(
      'missing refresh token clears tokens and rejects without calling refresh',
      () async {
    currentRefreshToken = null;
    adapter.on('/protected', (_) => _FakeResult(401, '{}'));

    await expectLater(
      dio.get<dynamic>('/protected'),
      throwsA(isA<DioException>()),
    );

    expect(adapter.callCount(ApiConstants.refresh), 0);
    expect(clearTokensCalls, 1);
  });

  test(
      'malformed refresh response clears tokens and rejects instead of crashing',
      () async {
    adapter.on('/protected', (_) => _FakeResult(401, '{}'));
    adapter.on(
      ApiConstants.refresh,
      // accessToken is an int, not a String — must not be force-cast.
      (_) => _FakeResult(200, jsonEncode({'accessToken': 12345})),
    );

    await expectLater(
      dio.get<dynamic>('/protected'),
      throwsA(isA<DioException>()),
    );

    expect(adapter.callCount(ApiConstants.refresh), 1);
    expect(clearTokensCalls, 1);
    expect(savedAccessTokens, isEmpty);
  });

  test('refresh endpoint returning 401 does not recurse and rejects cleanly',
      () async {
    adapter.on('/protected', (_) => _FakeResult(401, '{}'));
    adapter.on(
      ApiConstants.refresh,
      (_) => _FakeResult(401, '{"message":"invalid refresh token"}'),
    );

    await expectLater(
      dio.get<dynamic>('/protected'),
      throwsA(isA<DioException>()),
    );

    expect(adapter.callCount(ApiConstants.refresh), 1);
    expect(clearTokensCalls, 1);
  });

  test('a request that still 401s after refresh is retried at most once',
      () async {
    // Always 401 — simulates a request whose new token is rejected too.
    adapter.on('/protected', (_) => _FakeResult(401, '{}'));
    adapter.on(ApiConstants.refresh, (_) => _FakeResult(200, refreshBody()));

    await expectLater(
      dio.get<dynamic>('/protected'),
      throwsA(isA<DioException>()),
    );

    expect(adapter.callCount('/protected'), 2); // initial + exactly one retry
    expect(adapter.callCount(ApiConstants.refresh), 1); // no refresh loop
  });

  test('retry preserves method, query params, body, headers, and cancel token',
      () async {
    final cancelToken = CancelToken();
    adapter.on(
      '/protected',
      (call) =>
          call == 0 ? _FakeResult(401, '{}') : _FakeResult(200, '{"ok":true}'),
    );
    adapter.on(ApiConstants.refresh, (_) => _FakeResult(200, refreshBody()));

    await dio.post<dynamic>(
      '/protected',
      data: {'field': 'value'},
      queryParameters: {'page': '2'},
      options: Options(headers: {'X-Custom': 'abc'}),
      cancelToken: cancelToken,
    );

    final calls = adapter.calls.where((o) => o.path == '/protected').toList();
    expect(calls, hasLength(2));
    final retried = calls.last;
    expect(retried.method, 'POST');
    expect(retried.queryParameters, {'page': '2'});
    expect(retried.data, {'field': 'value'});
    expect(retried.headers['X-Custom'], 'abc');
    expect(retried.cancelToken, same(cancelToken));
    expect(retried.headers['Authorization'], 'Bearer new-access');
  });

  test('the refresh call never carries the expired Authorization header',
      () async {
    adapter.on(
      '/protected',
      (call) =>
          call == 0 ? _FakeResult(401, '{}') : _FakeResult(200, '{"ok":true}'),
    );
    adapter.on(ApiConstants.refresh, (_) => _FakeResult(200, refreshBody()));

    await dio.get<dynamic>(
      '/protected',
      options: Options(headers: {'Authorization': 'Bearer expired-token'}),
    );

    final refreshCall =
        adapter.calls.firstWhere((o) => o.path == ApiConstants.refresh);
    expect(refreshCall.headers.containsKey('Authorization'), isFalse);
    expect(refreshCall.data, {'refreshToken': 'valid-refresh-token'});
  });

  group('the default refresh transport is bounded', () {
    // A refresh that never settles is not one stalled request: the leader
    // holds `_isRefreshing`, so every later 401 parks on a Completer only the
    // leader can complete. An unbounded refresh Dio freezes every
    // authenticated request in the app for the life of the process.
    late RefreshTokenInterceptor interceptor;

    setUp(() {
      interceptor = RefreshTokenInterceptor(
        refreshTokenProvider: () async => 'refresh',
        saveTokens: (_, __) async {},
        clearTokens: () async {},
        baseUrl: 'http://test.local',
      );
    });

    test('applies connect, receive, and send timeouts', () {
      final options = interceptor.refreshDio.options;
      expect(options.connectTimeout, ApiConstants.connectTimeout);
      expect(options.receiveTimeout, ApiConstants.receiveTimeout);
      expect(options.sendTimeout, ApiConstants.sendTimeout);
    });

    test('keeps the configured base URL and stays interceptor-free', () {
      expect(interceptor.refreshDio.options.baseUrl, 'http://test.local');
      expect(
        interceptor.refreshDio.interceptors
            .whereType<RefreshTokenInterceptor>(),
        isEmpty,
        reason: 'the refresh call must never recurse back into itself',
      );
    });
  });
}

class _FakeResult {
  _FakeResult(this.statusCode, this.body, {this.delay});
  final int statusCode;
  final String body;
  final Duration? delay;
}

/// Routes requests to a per-path scripted handler and records every call
/// made through it, so tests can assert both outcomes and call counts
/// without touching the network.
class _ScriptedAdapter implements HttpClientAdapter {
  final Map<String, _FakeResult Function(int callIndex)> _handlers = {};
  final Map<String, int> _callCounts = {};
  final List<RequestOptions> calls = [];

  void on(String path, _FakeResult Function(int callIndex) handler) {
    _handlers[path] = handler;
  }

  int callCount(String path) => _callCounts[path] ?? 0;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    calls.add(options);
    final callIndex = _callCounts[options.path] ?? 0;
    _callCounts[options.path] = callIndex + 1;

    final handler = _handlers[options.path];
    if (handler == null) {
      throw StateError('No scripted handler for ${options.path}');
    }
    final result = handler(callIndex);
    if (result.delay != null) {
      await Future<void>.delayed(result.delay!);
    }
    return ResponseBody.fromString(
      result.body,
      result.statusCode,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
