import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../network/network_connectivity.dart';
import '../database/database_service.dart';
import '../../features/content/domain/models/article_model.dart';

class OfflineModeState {
  final bool isOffline;
  final bool isSyncing;
  final DateTime? lastSyncTime;
  final int offlineCount;
  final List<Article> pendingOperations;
  final String? syncError;

  const OfflineModeState({
    required this.isOffline,
    required this.isSyncing,
    this.lastSyncTime,
    this.offlineCount = 0,
    this.pendingOperations = const [],
    this.syncError,
  });

  OfflineModeState copyWith({
    bool? isOffline,
    bool? isSyncing,
    DateTime? lastSyncTime,
    int? offlineCount,
    List<Article>? pendingOperations,
    String? syncError,
  }) {
    return OfflineModeState(
      isOffline: isOffline ?? this.isOffline,
      isSyncing: isSyncing ?? this.isSyncing,
      lastSyncTime: lastSyncTime ?? this.lastSyncTime,
      offlineCount: offlineCount ?? this.offlineCount,
      pendingOperations: pendingOperations ?? this.pendingOperations,
      syncError: syncError ?? this.syncError,
    );
  }
}

class OfflineModeProvider extends StateNotifier<OfflineModeState> {
  final Ref ref;
  final DatabaseService _databaseService;
  final NetworkConnectivity _networkConnectivity;

  OfflineModeProvider(this.ref)
      : _databaseService = ref.read(databaseServiceProvider),
        _networkConnectivity = ref.read(networkConnectivityProvider),
        super(const OfflineModeState(
          isOffline: false,
          isSyncing: false,
        )) {
    _initializeListeners();
  }

  void _initializeListeners() {
    _networkConnectivity.addListener(_onConnectivityChanged);
  }

  void _onConnectivityChanged() {
    if (_networkConnectivity.isConnected && !state.isSyncing) {
      _syncOfflineData();
    }
  }

  Future<void> _syncOfflineData() async {
    state = state.copyWith(isSyncing: true);

    try {
      // Sync bookmarks
      final offlineArticles = await _databaseService.getArticles();
      final pendingBookmarks =
          offlineArticles.where((a) => a.isBookmarked).toList();

      for (final article in pendingBookmarks) {
        // Simulate sync with backend
        await _syncBookmark(article.id, true);
      }

      state = state.copyWith(
        isSyncing: false,
        lastSyncTime: DateTime.now(),
        pendingOperations: [],
        syncError: null,
      );
    } catch (e) {
      state = state.copyWith(
        isSyncing: false,
        syncError: e.toString(),
      );
    }
  }

  Future<void> markForOffline(String articleId) async {
    if (_networkConnectivity.isConnected) return;

    // Cache the article for offline access
    final article = await _databaseService.getArticle(articleId);
    if (article != null) {
      state = state.copyWith(
        offlineCount: state.offlineCount + 1,
        pendingOperations: [...state.pendingOperations, article],
      );
    }
  }

  Future<bool> _syncBookmark(String articleId, bool isBookmarked) async {
    try {
      // In a real app, this would make an API call
      // await _apiService.syncBookmark(articleId, isBookmarked);

      // Update local database
      if (isBookmarked) {
        await _databaseService.addBookmark(articleId);
      } else {
        await _databaseService.removeBookmark(articleId);
      }

      return true;
    } catch (e) {
      return false;
    }
  }

  Future<void> cacheArticle(Article article) async {
    await _databaseService.insertArticle(article);
    state = state.copyWith(offlineCount: state.offlineCount + 1);
  }

  Future<List<Article>> getCachedArticles() async {
    return await _databaseService.getArticles();
  }

  Future<void> clearOfflineCache() async {
    await _databaseService.clearDatabase();
    state = state.copyWith(
      offlineCount: 0,
      pendingOperations: [],
    );
  }

  @override
  void dispose() {
    _networkConnectivity.removeListener(_onConnectivityChanged);
    super.dispose();
  }
}

final offlineModeProvider =
    StateNotifierProvider<OfflineModeProvider, OfflineModeState>((ref) {
  return OfflineModeProvider(ref);
});
