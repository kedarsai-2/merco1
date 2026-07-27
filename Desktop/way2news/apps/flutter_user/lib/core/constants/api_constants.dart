import 'package:flutter/foundation.dart';

/// API configuration for the Way2News backend.
/// Endpoints align with implemented microservices (user, content, feed, etc.).
abstract final class ApiConstants {
  ApiConstants._();

  /// Active base URL — override via `--dart-define=API_BASE_URL=...` for local dev.
  static String get baseUrl {
    const fromEnv = String.fromEnvironment('API_BASE_URL');
    if (fromEnv.isNotEmpty) return fromEnv;
    if (kDebugMode) return devUrl;
    return prodUrl;
  }

  static const String prodUrl = 'https://api.way2news.com/v1';
  static const String stagingUrl = 'https://staging-api.way2news.com/v1';
  static const String devUrl = 'http://localhost:8081/v1';

  // Auth (user-service @Controller('auth'))
  static const String otpSend = '/auth/otp/send';
  static const String otpVerify = '/auth/otp/verify';
  static const String refresh = '/auth/refresh';
  static const String logout = '/auth/logout';

  // User (user-service @Controller('users'))
  static const String me = '/users/me';
  static const String meHistory = '/users/me/history';
  static const String meHistoryRecord = '/users/me/history';

  // Articles (content-service)
  static const String articles = '/articles';
  static String articleById(String id) => '/articles/$id';

  // Categories & districts (content-service)
  static const String categories = '/categories';
  static const String districts = '/districts';

  // Feed (feed-service)
  static const String feed = '/feed';
  static const String feedRead = '/feed/read';

  // Search (content-service)
  static const String search = '/search';
  static const String searchSuggestions = '/search/suggestions';

  // Notifications (notification-service)
  static const String notifications = '/notifications';

  // WebSocket (gateway — ready for realtime alerts)
  static String get webSocketUrl {
    const fromEnv = String.fromEnvironment('WS_BASE_URL');
    if (fromEnv.isNotEmpty) return fromEnv;
    if (kDebugMode) return 'ws://localhost:8081/v1/ws';
    return 'wss://api.way2news.com/v1/ws';
  }

  // Timeouts
  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
  static const Duration sendTimeout = Duration(seconds: 30);

  // Retry
  static const int maxRetries = 3;
  static const Duration retryDelay = Duration(milliseconds: 500);
}
