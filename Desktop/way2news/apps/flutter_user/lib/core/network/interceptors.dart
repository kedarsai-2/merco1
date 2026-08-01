import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;
import '../constants/api_constants.dart';

/// Adds the Authorization header to every authenticated request.
class AuthInterceptor extends Interceptor {
  AuthInterceptor(this._tokenProvider);
  final Future<String?> Function() _tokenProvider;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await _tokenProvider();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }
}

/// Marks a request as already having gone through one refresh+retry cycle,
/// so it is never retried more than once.
const _refreshRetriedKey = '_refreshRetried';

/// Refreshes the access token on 401 and retries the original request once.
///
/// Concurrency is handled with a leader/waiter split rather than by sharing
/// one `Future` across callers: the first 401 becomes the "leader" and calls
/// the refresh endpoint directly; every 401 that arrives while a refresh is
/// already in flight becomes a "waiter" with its own [Completer], which the
/// leader completes once the shared refresh settles. Each caller then
/// resolves or rejects *its own* request/handler pair — a failed refresh can
/// never leave a request hanging. (A single shared `Future` awaited from
/// multiple concurrent `onError` calls was tried first, but Dio forks a
/// fresh error-handling zone per interceptor invocation, and letting two of
/// those zones race to observe the same `Future`'s completion left one
/// waiter hanging and double-reported the error via the zone's uncaught
/// error handler.)
///
/// Calls `POST {baseUrl}/auth/refresh` with body `{ "refreshToken": "..." }`
/// (see `user-service` `OtpController.refresh` / `RefreshTokenDto`) and reads
/// `{ accessToken, refreshToken, expiresIn }` back. The refresh call goes
/// through a bare [Dio] instance with no interceptors attached, so it never
/// carries the expired Authorization header and can never itself recurse
/// back into this interceptor.
class RefreshTokenInterceptor extends Interceptor {
  RefreshTokenInterceptor({
    required this.refreshTokenProvider,
    required this.saveTokens,
    required this.clearTokens,
    required this.baseUrl,
    Dio? refreshDio,
  }) : _refreshDio = refreshDio ?? Dio(refreshDioOptions(baseUrl));

  /// Transport options for the bare refresh [Dio].
  ///
  /// The timeouts are load-bearing, not cosmetic: a refresh that never
  /// settles is not a single stalled request. The leader holds
  /// `_isRefreshing`, so every subsequent 401 parks itself in [_waiters] and
  /// waits on a [Completer] that only the leader can complete — one hung
  /// refresh silently freezes every authenticated request in the app for the
  /// lifetime of the process. A bare `Dio(BaseOptions(baseUrl: ...))` has no
  /// timeouts at all, so it could hang indefinitely on a black-holed
  /// connection.
  static BaseOptions refreshDioOptions(String baseUrl) => BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: ApiConstants.connectTimeout,
        receiveTimeout: ApiConstants.receiveTimeout,
        sendTimeout: ApiConstants.sendTimeout,
      );

  final Future<String?> Function() refreshTokenProvider;
  final Future<void> Function(String access, String refresh) saveTokens;
  final Future<void> Function() clearTokens;
  final String baseUrl;
  final Dio _refreshDio;

  /// The bare [Dio] used for the refresh call and the single retry.
  @visibleForTesting
  Dio get refreshDio => _refreshDio;

  bool _isRefreshing = false;
  final List<Completer<String>> _waiters = [];

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (err.response?.statusCode != 401) {
      return handler.next(err);
    }

    // The refresh endpoint itself must never trigger another refresh.
    if (err.requestOptions.path == ApiConstants.refresh) {
      return handler.next(err);
    }

    // Already retried once after a refresh — do not loop.
    if (err.requestOptions.extra[_refreshRetriedKey] == true) {
      return handler.next(err);
    }

    final refreshToken = await refreshTokenProvider();
    if (refreshToken == null || refreshToken.isEmpty) {
      await clearTokens();
      return handler.next(err);
    }

    try {
      final accessToken = await _refresh(refreshToken);
      final retried = await _retry(err.requestOptions, accessToken);
      handler.resolve(retried);
    } catch (_) {
      // Whatever failed — the refresh call or the retried request — the
      // original 401 is still the correct, request-scoped error to reject
      // with here.
      handler.next(err);
    }
  }

  /// Runs (or joins) the single in-flight refresh. The first caller becomes
  /// the leader and performs the actual HTTP call; every other concurrent
  /// caller becomes a waiter and is completed by the leader once the refresh
  /// settles — guaranteeing exactly one call to the refresh endpoint.
  Future<String> _refresh(String refreshToken) {
    if (_isRefreshing) {
      final waiter = Completer<String>();
      _waiters.add(waiter);
      return waiter.future;
    }
    _isRefreshing = true;
    return _performRefresh(refreshToken);
  }

  Future<String> _performRefresh(String refreshToken) async {
    try {
      final response = await _refreshDio.post<Map<String, dynamic>>(
        ApiConstants.refresh,
        data: {'refreshToken': refreshToken},
      );

      final data = response.data;
      final accessToken = data?['accessToken'];
      final newRefreshToken = data?['refreshToken'];
      if (accessToken is! String ||
          accessToken.isEmpty ||
          newRefreshToken is! String ||
          newRefreshToken.isEmpty) {
        throw const FormatException('Malformed refresh token response');
      }

      await saveTokens(accessToken, newRefreshToken);
      _settleWaiters(token: accessToken);
      return accessToken;
    } catch (e) {
      await clearTokens();
      _settleWaiters(error: e);
      rethrow;
    } finally {
      _isRefreshing = false;
    }
  }

  void _settleWaiters({String? token, Object? error}) {
    final waiters = _waiters.toList();
    _waiters.clear();
    for (final waiter in waiters) {
      if (error != null) {
        waiter.completeError(error);
      } else {
        waiter.complete(token);
      }
    }
  }

  Future<Response<dynamic>> _retry(
    RequestOptions requestOptions,
    String accessToken,
  ) {
    requestOptions.extra[_refreshRetriedKey] = true;
    requestOptions.headers['Authorization'] = 'Bearer $accessToken';
    return _refreshDio.fetch<dynamic>(requestOptions);
  }
}

/// Retries idempotent requests on transient network failures.
class RetryInterceptor extends Interceptor {
  RetryInterceptor({required this.dio});
  final Dio dio;

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final shouldRetry = _shouldRetry(err);
    final retryCount = err.requestOptions.extra['retryCount'] as int? ?? 0;

    if (!shouldRetry || retryCount >= ApiConstants.maxRetries) {
      return handler.next(err);
    }

    await Future<void>.delayed(ApiConstants.retryDelay * (retryCount + 1));

    final options = err.requestOptions;
    options.extra['retryCount'] = retryCount + 1;

    try {
      final response = await dio.fetch(options);
      return handler.resolve(response);
    } catch (e) {
      if (e is DioException) return handler.next(e);
      return handler.next(err);
    }
  }

  bool _shouldRetry(DioException err) {
    return err.type == DioExceptionType.connectionTimeout ||
        err.type == DioExceptionType.receiveTimeout ||
        err.type == DioExceptionType.sendTimeout ||
        err.type == DioExceptionType.connectionError ||
        (err.response?.statusCode != null && err.response!.statusCode! >= 500);
  }
}
