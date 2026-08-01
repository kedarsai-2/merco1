import 'package:dio/dio.dart';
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

/// Refreshes the access token on 401 and retries the original request once.
///
/// Uses a request-queue pattern: concurrent 401 responses are collected and
/// replayed atomically after the single refresh call succeeds, preventing the
/// race where two simultaneous refreshes corrupt the token state.
class RefreshTokenInterceptor extends Interceptor {
  RefreshTokenInterceptor({
    required this.refreshTokenProvider,
    required this.userIdProvider,
    required this.saveTokens,
    required this.clearTokens,
    required this.baseUrl,
  });

  final Future<String?> Function() refreshTokenProvider;
  final Future<String?> Function() userIdProvider;
  final Future<void> Function(String access, String refresh) saveTokens;
  final Future<void> Function() clearTokens;
  final String baseUrl;

  bool _isRefreshing = false;
  final List<_QueuedRequest> _queue = [];

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (err.response?.statusCode != 401) {
      return handler.next(err);
    }

    // No refresh token — clear auth and propagate the error.
    final refreshToken = await refreshTokenProvider();
    if (refreshToken == null || refreshToken.isEmpty) {
      final hadAuth = err.requestOptions.headers['Authorization'] != null;
      if (hadAuth) await clearTokens();
      return handler.next(err);
    }

    // Queue this request while a refresh is already in-flight.
    if (_isRefreshing) {
      _queue.add(_QueuedRequest(err.requestOptions, handler));
      return;
    }

    // We are the refresh leader — perform the refresh and replay all queued.
    _isRefreshing = true;
    try {
      final refreshDio = Dio(BaseOptions(baseUrl: baseUrl));
      final userId = await userIdProvider();
      final resp = await refreshDio.post<Map<String, dynamic>>(
        ApiConstants.refresh,
        data: {
          'refreshToken': refreshToken,
          if (userId != null) 'userId': userId,
        },
      );

      final data = resp.data;
      if (data == null) {
        await clearTokens();
        return _flushQueueAndFail(const []);
      }

      final accessToken = data['accessToken'] as String;
      final newRefresh = data['refreshToken'] as String;
      await saveTokens(accessToken, newRefresh);

      // Replay the original request that triggered the refresh.
      err.requestOptions.headers['Authorization'] = 'Bearer $accessToken';
      final retryResponse = await refreshDio.fetch(err.requestOptions);
      handler.resolve(retryResponse);

      // Replay all queued requests.
      for (final q in _queue) {
        q.requestOptions.headers['Authorization'] = 'Bearer $accessToken';
        try {
          final qResponse = await refreshDio.fetch(q.requestOptions);
          q.handler.resolve(qResponse);
        } catch (e) {
          q.handler.next(
            DioException(
              requestOptions: q.requestOptions,
              error: e,
              type: DioExceptionType.unknown,
            ),
          );
        }
      }
      _queue.clear();
    } catch (_) {
      await clearTokens();
      return _flushQueueAndFail(_queue.toList());
    } finally {
      _isRefreshing = false;
    }
  }

  void _flushQueueAndFail(List<_QueuedRequest> queue) {
    for (final q in queue) {
      q.handler.next(
        DioException(
          requestOptions: q.requestOptions,
          error: 'Token refresh failed',
          type: DioExceptionType.badResponse,
          response: null,
        ),
      );
    }
    _queue.clear();
  }
}

class _QueuedRequest {
  _QueuedRequest(this.requestOptions, this.handler);
  final RequestOptions requestOptions;
  final ErrorInterceptorHandler handler;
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
