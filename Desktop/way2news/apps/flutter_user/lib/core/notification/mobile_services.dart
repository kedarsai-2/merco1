import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _firebaseEnabled = bool.fromEnvironment('FIREBASE_ENABLED');
const _crashReportingEnabled = bool.fromEnvironment(
  'CRASH_REPORTING_ENABLED',
);
const crashReportingConsentKey = 'crash_reporting_consent';

enum NotificationPermissionResult {
  allowed,
  denied,
  permanentlyDenied,
  unavailable,
}

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
}

/// Owns optional Firebase startup and converts notification opens into article
/// identifiers. Firebase remains fail-closed until platform configuration is
/// supplied and FIREBASE_ENABLED=true is set on a signed build.
abstract final class MobileServices {
  MobileServices._();

  static final _openedArticleIds = StreamController<String>.broadcast();
  static bool _initialized = false;
  static String? _pendingInitialArticleId;

  static Stream<String> get openedArticleIds => _openedArticleIds.stream;
  static bool get isInitialized => _initialized;

  /// Set when [initialize] was asked to start Firebase but could not. The
  /// app runs without push/crash reporting in that case rather than failing
  /// to launch.
  static Object? _initializationError;

  static Object? get initializationError => _initializationError;

  static Future<void> initialize(SharedPreferences preferences) async {
    if (!_firebaseEnabled || _initialized) return;
    try {
      await _initializeFirebase(preferences);
    } catch (error, stack) {
      // Firebase startup depends on platform config that lives outside this
      // repo (google-services.json / GoogleService-Info.plist). If it is
      // missing, stale, or points at a deleted project, `initializeApp`
      // throws — and because this runs before `runApp`, an uncaught throw
      // here is a blank screen on every launch with no way for the user to
      // recover. Push and crash reporting are optional; launching is not.
      _initializationError = error;
      _initialized = false;
      if (kDebugMode) {
        debugPrint('Firebase initialization failed, continuing without it: '
            '$error\n$stack');
      }
    }
  }

  static Future<void> _initializeFirebase(
    SharedPreferences preferences,
  ) async {
    await Firebase.initializeApp();
    _initialized = true;

    FirebaseMessaging.onBackgroundMessage(
      firebaseMessagingBackgroundHandler,
    );
    FirebaseMessaging.onMessageOpenedApp.listen(_handleOpenedMessage);
    final initialMessage = await FirebaseMessaging.instance.getInitialMessage();
    if (initialMessage != null) {
      _pendingInitialArticleId = _articleId(initialMessage);
    }

    final crashConsent = preferences.getBool(crashReportingConsentKey) == true;
    final collectCrashes = _crashReportingEnabled && crashConsent;
    await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(
      collectCrashes,
    );
    if (collectCrashes) {
      FlutterError.onError = (details) {
        FlutterError.presentError(details);
        FirebaseCrashlytics.instance.recordFlutterFatalError(details);
      };
      PlatformDispatcher.instance.onError = (error, stack) {
        FirebaseCrashlytics.instance.recordError(
          error,
          stack,
          fatal: true,
        );
        return true;
      };
    }
  }

  static Future<NotificationPermissionResult>
      requestNotificationPermissionResult() async {
    if (!_initialized) return NotificationPermissionResult.unavailable;
    final settings = await FirebaseMessaging.instance.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );
    return switch (settings.authorizationStatus) {
      AuthorizationStatus.authorized ||
      AuthorizationStatus.provisional =>
        NotificationPermissionResult.allowed,
      AuthorizationStatus.denied => NotificationPermissionResult.denied,
      AuthorizationStatus.notDetermined => NotificationPermissionResult.denied,
    };
  }

  static Future<bool> requestNotificationPermission() async {
    final result = await requestNotificationPermissionResult();
    return result == NotificationPermissionResult.allowed;
  }

  static Future<String?> getToken() async {
    if (!_initialized) return null;
    return FirebaseMessaging.instance.getToken();
  }

  static Stream<String> get tokenRefreshes => _initialized
      ? FirebaseMessaging.instance.onTokenRefresh
      : const Stream.empty();

  static String? takeInitialArticleId() {
    final articleId = _pendingInitialArticleId;
    _pendingInitialArticleId = null;
    return articleId;
  }

  static void _handleOpenedMessage(RemoteMessage message) {
    final articleId = _articleId(message);
    if (articleId != null) _openedArticleIds.add(articleId);
  }

  static String? _articleId(RemoteMessage message) {
    return articleIdFromData(message.data);
  }

  @visibleForTesting
  static String? articleIdFromData(Map<String, dynamic> data) {
    final articleId = data['articleId'] ?? data['storyId'];
    if (articleId is! String) return null;
    return articleId.trim().isEmpty ? null : articleId.trim();
  }
}
