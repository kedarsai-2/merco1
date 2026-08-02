import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../network/network_info.dart';
import '../../../../storage/storage_providers.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import 'repository_providers.dart';

/// Synchronizes onboarding personalization (language, interests, district,
/// state) between local device storage and the authenticated backend user
/// profile.
///
/// Onboarding in this app runs *before* authentication (see
/// `notification_permissions_page.dart`'s `_finishOnboarding`), so there is
/// no user profile to save to yet at the moment onboarding completes. The
/// natural sync point is instead "whenever the app has a freshly
/// authenticated user" — app restart with a valid session, or immediately
/// after OTP login — which is when [syncOnAuthenticated] should be called.
///
/// - If the server already has personalization saved, it wins and is
///   restored into local storage (server-backed selections survive
///   reinstall / new device).
/// - If the server has nothing yet but the device completed onboarding
///   locally, those choices are pushed up so they become the user's
///   authenticated profile.
///
/// All server calls are best-effort: network/server failures are swallowed
/// so the device keeps working from its local cache offline, and the next
/// successful [syncOnAuthenticated] or [pushLocalToServer] call retries.
class PersonalizationSyncService {
  PersonalizationSyncService({
    required AuthRepository authRepository,
    required PreferencesStorage preferencesStorage,
    required NetworkInfo networkInfo,
  })  : _authRepository = authRepository,
        _preferencesStorage = preferencesStorage,
        _networkInfo = networkInfo;

  final AuthRepository _authRepository;
  final PreferencesStorage _preferencesStorage;
  final NetworkInfo _networkInfo;

  Future<void> syncOnAuthenticated(User user) async {
    try {
      if (_hasServerPersonalization(user)) {
        await _restoreFromServer(user);
      } else if (_preferencesStorage.onboardingComplete) {
        await pushLocalToServer();
      }
    } catch (_) {
      // Best-effort — never block auth on a sync failure.
    }
  }

  bool _hasServerPersonalization(User user) {
    return user.preferredLanguages.isNotEmpty ||
        user.interests.isNotEmpty ||
        (user.district?.isNotEmpty ?? false);
  }

  Future<void> _restoreFromServer(User user) async {
    if (user.preferredLanguages.isNotEmpty) {
      await _preferencesStorage.setLanguageCode(user.preferredLanguages.first);
    }
    if (user.interests.isNotEmpty) {
      await _preferencesStorage.setInterests(
        user.interests.map(_toDisplayLabel).toSet(),
      );
    }
    if (user.district?.isNotEmpty ?? false) {
      await _preferencesStorage.setDistrict(user.district);
    }
    if (user.state?.isNotEmpty ?? false) {
      await _preferencesStorage.setState(user.state);
    }
    await _preferencesStorage.setLastSyncTimestamp(DateTime.now());
  }

  /// Pushes the device's current local selections to the backend profile.
  /// Returns `false` (without throwing) when offline or the request fails —
  /// callers should treat that as "still local-only, try again later".
  Future<bool> pushLocalToServer() async {
    if (!await _networkInfo.isConnected) return false;

    final interests = _preferencesStorage.interests
        .map((interest) => interest.toLowerCase())
        .toList();
    final district = _preferencesStorage.district;
    final state = _preferencesStorage.state;
    final suppressed = _preferencesStorage.suppressedCategories.toList();

    final result = await _authRepository.updateProfile(
      interests: interests,
      preferredLanguages: [_preferencesStorage.languageCode],
      district: district,
      state: state,
      mandalId: _preferencesStorage.mandalId,
      localityId: _preferencesStorage.localityId,
      suppressedCategorySlugs: suppressed.isEmpty ? null : suppressed,
    );

    if (result.isLeft) return false;
    await _preferencesStorage.setLastSyncTimestamp(DateTime.now());
    return true;
  }

  /// "Politics" <- "politics" — mirrors the exact display strings used by
  /// the onboarding/settings interest pickers (see interests_selection_page.dart).
  String _toDisplayLabel(String slug) {
    if (slug.isEmpty) return slug;
    return slug[0].toUpperCase() + slug.substring(1).toLowerCase();
  }
}

final personalizationSyncServiceProvider =
    Provider<PersonalizationSyncService>((ref) {
  return PersonalizationSyncService(
    authRepository: ref.watch(authRepositoryProvider),
    preferencesStorage: ref.watch(preferencesStorageProvider),
    networkInfo: ref.watch(networkInfoProvider),
  );
});
