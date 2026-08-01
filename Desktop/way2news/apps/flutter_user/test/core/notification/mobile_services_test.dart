import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_user/core/notification/mobile_services.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('startup resilience', () {
    // `initialize` runs inside `bootstrapApp` *before* `runApp`, so anything
    // it throws is a blank screen on every launch with no in-app recovery.
    // Firebase startup depends on platform config that lives outside this
    // repo (google-services.json / GoogleService-Info.plist); a missing or
    // stale file must degrade to "no push, no crash reporting", never to
    // "app does not launch".
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('completes without throwing and never blocks startup', () async {
      final prefs = await SharedPreferences.getInstance();

      await expectLater(MobileServices.initialize(prefs), completes);
    });

    test('is a no-op that reports no error when Firebase is not enabled',
        () async {
      final prefs = await SharedPreferences.getInstance();

      await MobileServices.initialize(prefs);

      // FIREBASE_ENABLED is unset in unit tests, so nothing was attempted.
      expect(MobileServices.isInitialized, isFalse);
      expect(MobileServices.initializationError, isNull);
    });

    test('push and crash APIs stay safely inert while uninitialized', () async {
      expect(await MobileServices.getToken(), isNull);
      expect(
        await MobileServices.requestNotificationPermissionResult(),
        NotificationPermissionResult.unavailable,
      );
      expect(await MobileServices.requestNotificationPermission(), isFalse);
      expect(await MobileServices.tokenRefreshes.toList(), isEmpty);
    });
  });

  group('notification article routing data', () {
    test('accepts canonical articleId and trims it', () {
      expect(
        MobileServices.articleIdFromData({'articleId': ' story-42 '}),
        'story-42',
      );
    });

    test('supports the legacy storyId key', () {
      expect(
        MobileServices.articleIdFromData({'storyId': 'story-7'}),
        'story-7',
      );
    });

    test('rejects missing, empty, and non-string identifiers', () {
      expect(MobileServices.articleIdFromData({}), isNull);
      expect(MobileServices.articleIdFromData({'articleId': '  '}), isNull);
      expect(MobileServices.articleIdFromData({'articleId': 42}), isNull);
    });
  });
}
