import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../constants/app_constants.dart';

/// Must be overridden at app startup with [SharedPreferences.getInstance].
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

/// Key-value backend for [TokenStorage]. In-memory store used during integration tests.
abstract interface class SecureKeyValueStore {
  Future<void> write({required String key, required String? value});
  Future<String?> read({required String key});
  Future<void> delete({required String key});
  Future<void> clear();
}

final class FlutterSecureKeyValueStore implements SecureKeyValueStore {
  FlutterSecureKeyValueStore([FlutterSecureStorage? storage])
      : _storage = storage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(encryptedSharedPreferences: true),
            );

  final FlutterSecureStorage _storage;

  @override
  Future<void> write({required String key, required String? value}) async {
    if (value == null) {
      await _storage.delete(key: key);
      return;
    }
    await _storage.write(key: key, value: value);
  }

  @override
  Future<String?> read({required String key}) => _storage.read(key: key);

  @override
  Future<void> delete({required String key}) => _storage.delete(key: key);

  @override
  Future<void> clear() => _storage.deleteAll();
}

final class MemorySecureKeyValueStore implements SecureKeyValueStore {
  MemorySecureKeyValueStore();

  static final MemorySecureKeyValueStore integrationInstance =
      MemorySecureKeyValueStore();

  final Map<String, String> _data = {};

  @override
  Future<void> write({required String key, required String? value}) async {
    if (value == null) {
      _data.remove(key);
      return;
    }
    _data[key] = value;
  }

  @override
  Future<String?> read({required String key}) async => _data[key];

  @override
  Future<void> delete({required String key}) async => _data.remove(key);

  @override
  Future<void> clear() async => _data.clear();
}

/// Stores auth tokens using secure storage (or in-memory during integration tests).
class TokenStorage {
  TokenStorage(this._store);
  final SecureKeyValueStore _store;

  static const _accessKey = AppConstants.accessTokenKey;
  static const _refreshKey = AppConstants.refreshTokenKey;
  static const _userIdKey = AppConstants.userIdKey;
  static const _userEmailKey = 'user_email';

  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
    String? userId,
  }) async {
    await _store.write(key: _accessKey, value: accessToken);
    await _store.write(key: _refreshKey, value: refreshToken);
    if (userId != null) {
      await _store.write(key: _userIdKey, value: userId);
    }
  }

  Future<String?> getAccessToken() => _store.read(key: _accessKey);

  Future<String?> getRefreshToken() => _store.read(key: _refreshKey);

  Future<String?> getUserId() => _store.read(key: _userIdKey);

  Future<String?> getUserEmail() => _store.read(key: _userEmailKey);

  Future<void> clearTokens() async {
    await _store.delete(key: _accessKey);
    await _store.delete(key: _refreshKey);
    await _store.delete(key: _userIdKey);
  }
}

/// Stores non-sensitive preferences via SharedPreferences.
/// Extends [ChangeNotifier] so GoRouter can refresh after onboarding / locale changes.
class PreferencesStorage extends ChangeNotifier {
  PreferencesStorage(this._prefs);
  final SharedPreferences _prefs;

  static const _themeKey = AppConstants.themeKey;
  static const _langKey = AppConstants.languageKey;
  static const _regionKey = AppConstants.regionIdKey;
  static const _districtKey = 'district';
  static const _stateKey = 'state';
  static const _mandalIdKey = 'mandal_id';
  static const _mandalNameKey = 'mandal_name';
  static const _localityIdKey = 'locality_id';
  static const _localityNameKey = 'locality_name';
  static const _feedResumeIndexKey = 'feed_resume_index';
  static const _zodiacSignKey = 'zodiac_sign';
  static const _onboardingKey = AppConstants.onboardingCompleteKey;
  static const _onboardingResumePathKey = 'onboarding_resume_path';
  static const _lastSyncKey = AppConstants.lastSyncKey;
  static const _pendingOtpEmailKey = 'pending_otp_email';
  static const notificationsEnabledKey = 'notifications_enabled';
  static const notificationPermissionRequestedKey =
      'notification_permission_requested';

  // ── Theme ───────────────────────────────────────────────────────────────

  ThemeMode get themeMode {
    final stored = _prefs.getString(_themeKey);
    return ThemeMode.values.firstWhere(
      (e) => e.name == stored,
      orElse: () => ThemeMode.system,
    );
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    await _prefs.setString(_themeKey, mode.name);
    notifyListeners();
  }

