import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../network/dio_client.dart';
import '../../../network/network_info.dart';
import '../../../storage/storage_providers.dart';
import '../../auth/auth_providers.dart';
import '../data/local_reporter_repository.dart';
import '../data/reporter_api_client.dart';
import '../data/taxonomy_repository.dart';
import '../domain/models.dart';

final localReporterRepositoryProvider = Provider<LocalReporterRepository>(
  (ref) => LocalReporterRepository(),
);

final reporterApiClientProvider = Provider<ReporterApiClient?>((ref) {
  final auth = ref.watch(authStateProvider);
  if (!auth.isAuthenticated || auth.userId == null) return null;
  return ReporterApiClient(ref.watch(dioProvider), authorId: auth.userId!);
});

final settingsProvider =
    StateNotifierProvider<SettingsNotifier, ReporterSettings>((ref) {
  return SettingsNotifier(ref.watch(preferencesStorageProvider));
});

class ReporterSettings {
  const ReporterSettings({
    this.themeMode = ThemeMode.system,
    this.language = 'English',
    this.pushNotifications = true,
    this.offlineUploads = true,
  });

  final ThemeMode themeMode;
  final String language;
  final bool pushNotifications;
  final bool offlineUploads;

  ReporterSettings copyWith({
    ThemeMode? themeMode,
    String? language,
    bool? pushNotifications,
    bool? offlineUploads,
  }) {
    return ReporterSettings(
      themeMode: themeMode ?? this.themeMode,
      language: language ?? this.language,
      pushNotifications: pushNotifications ?? this.pushNotifications,
      offlineUploads: offlineUploads ?? this.offlineUploads,
    );
  }
}

class SettingsNotifier extends StateNotifier<ReporterSettings> {
  SettingsNotifier(this._prefs) : super(_loadInitial(_prefs));
  final PreferencesStorage _prefs;

  static ReporterSettings _loadInitial(PreferencesStorage prefs) {
    return ReporterSettings(
      themeMode: prefs.themeMode,
      language: prefs.language,
      pushNotifications: prefs.pushNotifications,
      offlineUploads: prefs.offlineUploads,
    );
  }

  void setTheme(ThemeMode mode) {
    state = state.copyWith(themeMode: mode);
    _prefs.setThemeMode(mode);
  }

  void setLanguage(String language) {
    state = state.copyWith(language: language);
    _prefs.setLanguage(language);
  }

  void togglePush(bool value) {
    state = state.copyWith(pushNotifications: value);
    _prefs.setPushNotifications(value);
  }

  void toggleOfflineUploads(bool value) {
    state = state.copyWith(offlineUploads: value);
    _prefs.setOfflineUploads(value);
  }
}

final reporterStateProvider =
    StateNotifierProvider<ReporterNotifier, ReporterViewState>((ref) {
  return ReporterNotifier(
    localRepository: ref.watch(localReporterRepositoryProvider),
    apiClient: ref.watch(reporterApiClientProvider),
    networkInfo: ref.watch(networkInfoProvider),
    authState: ref.watch(authStateProvider),
  );
});

class ReporterNotifier extends StateNotifier<ReporterViewState> {
  ReporterNotifier({
    required LocalReporterRepository localRepository,
    required ReporterApiClient? apiClient,
    required NetworkInfo networkInfo,
    required AuthState authState,
    bool loadOnInit = true,
  })  : _localRepository = localRepository,
        _apiClient = apiClient,
        _networkInfo = networkInfo,
        super(ReporterViewState(
          isLoading: true,
          data: localRepository.seed(),
        )) {
    if (loadOnInit && authState.isAuthenticated) {
      loadDashboard();
    } else {
      state = state.copyWith(isLoading: false);
    }
  }

  final LocalReporterRepository _localRepository;
  final ReporterApiClient? _apiClient;
  final NetworkInfo _networkInfo;

  Future<void> loadDashboard() async {
    state = state.copyWith(isLoading: true, clearError: true);
    final api = _apiClient;
    if (api == null) {
      state = state.copyWith(
        isLoading: false,
        data: _localRepository.seed(),
        isOffline: true,
      );
      return;
    }

    final online = await _networkInfo.isConnected;
    if (!online) {
      state = state.copyWith(
        isLoading: false,
        data: _mergeWithLocalAssignments(_localRepository.seed()),
        isOffline: true,
        error: 'Offline mode — showing cached assignments.',
      );
      return;
    }

    try {
      final profile = await api.fetchProfile();
      final stories = await api.fetchStories();
      final assignments = await api.fetchAssignments();
      final local = _localRepository.seed();
      state = state.copyWith(
        isLoading: false,
        isOffline: false,
        data: local.copyWith(
          profile: profile,
          stories: stories,
          assignments: assignments,
        ),
      );
    } catch (e) {
      if (kDebugMode) {
        state = state.copyWith(
          isLoading: false,
          isOffline: true,
          data: _localRepository.seed(),
          error: 'Could not reach the server. Showing your last saved assignments.',
        );
      } else {
        state = state.copyWith(
          isLoading: false,
          error: _formatError(e),
        );
      }
    }
  }

