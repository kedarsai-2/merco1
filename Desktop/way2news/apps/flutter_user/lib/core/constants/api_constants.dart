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

  /// Base URL for user-facing shareable article links — a separate domain
  /// from [baseUrl] (the API host). Override per-environment via
  /// `--dart-define=APP_LINK_BASE_URL=...` instead of hardcoding it at each
  /// call site.
  static String get appLinkBaseUrl {
    const fromEnv = String.fromEnvironment('APP_LINK_BASE_URL');
    if (fromEnv.isNotEmpty) return fromEnv;
    return prodAppLinkUrl;
  }

  static const String prodAppLinkUrl = 'https://way2news.com';

  static String articleShareUrl(String articleId) =>
      '$appLinkBaseUrl/article/${Uri.encodeComponent(articleId)}';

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
  static String articleReactions(String id) => '/articles/$id/reactions';
  static String articleShare(String id) => '/articles/$id/share';
  static String articleReport(String id) => '/articles/$id/report';
  static String articleRelated(String id) => '/articles/$id/related';

  // Comments (content-service)
  static String commentById(String articleId, String commentId) =>
      '/articles/$articleId/comments/$commentId';
  static String commentReplies(String articleId, String commentId) =>
      '/articles/$articleId/comments/$commentId/replies';
  static String commentReactions(String articleId, String commentId) =>
      '/articles/$articleId/comments/$commentId/reactions';
  static String commentReport(String articleId, String commentId) =>
      '/articles/$articleId/comments/$commentId/report';

  // Muted sources (user-service)
  static const String mutedSources = '/users/me/muted-sources';
  static String mutedSource(String id) => '/users/me/muted-sources/$id';

  // Categories, districts & states (content-service)
  static const String categories = '/categories';
  static const String districts = '/districts';
  static const String states = '/states';

  // Feed (feed-service)
  static const String feed = '/feed';
  static const String feedTrending = '/feed/trending';
  static const String feedBreaking = '/feed/breaking';
  static const String feedRead = '/feed/read';

  // Hidden/"not interested" articles & followed topics (user-service)
  static String hiddenArticle(String articleId) =>
      '/users/me/hidden-articles/$articleId';
  static const String hiddenArticles = '/users/me/hidden-articles';
  static String followedTopic(String slug) => '/users/me/topics/$slug';

  // Polls (content-service)
  static const String polls = '/polls';
  static String pollById(String id) => '/polls/$id';
  static String pollVotes(String id) => '/polls/$id/votes';

  // Search (content-service)
  static const String search = '/search';
  static const String searchSuggestions = '/search/suggestions';

  // Notifications (notification-service)
  static const String notifications = '/notifications';
  static const String notificationsUnreadCount = '/notifications/unread-count';
  static const String notificationsMarkAllRead = '/notifications/read-all';
  static String notificationMarkRead(String id) => '/notifications/$id/read';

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
