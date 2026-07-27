abstract final class AppConstants {
  AppConstants._();

  static const String appName = 'Way2News';
  static const String appVersion = '1.0.0';

  // Hive boxes
  static const String authBox = 'auth_box';
  static const String articlesBox = 'articles_box';
  static const String cacheBox = 'cache_box';
  static const String preferencesBox = 'preferences_box';

  // Secure storage keys
  static const String accessTokenKey = 'access_token';
  static const String refreshTokenKey = 'refresh_token';
  static const String userIdKey = 'user_id';

  // Shared preferences keys
  static const String themeKey = 'theme_mode';
  static const String languageKey = 'language_code';
  static const String regionIdKey = 'region_id';
  static const String onboardingCompleteKey = 'onboarding_complete';
  static const String lastSyncKey = 'last_sync_timestamp';

  // Cache durations
  static const Duration articleCacheDuration = Duration(minutes: 30);
  static const Duration feedCacheDuration = Duration(minutes: 10);
  static const Duration regionCacheDuration = Duration(hours: 24);

  // Pagination
  static const int defaultPageSize = 20;
  static const int maxPageSize = 100;

  // UI
  static const double bottomNavHeight = 80.0;
  static const double cardBorderRadius = 16.0;
  static const Duration animationDuration = Duration(milliseconds: 300);
  static const Duration snackBarDuration = Duration(seconds: 3);
}
