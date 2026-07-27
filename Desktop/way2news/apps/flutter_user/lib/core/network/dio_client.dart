import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import '../constants/api_constants.dart';
import '../storage/storage_providers.dart';
import 'interceptors.dart';

/// Creates a fully configured [Dio] instance with auth, refresh, and logging.
final dioProvider = Provider<Dio>((ref) {
  final tokenStorage = ref.watch(tokenStorageProvider);
  final dio = Dio(
    BaseOptions(
      baseUrl: ApiConstants.baseUrl,
      connectTimeout: ApiConstants.connectTimeout,
      receiveTimeout: ApiConstants.receiveTimeout,
      sendTimeout: ApiConstants.sendTimeout,
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
    ),
  );

  dio.interceptors.addAll([
    AuthInterceptor(tokenStorage.getAccessToken),
    RefreshTokenInterceptor(
      refreshTokenProvider: tokenStorage.getRefreshToken,
      userIdProvider: tokenStorage.getUserId,
      saveTokens: (access, refresh) => tokenStorage.saveTokens(
        accessToken: access,
        refreshToken: refresh,
      ),
      clearTokens: tokenStorage.clearTokens,
      baseUrl: ApiConstants.baseUrl,
    ),
    RetryInterceptor(dio: dio),
    if (kDebugMode)
      PrettyDioLogger(
        requestHeader: true,
        requestBody: true,
        responseBody: false,
        responseHeader: false,
        error: true,
      ),
  ]);

  return dio;
});
