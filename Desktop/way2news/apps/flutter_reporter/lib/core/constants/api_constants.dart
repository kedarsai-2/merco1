import 'package:flutter/foundation.dart';

abstract final class ApiConstants {
  ApiConstants._();

  static String get baseUrl {
    const fromEnv = String.fromEnvironment('API_BASE_URL');
    if (fromEnv.isNotEmpty) return fromEnv;
    if (kDebugMode) return devUrl;
    return prodUrl;
  }

  static const String prodUrl = 'https://api.nexvaani.com/v1';
  static const String stagingUrl = 'https://staging-api.nexvaani.com/v1';
  static const String devUrl = 'http://localhost:8081/v1';

  static const String otpSend = '/auth/otp/send';
  static const String otpVerify = '/auth/otp/verify';
  static const String refresh = '/auth/refresh';
  static const String logout = '/auth/logout';
  static const String me = '/users/me';
  static const String articles = '/articles';
  static const String categories = '/categories';
  static const String districts = '/districts';
  static const String states = '/states';
  static const String notifications = '/notifications';
  static const String mediaPresign = '/media/presign';
  static const String mediaConfirm = '/media/confirm';
  static const String assignments = '/assignments';

  static String mediaUpload(String assetId) => '/media/upload/$assetId';
  static String assignmentAccept(String id) => '/assignments/$id/accept';
  static String assignmentDecline(String id) => '/assignments/$id/decline';

  static String articleById(String id) => '/articles/$id';
  static String publishArticle(String id) => '/articles/$id/publish';

  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
  static const Duration sendTimeout = Duration(seconds: 30);
  static const int maxRetries = 3;
  static const Duration retryDelay = Duration(milliseconds: 500);

  /// Default publisher UUID for NexVaani content-service payloads.
  static const String defaultPublisherId =
      '00000000-0000-4000-8000-000000000001';
}
