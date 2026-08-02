import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_user/core/error/failures.dart';
import 'package:flutter_user/core/error/typedefs.dart';
import 'package:flutter_user/core/features/auth/domain/entities/user.dart';
import 'package:flutter_user/core/features/auth/presentation/providers/personalization_sync_service.dart';
import 'package:flutter_user/core/network/network_info.dart';
import 'package:flutter_user/core/storage/storage_providers.dart';

import '../../../helpers/auth_helpers.dart';

class _FakeNetworkInfo implements NetworkInfo {
  _FakeNetworkInfo({this.connected = true});
  bool connected;

  @override
  Future<bool> get isConnected async => connected;

  @override
  Stream<bool> get connectionStream async* {
    yield connected;
  }
}

void main() {
  late PreferencesStorage prefs;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = PreferencesStorage(await SharedPreferences.getInstance());
  });

  group('syncOnAuthenticated — restore from server', () {
    test(
        'restores language, interests, district, and state when the server has them',
        () async {
      final repo = FakeAuthRepository();
      final service = PersonalizationSyncService(
        authRepository: repo,
        preferencesStorage: prefs,
        networkInfo: _FakeNetworkInfo(),
      );
      const serverUser = User(
        id: 'u1',
        email: 'user@test.com',
        name: 'Test',
        interests: ['politics', 'sports'],
        preferredLanguages: ['te'],
        district: 'Guntur',
        state: 'Andhra Pradesh',
      );

      await service.syncOnAuthenticated(serverUser);

      expect(prefs.languageCode, 'te');
      expect(prefs.interests, {'Politics', 'Sports'});
      expect(prefs.district, 'Guntur');
      expect(prefs.state, 'Andhra Pradesh');
      expect(prefs.lastSyncTimestamp, isNotNull);
      // Restoring from the server must never call back into updateProfile.
      expect(repo.updateProfileCalls, isEmpty);
    });

    test('does not touch local prefs for fields the server left empty',
        () async {
      await prefs.setDistrict('Vijayawada');
      final repo = FakeAuthRepository();
      final service = PersonalizationSyncService(
        authRepository: repo,
        preferencesStorage: prefs,
        networkInfo: _FakeNetworkInfo(),
      );
      const serverUser = User(
        id: 'u1',
        email: 'user@test.com',
        name: 'Test',
        interests: ['technology'],
        // preferredLanguages / state intentionally empty.
      );

      await service.syncOnAuthenticated(serverUser);

      expect(prefs.interests, {'Technology'});
      // Untouched — server had nothing for these fields.
      expect(prefs.district, 'Vijayawada');
    });
  });

  group('syncOnAuthenticated — push local to server', () {
    test('pushes local onboarding selections when the server profile is empty',
        () async {
      await prefs.setLanguageCode('te');
      await prefs.setInterests({'Politics', 'Sports'});
      await prefs.setDistrict('Guntur');
      await prefs.setOnboardingComplete(true);

      final repo = FakeAuthRepository();
      final service = PersonalizationSyncService(
        authRepository: repo,
        preferencesStorage: prefs,
        networkInfo: _FakeNetworkInfo(),
      );
      const emptyServerUser =
          User(id: 'u1', email: 'user@test.com', name: 'Test');

      await service.syncOnAuthenticated(emptyServerUser);

      expect(repo.updateProfileCalls, hasLength(1));
      expect(
          repo.updateProfileCalls.single['interests'], ['politics', 'sports']);
      expect(repo.updateProfileCalls.single['preferredLanguages'], ['te']);
      expect(repo.updateProfileCalls.single['district'], 'Guntur');
      expect(repo.updateProfileCalls.single['state'], 'Andhra Pradesh');
      expect(prefs.lastSyncTimestamp, isNotNull);
    });

    test(
        'does nothing when the server is empty and onboarding was never completed',
        () async {
      final repo = FakeAuthRepository();
      final service = PersonalizationSyncService(
        authRepository: repo,
        preferencesStorage: prefs,
        networkInfo: _FakeNetworkInfo(),
      );
      const emptyServerUser =
          User(id: 'u1', email: 'user@test.com', name: 'Test');

      await service.syncOnAuthenticated(emptyServerUser);

      expect(repo.updateProfileCalls, isEmpty);
    });
  });

  group('offline behavior', () {
    test(
        'pushLocalToServer returns false and makes no server call when offline',
        () async {
      await prefs.setDistrict('Guntur');
      final repo = FakeAuthRepository();
      final service = PersonalizationSyncService(
        authRepository: repo,
        preferencesStorage: prefs,
        networkInfo: _FakeNetworkInfo(connected: false),
      );

      final pushed = await service.pushLocalToServer();

      expect(pushed, isFalse);
      expect(repo.updateProfileCalls, isEmpty);
      // Local value is preserved and remains usable offline.
      expect(prefs.district, 'Guntur');
      expect(prefs.lastSyncTimestamp, isNull);
    });

    test(
        'syncOnAuthenticated swallows a server failure and keeps local prefs intact',
        () async {
      await prefs.setDistrict('Guntur');
      await prefs.setOnboardingComplete(true);
      final repo = FakeAuthRepository(
        updateProfileResult:
            const Left(Failure.server(message: 'backend unavailable')),
      );
      final service = PersonalizationSyncService(
        authRepository: repo,
        preferencesStorage: prefs,
        networkInfo: _FakeNetworkInfo(),
      );
      const emptyServerUser =
          User(id: 'u1', email: 'user@test.com', name: 'Test');

      // Must not throw.
      await service.syncOnAuthenticated(emptyServerUser);

      expect(prefs.district, 'Guntur');
      expect(prefs.lastSyncTimestamp, isNull);
    });

    test(
        'a later pushLocalToServer call succeeds once back online (sync retry)',
        () async {
      await prefs.setDistrict('Guntur');
      final repo = FakeAuthRepository();
      final network = _FakeNetworkInfo(connected: false);
      final service = PersonalizationSyncService(
        authRepository: repo,
        preferencesStorage: prefs,
        networkInfo: network,
      );

      expect(await service.pushLocalToServer(), isFalse);

      network.connected = true;
      expect(await service.pushLocalToServer(), isTrue);
      expect(repo.updateProfileCalls, hasLength(1));
    });
  });

  group('empty preferences default behavior', () {
    test(
        'pushLocalToServer sends empty lists rather than omitting fields when nothing is selected',
        () async {
      final repo = FakeAuthRepository();
      final service = PersonalizationSyncService(
        authRepository: repo,
        preferencesStorage: prefs,
        networkInfo: _FakeNetworkInfo(),
      );

      final pushed = await service.pushLocalToServer();

      expect(pushed, isTrue);
      expect(repo.updateProfileCalls.single['interests'], isEmpty);
      expect(repo.updateProfileCalls.single['district'], isNull);
      expect(repo.updateProfileCalls.single['state'], isNull);
      // Language always has a safe default ('en').
      expect(repo.updateProfileCalls.single['preferredLanguages'], ['en']);
      // Empty suppressions are omitted so server-side merges stay untouched.
      expect(
        repo.updateProfileCalls.single
            .containsKey('suppressedCategorySlugs'),
        isFalse,
      );
    });
  });

  group('suppressed categories', () {
    test('pushLocalToServer includes suppressedCategorySlugs when present',
        () async {
      await prefs.addSuppressedCategory('politics');
      await prefs.addSuppressedCategory('sports');
      final repo = FakeAuthRepository();
      final service = PersonalizationSyncService(
        authRepository: repo,
        preferencesStorage: prefs,
        networkInfo: _FakeNetworkInfo(),
      );

      expect(await service.pushLocalToServer(), isTrue);
      expect(
        repo.updateProfileCalls.single['suppressedCategorySlugs'],
        unorderedEquals(['politics', 'sports']),
      );
    });
  });
}
