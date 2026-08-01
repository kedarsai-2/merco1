import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../constants/app_constants.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError(
    'sharedPreferencesProvider must be overridden in ProviderScope',
  );
});

final flutterSecureStorageProvider = Provider<FlutterSecureStorage>(
  (ref) => const FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  ),
);

class TokenStorage {
  TokenStorage(this._secureStorage);
  final FlutterSecureStorage _secureStorage;

  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
    String? userId,
  }) async {
    await _secureStorage.write(
        key: AppConstants.accessTokenKey, value: accessToken);
    await _secureStorage.write(
        key: AppConstants.refreshTokenKey, value: refreshToken);
    if (userId != null) {
      await _secureStorage.write(key: AppConstants.userIdKey, value: userId);
    }
  }

  Future<String?> getAccessToken() =>
      _secureStorage.read(key: AppConstants.accessTokenKey);

  Future<String?> getRefreshToken() =>
      _secureStorage.read(key: AppConstants.refreshTokenKey);

  Future<String?> getUserId() =>
      _secureStorage.read(key: AppConstants.userIdKey);

  Future<void> clearTokens() async {
    await _secureStorage.delete(key: AppConstants.accessTokenKey);
    await _secureStorage.delete(key: AppConstants.refreshTokenKey);
    await _secureStorage.delete(key: AppConstants.userIdKey);
  }
}

class PreferencesStorage {
  PreferencesStorage(this._prefs);
  final SharedPreferences _prefs;

  ThemeMode get themeMode {
    final stored = _prefs.getString(AppConstants.themeKey);
    return ThemeMode.values.firstWhere(
      (e) => e.name == stored,
      orElse: () => ThemeMode.system,
    );
  }

  Future<void> setThemeMode(ThemeMode mode) =>
      _prefs.setString(AppConstants.themeKey, mode.name);

  String get language =>
      _prefs.getString(AppConstants.languageKey) ?? 'English';

  Future<void> setLanguage(String language) =>
      _prefs.setString(AppConstants.languageKey, language);

  bool get pushNotifications =>
      _prefs.getBool(AppConstants.pushNotificationsKey) ?? true;

  Future<void> setPushNotifications(bool value) =>
      _prefs.setBool(AppConstants.pushNotificationsKey, value);

  bool get offlineUploads =>
      _prefs.getBool(AppConstants.offlineUploadsKey) ?? true;

  Future<void> setOfflineUploads(bool value) =>
      _prefs.setBool(AppConstants.offlineUploadsKey, value);

  // Taxonomy JSON cache — stored as raw JSON strings, deserialized by callers.
  String? getCachedCategories() =>
      _prefs.getString(AppConstants.taxonomyCategoriesKey);
  Future<void> cacheCategories(String json) =>
      _prefs.setString(AppConstants.taxonomyCategoriesKey, json);

  String? getCachedDistricts() =>
      _prefs.getString(AppConstants.taxonomyDistrictsKey);
  Future<void> cacheDistricts(String json) =>
      _prefs.setString(AppConstants.taxonomyDistrictsKey, json);

  String? getCachedStates() => _prefs.getString(AppConstants.taxonomyStatesKey);
  Future<void> cacheStates(String json) =>
      _prefs.setString(AppConstants.taxonomyStatesKey, json);
}

final tokenStorageProvider = Provider<TokenStorage>((ref) {
  return TokenStorage(ref.watch(flutterSecureStorageProvider));
});

final preferencesStorageProvider = Provider<PreferencesStorage>((ref) {
  return PreferencesStorage(ref.watch(sharedPreferencesProvider));
});