  // ── Language ────────────────────────────────────────────────────────────

  String get languageCode => _prefs.getString(_langKey) ?? 'en';

  Future<void> setLanguageCode(String code) async {
    await _prefs.setString(_langKey, code);
    notifyListeners();
  }

  // ── OTP restoration ───────────────────────────────────────────────────

  String? get pendingOtpEmail => _prefs.getString(_pendingOtpEmailKey);

  Future<void> setPendingOtpEmail(String email) async {
    await _prefs.setString(_pendingOtpEmailKey, email);
    notifyListeners();
  }

  Future<void> clearPendingOtpEmail() async {
    await _prefs.remove(_pendingOtpEmailKey);
    notifyListeners();
  }

  // ── Region / District ──────────────────────────────────────────────────

  String? get regionId => _prefs.getString(_regionKey);

  Future<void> setRegionId(String? id) async {
    if (id == null) {
      await _prefs.remove(_regionKey);
    } else {
      await _prefs.setString(_regionKey, id);
    }
    notifyListeners();
  }

  String? get district => _prefs.getString(_districtKey);

  Future<void> setDistrict(String? district) async {
    if (district == null) {
      await _prefs.remove(_districtKey);
    } else {
      await _prefs.setString(_districtKey, district);
      // Every district currently offered in onboarding/settings belongs to
      // Andhra Pradesh (see district_selection_page.dart) — there is no
      // multi-state picker yet, so state is derived directly from district
      // rather than collected separately.
      await _prefs.setString(_stateKey, 'Andhra Pradesh');
    }
    notifyListeners();
  }

  String? get state => _prefs.getString(_stateKey);

  Future<void> setState(String? state) async {
    if (state == null) {
      await _prefs.remove(_stateKey);
    } else {
      await _prefs.setString(_stateKey, state);
    }
    notifyListeners();
  }

  // ── Hyperlocal (mandal / locality) ────────────────────────────────────────

  String? get mandalId => _prefs.getString(_mandalIdKey);
  String? get mandalName => _prefs.getString(_mandalNameKey);

  Future<void> setMandal({String? id, String? name}) async {
    if (id == null) {
      await _prefs.remove(_mandalIdKey);
      await _prefs.remove(_mandalNameKey);
      // A district-level reset also clears the deeper locality level.
      await setLocality(id: null);
    } else {
      await _prefs.setString(_mandalIdKey, id);
      if (name != null) await _prefs.setString(_mandalNameKey, name);
    }
    notifyListeners();
  }

  String? get localityId => _prefs.getString(_localityIdKey);
  String? get localityName => _prefs.getString(_localityNameKey);

  Future<void> setLocality({String? id, String? name}) async {
    if (id == null) {
      await _prefs.remove(_localityIdKey);
      await _prefs.remove(_localityNameKey);
    } else {
      await _prefs.setString(_localityIdKey, id);
      if (name != null) await _prefs.setString(_localityNameKey, name);
    }
    notifyListeners();
  }

  // ── Reading position (resume) ─────────────────────────────────────────────

  int get feedResumeIndex => _prefs.getInt(_feedResumeIndexKey) ?? 0;

  Future<void> setFeedResumeIndex(int index) async {
    await _prefs.setInt(_feedResumeIndexKey, index < 0 ? 0 : index);
    // No notifyListeners: this is written on every page flip and must not
    // trigger router/provider rebuilds.
  }

  // ── Zodiac sign (horoscope) ───────────────────────────────────────────────

  String? get zodiacSign => _prefs.getString(_zodiacSignKey);

  Future<void> setZodiacSign(String? sign) async {
    if (sign == null) {
      await _prefs.remove(_zodiacSignKey);
    } else {
      await _prefs.setString(_zodiacSignKey, sign);
    }
    notifyListeners();
  }

  // ── Interests ───────────────────────────────────────────────────────────

  static const _interestKeys = [
    'interests-politics',
    'interests-sports',
    'interests-entertainment',
    'interests-technology',
    'interests-business',
    'interests-health',
    'interests-education',
    'interests-science',
    'interests-environment',
    'interests-lifestyle',
    'interests-crime',
    'interests-weather',
  ];

  Set<String> get interests => _interestKeys
      .map((k) => _prefs.getString(k) ?? '')
      .where((s) => s.isNotEmpty)
      .toSet();