  ReporterState _mergeWithLocalAssignments(ReporterState local) => local;

  String _formatError(Object e) {
    if (e is DioException) {
      final data = e.response?.data;
      if (data is Map && data['message'] != null) {
        return data['message'].toString();
      }
      if (e.type == DioExceptionType.connectionError ||
          e.type == DioExceptionType.connectionTimeout) {
        return 'No internet connection. Check your network and try again.';
      }
      return 'Could not load your dashboard. Tap Retry to try again.';
    }
    return 'Something went wrong. Please try again.';
  }

  Future<void> acceptAssignment(String id) async {
    final api = _apiClient;
    if (api != null) {
      try {
        final updated = await api.acceptAssignment(id);
        state = state.copyWith(
          data: state.data.copyWith(
            assignments: [
              for (final a in state.data.assignments)
                a.id == id ? updated : a,
            ],
          ),
          clearError: true,
        );
        return;
      } catch (e) {
        state = state.copyWith(error: _formatError(e));
        rethrow;
      }
    }
    state = state.copyWith(
      data: state.data.copyWith(
        assignments: [
          for (final a in state.data.assignments)
            a.id == id ? a.copyWith(status: AssignmentStatus.accepted) : a,
        ],
      ),
    );
  }

  Future<void> declineAssignment(String id) async {
    final api = _apiClient;
    if (api != null) {
      try {
        final updated = await api.declineAssignment(id);
        state = state.copyWith(
          data: state.data.copyWith(
            assignments: [
              for (final a in state.data.assignments)
                a.id == id ? updated : a,
            ],
          ),
          clearError: true,
        );
        return;
      } catch (e) {
        state = state.copyWith(error: _formatError(e));
        rethrow;
      }
    }
    state = state.copyWith(
      data: state.data.copyWith(
        assignments: [
          for (final a in state.data.assignments)
            a.id == id ? a.copyWith(status: AssignmentStatus.declined) : a,
        ],
      ),
    );
  }

  Future<void> saveDraft(ReporterStory story) async {
    final exists = state.data.stories.any((s) => s.id == story.id);
    state = state.copyWith(
      data: state.data.copyWith(
        stories: exists
            ? [
                for (final s in state.data.stories) s.id == story.id ? story : s,
              ]
            : [story, ...state.data.stories],
      ),
      clearError: true,
    );

    final api = _apiClient;
    if (api == null) return;

    try {
      final saved = await api.upsertStory(story);
      state = state.copyWith(
        data: state.data.copyWith(
          stories: [
            for (final s in state.data.stories)
              s.id == story.id ? saved : s,
          ],
        ),
      );
    } catch (e) {
      state = state.copyWith(
        error: 'Could not save draft to the server. Your changes are saved on this device.',
      );
      rethrow;
    }
  }

  Future<void> submitStory(ReporterStory story) async {
    final pending = story.copyWith(status: StoryStatus.pendingReview);

    final api = _apiClient;
    if (api == null) {
      // No API — save locally and show a warning
      await saveDraft(pending);
      return;
    }

    try {
      final submitted = await api.submitForReview(pending);
      state = state.copyWith(
        data: state.data.copyWith(
          stories: [
            for (final s in state.data.stories)
              s.id == story.id ? submitted : s,
          ],
        ),
        clearError: true,
      );
    } catch (e) {
      state = state.copyWith(error: _formatError(e));
      rethrow;
    }
  }

  Future<void> addMedia(MediaType type) async {
    final api = _apiClient;
    final placeholder = type == MediaType.image
        ? 'field-photo.jpg'
        : 'interview-clip.mp4';
    final mimeType = type == MediaType.image ? 'image/jpeg' : 'video/mp4';
    const bytes = <int>[0xFF, 0xD8, 0xFF, 0xE0];

    if (api != null) {
      try {
        final uploaded = await api.uploadMedia(
          fileName: placeholder,
          mimeType: mimeType,
          bytes: bytes,
          type: type,
        );
        state = state.copyWith(
          data: state.data.copyWith(media: [uploaded, ...state.data.media]),
          clearError: true,
        );
        return;
      } catch (e) {
        state = state.copyWith(error: _formatError(e));
        rethrow;
      }
    }

    state = state.copyWith(
      data: state.data.copyWith(
        media: [
          ReporterMedia(
            id: 'media-${DateTime.now().millisecondsSinceEpoch}',
            name: placeholder,
            type: type,
            uploadedAt: DateTime.now(),
            progress: 1,
          ),
          ...state.data.media,
        ],
      ),
    );
  }

