import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import '../constants/app_constants.dart';
import '../network/network_info.dart';
import '../storage/storage_providers.dart';

/// Coordinates offline-first reads and background sync when connectivity returns.
class OfflineSyncManager {
  OfflineSyncManager({
    required this.networkInfo,
    required this.preferencesStorage,
    required this.articlesBox,
    required this.cacheBox,
  });

  final NetworkInfo networkInfo;
  final PreferencesStorage preferencesStorage;
  final Box<dynamic> articlesBox;
  final Box<dynamic> cacheBox;

  Stream<bool> get onlineStream => networkInfo.connectionStream;

  Future<bool> get isOnline => networkInfo.isConnected;

  Future<void> markSynced() =>
      preferencesStorage.setLastSyncTimestamp(DateTime.now());

  Future<T> readWithCache<T>({
    required String cacheKey,
    required Future<T> Function() fetchRemote,
    required T Function(Map<String, dynamic> json) decodeCached,
    required Map<String, dynamic> Function(T value) encode,
    Duration ttl = AppConstants.feedCacheDuration,
  }) async {
    final cached = cacheBox.get(cacheKey);
    final cachedAt = cacheBox.get('${cacheKey}_at') as int?;

    if (!await isOnline) {
      if (cached is Map<String, dynamic>) return decodeCached(cached);
      throw StateError('No cached data for $cacheKey while offline');
    }

    final isFresh = cachedAt != null &&
        DateTime.now().millisecondsSinceEpoch - cachedAt < ttl.inMilliseconds;

    if (isFresh && cached is Map<String, dynamic>) {
      return decodeCached(cached);
    }

    final remote = await fetchRemote();
    await cacheBox.put(cacheKey, encode(remote));
    await cacheBox.put(
      '${cacheKey}_at',
      DateTime.now().millisecondsSinceEpoch,
    );
    await markSynced();
    return remote;
  }

  Future<void> clearCache() async {
    await cacheBox.clear();
  }
}

final articlesBoxProvider = Provider<Box<dynamic>>((ref) {
  return Hive.box(AppConstants.articlesBox);
});

final cacheBoxProvider = Provider<Box<dynamic>>((ref) {
  return Hive.box(AppConstants.cacheBox);
});

final offlineSyncManagerProvider = Provider<OfflineSyncManager>((ref) {
  return OfflineSyncManager(
    networkInfo: ref.watch(networkInfoProvider),
    preferencesStorage: ref.watch(preferencesStorageProvider),
    articlesBox: ref.watch(articlesBoxProvider),
    cacheBox: ref.watch(cacheBoxProvider),
  );
});