  Future<void> setInterests(Set<String> interests) async {
    await Future.forEach(_interestKeys, (k) => _prefs.remove(k));
    for (final interest in interests) {
      final key = 'interests-${interest.toLowerCase()}';
      await _prefs.setString(key, interest);
    }
    notifyListeners();
  }

  // ── Suppressed categories ──────────────────────────────────────────────
  // Category slugs the user asked to see fewer of, via "Why you're seeing
  // this?" → "Show fewer like this". Persisted locally for instant feed
  // filtering and mirrored to the backend (best-effort) so it follows the
  // account. Stored as a newline-delimited slug list (no JSON dependency,
  // and slugs never contain newlines).
  static const _suppressedCategoriesKey = 'suppressed_categories';

  Set<String> get suppressedCategories {
    final raw = _prefs.getString(_suppressedCategoriesKey);
    if (raw == null || raw.isEmpty) return const {};
    return raw
        .split('\n')
        .map((s) => s.trim().toLowerCase())
        .where((s) => s.isNotEmpty)
        .toSet();
  }

  Future<void> addSuppressedCategory(String slug) async {
    final normalized = slug.trim().toLowerCase();
    if (normalized.isEmpty) return;
    final next = {...suppressedCategories, normalized};
    await _prefs.setString(_suppressedCategoriesKey, next.join('\n'));
    notifyListeners();
  }

  Future<void> removeSuppressedCategory(String slug) async {
    final normalized = slug.trim().toLowerCase();
    final next = suppressedCategories.where((s) => s != normalized).toSet();
    if (next.isEmpty) {
      await _prefs.remove(_suppressedCategoriesKey);
    } else {
      await _prefs.setString(_suppressedCategoriesKey, next.join('\n'));
    }
    notifyListeners();
  }

  // ── Onboarding ─────────────────────────────────────────────────────────

  bool get onboardingComplete => _prefs.getBool(_onboardingKey) ?? false;

  Future<void> setOnboardingComplete(bool value) async {
    await _prefs.setBool(_onboardingKey, value);
    if (value) {
      await _prefs.remove(_onboardingResumePathKey);
    }
    notifyListeners();
  }

  String get onboardingResumePath =>
      _prefs.getString(_onboardingResumePathKey) ?? '/language';

  Future<void> setOnboardingResumePath(String path) async {
    await _prefs.setString(_onboardingResumePathKey, path);
    notifyListeners();
  }

  // ── Sync ───────────────────────────────────────────────────────────────

  DateTime? get lastSyncTimestamp {
    final millis = _prefs.getInt(_lastSyncKey);
    return millis == null ? null : DateTime.fromMillisecondsSinceEpoch(millis);
  }

  Future<void> setLastSyncTimestamp(DateTime timestamp) async {
    await _prefs.setInt(_lastSyncKey, timestamp.millisecondsSinceEpoch);
    notifyListeners();
  }

  // ── Generic bool ──────────────────────────────────────────────────────

  bool getBool(String key) => _prefs.getBool(key) ?? false;

  Future<void> setBool(String key, bool value) async {
    await _prefs.setBool(key, value);
    notifyListeners();
  }

  // ── Cache management ───────────────────────────────────────────────────

  /// Removes cache-related keys only. Preserves auth, language, onboarding, theme.
  Future<void> clearCache() async {
    await _prefs.remove(_lastSyncKey);
    // Clear any article / feed cache keys here as they are added
    // e.g. await _prefs.remove('cached_articles');
    notifyListeners();
  }

  /// Removes all stored preferences — use only for full logout / reset.
  Future<void> clearAll() async {
    await _prefs.clear();
    notifyListeners();
  }

  /// Removes a single preference key. Notifies listeners so Riverpod rebuilds.
  Future<void> remove(String key) async {
    await _prefs.remove(key);
    notifyListeners();
  }
}

// ── Providers ────────────────────────────────────────────────────────────────

final tokenStorageProvider = Provider<TokenStorage>((ref) {
  if (const bool.fromEnvironment('INTEGRATION_TEST_MODE')) {
    return TokenStorage(MemorySecureKeyValueStore.integrationInstance);
  }
  return TokenStorage(FlutterSecureKeyValueStore(
    ref.watch(flutterSecureStorageProvider),
  ));
});

final preferencesStorageProvider = Provider<PreferencesStorage>((ref) {
  return PreferencesStorage(ref.watch(sharedPreferencesProvider));
});