  void markNotificationsRead() {
    state = state.copyWith(
      data: state.data.copyWith(
        notifications: [
          for (final n in state.data.notifications)
            ReporterNotification(
              id: n.id,
              title: n.title,
              body: n.body,
              createdAt: n.createdAt,
              unread: false,
            ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Taxonomy provider — categories, districts, states
// ---------------------------------------------------------------------------

final taxonomyRepositoryProvider = Provider<TaxonomyRepository>((ref) {
  return TaxonomyRepository(ref.watch(dioProvider));
});

/// Immutable snapshot of loaded taxonomy data exposed to the UI.
class TaxonomyViewState {
  const TaxonomyViewState({
    this.isLoading = false,
    this.error,
    this.categories = const [],
    this.districts = const [],
    this.states = const [],
  });

  final bool isLoading;
  final String? error;
  final List<TaxonomyCategory> categories;
  final List<TaxonomyDistrict> districts;
  final List<GeoState> states;

  bool get isEmpty =>
      !isLoading && categories.isEmpty && districts.isEmpty && states.isEmpty;

  /// Districts filtered to [stateName]. Returns all districts when [stateName]
  /// is null or empty (i.e. no state has been selected yet).
  List<TaxonomyDistrict> districtsForState(String? stateName) =>
      (stateName == null || stateName.isEmpty)
          ? districts
          : districts.where((d) => d.state == stateName).toList();

  bool isCategoryValid(String? id) =>
      id == null || categories.any((c) => c.id == id);

  bool isDistrictValid(String? id) =>
      id == null || districts.any((d) => d.id == id);

  TaxonomyViewState copyWith({
    bool? isLoading,
    String? error,
    List<TaxonomyCategory>? categories,
    List<TaxonomyDistrict>? districts,
    List<GeoState>? states,
    bool clearError = false,
  }) =>
      TaxonomyViewState(
        isLoading: isLoading ?? this.isLoading,
        error: clearError ? null : (error ?? this.error),
        categories: categories ?? this.categories,
        districts: districts ?? this.districts,
        states: states ?? this.states,
      );
}

final taxonomyProvider =
    StateNotifierProvider<TaxonomyNotifier, TaxonomyViewState>((ref) {
  return TaxonomyNotifier(
    repository: ref.watch(taxonomyRepositoryProvider),
    prefs: ref.watch(preferencesStorageProvider),
    networkInfo: ref.watch(networkInfoProvider),
  );
});

class TaxonomyNotifier extends StateNotifier<TaxonomyViewState> {
  TaxonomyNotifier({
    required TaxonomyRepository repository,
    required PreferencesStorage prefs,
    required NetworkInfo networkInfo,
    bool loadOnInit = true,
  })  : _repository = repository,
        _prefs = prefs,
        _networkInfo = networkInfo,
        super(_seedFromCache(prefs)) {
    if (loadOnInit) load();
  }

  final TaxonomyRepository _repository;
  final PreferencesStorage _prefs;
  final NetworkInfo _networkInfo;

  /// Seeds the initial state synchronously from SharedPreferences cache.
  static TaxonomyViewState _seedFromCache(PreferencesStorage prefs) {
    final catJson = prefs.getCachedCategories();
    final distJson = prefs.getCachedDistricts();
    final stateJson = prefs.getCachedStates();
    return TaxonomyViewState(
      isLoading: true,
      categories: catJson != null
          ? TaxonomyCategory.listFromJsonString(catJson)
          : const [],
      districts: distJson != null
          ? TaxonomyDistrict.listFromJsonString(distJson)
          : const [],
      states: stateJson != null
          ? GeoState.listFromJsonString(stateJson)
          : const [],
    );
  }

  /// Fetches all taxonomy from the API. Falls back to whatever is in state
  /// (which may be cache data) on network failure. Call [retry] to re-attempt.
  Future<void> load() async {
    state = state.copyWith(isLoading: true, clearError: true);

    final online = await _networkInfo.isConnected;
    if (!online) {
      final hasData = state.categories.isNotEmpty ||
          state.districts.isNotEmpty ||
          state.states.isNotEmpty;
      state = state.copyWith(
        isLoading: false,
        error: hasData
            ? null
            : 'No internet connection. Category and district lists are unavailable.',
      );
      return;
    }

    String? catError;
    String? distError;
    String? stateError;

    List<TaxonomyCategory> cats = state.categories;
    List<TaxonomyDistrict> dists = state.districts;
    List<GeoState> geoStates = state.states;

    try {
      cats = await _repository.fetchCategories();
      await _prefs.cacheCategories(TaxonomyCategory.listToJsonString(cats));
    } catch (e) {
      catError = 'Could not load categories.';
    }

    try {
      dists = await _repository.fetchDistricts();
      await _prefs.cacheDistricts(TaxonomyDistrict.listToJsonString(dists));
    } catch (e) {
      distError = 'Could not load districts.';
    }

    try {
      geoStates = await _repository.fetchStates();
      await _prefs.cacheStates(GeoState.listToJsonString(geoStates));
    } catch (e) {
      stateError = 'Could not load states.';
    }

    final errors = [catError, distError, stateError].whereType<String>();
    state = state.copyWith(
      isLoading: false,
      categories: cats,
      districts: dists,
      states: geoStates,
      error: errors.isNotEmpty ? errors.join(' ') : null,
      clearError: errors.isEmpty,
    );
  }

  Future<void> retry() => load();
}
