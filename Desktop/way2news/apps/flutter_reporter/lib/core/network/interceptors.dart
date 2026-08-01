import 'package:dio/dio.dart';
import '../constants/api_constants.dart';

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

class RefreshTokenInterceptor extends Interceptor {
  RefreshTokenInterceptor({
    required this.refreshTokenProvider,
    required this.saveTokens,
    required this.clearTokens,
    required this.baseUrl,
  });

  final Future<String?> Function() refreshTokenProvider;
  final Future<void> Function(String access, String refresh) saveTokens;
  final Future<void> Function() clearTokens;
  final String baseUrl;
  bool _isRefreshing = false;

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (err.response?.statusCode != 401 || _isRefreshing) {
      return handler.next(err);
    }

    final refreshToken = await refreshTokenProvider();
    if (refreshToken == null || refreshToken.isEmpty) {
      await clearTokens();
      return handler.next(err);
    }

    _isRefreshing = true;
    try {
      final refreshDio = Dio(BaseOptions(baseUrl: baseUrl));
      final resp = await refreshDio.post<Map<String, dynamic>>(
        ApiConstants.refresh,
        data: {'refreshToken': refreshToken},
      );
      final data = resp.data;
      if (data == null) {
        await clearTokens();
        return handler.next(err);
      }
      final accessToken = data['accessToken'] as String;
      final newRefresh = data['refreshToken'] as String;
      await saveTokens(accessToken, newRefresh);
      final retryOptions = err.requestOptions;
      retryOptions.headers['Authorization'] = 'Bearer $accessToken';
      final response = await refreshDio.fetch(retryOptions);
      return handler.resolve(response);
    } catch (_) {
      await clearTokens();
      return handler.next(err);
    } finally {
      _isRefreshing = false;
    }
  }
}

class RetryInterceptor extends Interceptor {
  RetryInterceptor({required this.dio});
  final Dio dio;

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final retryCount = err.requestOptions.extra['retryCount'] as int? ?? 0;
    if (!_shouldRetry(err) || retryCount >= ApiConstants.maxRetries) {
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
