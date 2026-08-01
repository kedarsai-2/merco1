import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

import 'package:flutter_reporter/core/features/reporter/data/reporter_api_client.dart';
import 'package:flutter_reporter/core/features/reporter/data/taxonomy_repository.dart';
import 'package:flutter_reporter/core/features/reporter/domain/models.dart';
import 'package:flutter_reporter/core/features/reporter/presentation/reporter_providers.dart';
import 'package:flutter_reporter/core/network/network_info.dart';
import 'package:flutter_reporter/core/storage/storage_providers.dart';

// ---------------------------------------------------------------------------
// Fakes
// ---------------------------------------------------------------------------

class FakeTaxonomyRepository extends TaxonomyRepository {
  FakeTaxonomyRepository({
    List<TaxonomyCategory>? categories,
    List<TaxonomyDistrict>? districts,
    List<GeoState>? states,
    bool throwOnCategories = false,
    bool throwOnDistricts = false,
    bool throwOnStates = false,
  })  : _categories = categories ?? _defaultCategories,
        _districts = districts ?? _defaultDistricts,
        _states = states ?? _defaultStates,
        _throwOnCategories = throwOnCategories,
        _throwOnDistricts = throwOnDistricts,
        _throwOnStates = throwOnStates,
        super(Dio());

  final List<TaxonomyCategory> _categories;
  final List<TaxonomyDistrict> _districts;
  final List<GeoState> _states;
  final bool _throwOnCategories;
  final bool _throwOnDistricts;
  final bool _throwOnStates;

  int fetchCategoriesCalls = 0;
  int fetchDistrictsCalls = 0;
  int fetchStatesCalls = 0;

  @override
  Future<List<TaxonomyCategory>> fetchCategories() async {
    fetchCategoriesCalls++;
    if (_throwOnCategories)
      throw DioException(requestOptions: RequestOptions());
    return _categories;
  }

  @override
  Future<List<TaxonomyDistrict>> fetchDistricts({String? stateName}) async {
    fetchDistrictsCalls++;
    if (_throwOnDistricts) throw DioException(requestOptions: RequestOptions());
    if (stateName != null && stateName.isNotEmpty) {
      return _districts.where((d) => d.state == stateName).toList();
    }
    return _districts;
  }

  @override
  Future<List<GeoState>> fetchStates() async {
    fetchStatesCalls++;
    if (_throwOnStates) throw DioException(requestOptions: RequestOptions());
    return _states;
  }

  static final List<TaxonomyCategory> _defaultCategories = [
    const TaxonomyCategory(
        id: 'cat-politics', name: 'Politics', slug: 'politics'),
    const TaxonomyCategory(id: 'cat-health', name: 'Health', slug: 'health'),
    const TaxonomyCategory(id: 'cat-sports', name: 'Sports', slug: 'sports'),
  ];

  static final List<TaxonomyDistrict> _defaultDistricts = [
    const TaxonomyDistrict(
        id: 'dist-guntur', name: 'Guntur', state: 'Andhra Pradesh'),
    const TaxonomyDistrict(
        id: 'dist-vijayawada', name: 'Vijayawada', state: 'Andhra Pradesh'),
    const TaxonomyDistrict(
        id: 'dist-hyderabad', name: 'Hyderabad', state: 'Telangana'),
  ];

  static final List<GeoState> _defaultStates = [
    const GeoState(id: 'andhra-pradesh', name: 'Andhra Pradesh'),
    const GeoState(id: 'telangana', name: 'Telangana'),
  ];
}

class AlwaysOnlineNetworkInfo extends NetworkInfo {
  AlwaysOnlineNetworkInfo() : super(Connectivity());
  @override
  Future<bool> get isConnected async => true;
}

class AlwaysOfflineNetworkInfo extends NetworkInfo {
  AlwaysOfflineNetworkInfo() : super(Connectivity());
  @override
  Future<bool> get isConnected async => false;
}

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

Future<(TaxonomyNotifier, PreferencesStorage)> _buildNotifier({
  FakeTaxonomyRepository? repo,
  bool offline = false,
  bool loadOnInit = false,
  Map<String, Object> prefValues = const {},
}) async {
  SharedPreferences.setMockInitialValues(prefValues);
  final prefs = PreferencesStorage(await SharedPreferences.getInstance());
  final notifier = TaxonomyNotifier(
    repository: repo ?? FakeTaxonomyRepository(),
    prefs: prefs,
    networkInfo:
        offline ? AlwaysOfflineNetworkInfo() : AlwaysOnlineNetworkInfo(),
    loadOnInit: loadOnInit,
  );
  return (notifier, prefs);
}

// ---------------------------------------------------------------------------
// Tests
// ---------------------------------------------------------------------------

void main() {
  group('TaxonomyCategory / TaxonomyDistrict / GeoState — serialisation', () {
    test('round-trips categories through JSON', () {
      const cat = TaxonomyCategory(
          id: 'c1', name: 'Politics', slug: 'politics', sortOrder: 1);
      final json = cat.toJson();
      final restored = TaxonomyCategory.fromJson(json);
      expect(restored.id, cat.id);
      expect(restored.name, cat.name);
      expect(restored.sortOrder, cat.sortOrder);
    });

    test('round-trips district list through JSON string', () {
      final items = [
        const TaxonomyDistrict(
            id: 'd1', name: 'Guntur', state: 'Andhra Pradesh'),
        const TaxonomyDistrict(id: 'd2', name: 'Hyderabad', state: 'Telangana'),
      ];
      final jsonStr = TaxonomyDistrict.listToJsonString(items);
      final restored = TaxonomyDistrict.listFromJsonString(jsonStr);
      expect(restored.length, 2);
      expect(restored[0].id, 'd1');
      expect(restored[1].state, 'Telangana');
    });

    test('round-trips GeoState list through JSON string', () {
      final items = [
        const GeoState(id: 'andhra-pradesh', name: 'Andhra Pradesh')
      ];
      final jsonStr = GeoState.listToJsonString(items);
      final restored = GeoState.listFromJsonString(jsonStr);
      expect(restored.single.id, 'andhra-pradesh');
    });

    test('listFromJsonString returns empty list for malformed data', () {
      expect(TaxonomyCategory.listFromJsonString('null'), isEmpty);
      expect(TaxonomyCategory.listFromJsonString('{}'), isEmpty);
    });
  });

  // ---------------------------------------------------------------------------

  group('TaxonomyNotifier — loading', () {
    test('seeds from cache before API call completes', () async {
      final cachedCategories = TaxonomyCategory.listToJsonString([
        const TaxonomyCategory(
            id: 'cached-cat', name: 'Cached', slug: 'cached'),
      ]);
      final (notifier, _) = await _buildNotifier(
        prefValues: {'way2news.reporter.taxonomy.categories': cachedCategories},
        loadOnInit: false,
      );
      // Seed is applied synchronously in constructor.
      expect(notifier.state.categories.single.id, 'cached-cat');
      expect(notifier.state.isLoading, isTrue);
    });

    test('populates categories, districts, and states from API', () async {
      final (notifier, _) = await _buildNotifier(loadOnInit: false);
      await notifier.load();

      expect(notifier.state.isLoading, isFalse);
      expect(notifier.state.error, isNull);
      expect(notifier.state.categories, hasLength(3));
      expect(notifier.state.districts, hasLength(3));
      expect(notifier.state.states, hasLength(2));
    });

    test('writes fetched data to SharedPreferences cache', () async {
      final (notifier, prefs) = await _buildNotifier(loadOnInit: false);
      await notifier.load();

      expect(prefs.getCachedCategories(), isNotNull);
      expect(prefs.getCachedDistricts(), isNotNull);
      expect(prefs.getCachedStates(), isNotNull);
    });

    test('isEmpty is false once data is loaded', () async {
      final (notifier, _) = await _buildNotifier(loadOnInit: false);
      await notifier.load();
      expect(notifier.state.isEmpty, isFalse);
    });
  });

  // ---------------------------------------------------------------------------

  group('TaxonomyNotifier — API failure', () {
    test('partial failure: category error, districts still loaded', () async {
      final repo = FakeTaxonomyRepository(throwOnCategories: true);
      final (notifier, _) = await _buildNotifier(repo: repo, loadOnInit: false);
      await notifier.load();

      expect(notifier.state.isLoading, isFalse);
      expect(notifier.state.error, contains('categories'));
      expect(notifier.state.districts, hasLength(3));
    });

    test('full failure: error is set, retains cached data', () async {
      final cachedJson = TaxonomyCategory.listToJsonString([
        const TaxonomyCategory(
            id: 'cached-cat', name: 'Cached', slug: 'cached'),
      ]);
      final repo = FakeTaxonomyRepository(
        throwOnCategories: true,
        throwOnDistricts: true,
        throwOnStates: true,
      );
      final (notifier, _) = await _buildNotifier(
        repo: repo,
        loadOnInit: false,
        prefValues: {'way2news.reporter.taxonomy.categories': cachedJson},
      );
      await notifier.load();

      expect(notifier.state.error, isNotNull);
      // Retains the previously cached category
      expect(notifier.state.categories.single.id, 'cached-cat');
    });

    test('retry re-attempts the API call', () async {
      int callCount = 0;
      final repo = FakeTaxonomyRepository();
      final (notifier, _) = await _buildNotifier(repo: repo, loadOnInit: false);

      callCount = repo.fetchCategoriesCalls;
      await notifier.retry();

      expect(repo.fetchCategoriesCalls, greaterThan(callCount));
    });

    test('offline: does not attempt API, shows error when no cache', () async {
      final (notifier, _) =
          await _buildNotifier(offline: true, loadOnInit: false);
      await notifier.load();

      expect(notifier.state.isLoading, isFalse);
      expect(notifier.state.isEmpty, isTrue);
      expect(notifier.state.error, isNotNull);
    });

    test('offline: shows cached data without error when cache is present',
        () async {
      final cachedCats = TaxonomyCategory.listToJsonString([
        const TaxonomyCategory(
            id: 'cached-cat', name: 'Politics', slug: 'politics'),
      ]);
      final (notifier, _) = await _buildNotifier(
        offline: true,
        loadOnInit: false,
        prefValues: {'way2news.reporter.taxonomy.categories': cachedCats},
      );
      await notifier.load();

      expect(notifier.state.categories, hasLength(1));
      expect(notifier.state.error, isNull);
    });
  });

  // ---------------------------------------------------------------------------

  group('TaxonomyViewState — district filtering', () {
    late TaxonomyViewState taxonomyState;

    setUp(() {
      taxonomyState = const TaxonomyViewState(
        categories: [
          TaxonomyCategory(
              id: 'cat-politics', name: 'Politics', slug: 'politics'),
        ],
        districts: [
          TaxonomyDistrict(
              id: 'dist-guntur', name: 'Guntur', state: 'Andhra Pradesh'),
          TaxonomyDistrict(
              id: 'dist-vijayawada',
              name: 'Vijayawada',
              state: 'Andhra Pradesh'),
          TaxonomyDistrict(
              id: 'dist-hyderabad', name: 'Hyderabad', state: 'Telangana'),
        ],
        states: [
          GeoState(id: 'andhra-pradesh', name: 'Andhra Pradesh'),
          GeoState(id: 'telangana', name: 'Telangana'),
        ],
      );
    });

    test('districtsForState returns all when stateName is null', () {
      expect(taxonomyState.districtsForState(null), hasLength(3));
    });

    test('districtsForState returns all when stateName is empty', () {
      expect(taxonomyState.districtsForState(''), hasLength(3));
    });

    test('districtsForState filters correctly by state name', () {
      final ap = taxonomyState.districtsForState('Andhra Pradesh');
      expect(ap, hasLength(2));
      expect(ap.map((d) => d.name), containsAll(['Guntur', 'Vijayawada']));
    });

    test('isCategoryValid returns false for unknown id', () {
      expect(taxonomyState.isCategoryValid('unknown-uuid'), isFalse);
    });

    test('isCategoryValid returns true for null (unset)', () {
      expect(taxonomyState.isCategoryValid(null), isTrue);
    });

    test('isDistrictValid returns false for deleted id', () {
      expect(taxonomyState.isDistrictValid('deleted-uuid'), isFalse);
    });

    test('isDistrictValid returns true for known id', () {
      expect(taxonomyState.isDistrictValid('dist-guntur'), isTrue);
    });
  });

  // ---------------------------------------------------------------------------

  group('ReporterStory — stable ID handling', () {
    const cats = [
      TaxonomyCategory(id: 'cat-politics', name: 'Politics', slug: 'politics'),
      TaxonomyCategory(id: 'cat-health', name: 'Health', slug: 'health'),
    ];
    const dists = [
      TaxonomyDistrict(
          id: 'dist-guntur', name: 'Guntur', state: 'Andhra Pradesh'),
      TaxonomyDistrict(id: 'dist-hyd', name: 'Hyderabad', state: 'Telangana'),
    ];

    test('withResolvedNames fills display names from taxonomy', () {
      final s = ReporterStory(
        id: 'story-1',
        headline: 'Test',
        category: '',
        categoryId: 'cat-politics',
        location: '',
        locationId: 'dist-guntur',
        updatedAt: DateTime(2024),
        status: StoryStatus.draft,
        views: 0,
        engagement: 0,
        content: 'body',
      );
      final resolved = s.withResolvedNames(categories: cats, districts: dists);
      expect(resolved.category, 'Politics');
      expect(resolved.location, 'Guntur');
    });

    test('withResolvedNames sets empty string for deleted/deactivated ID', () {
      final s = ReporterStory(
        id: 'story-2',
        headline: 'Deactivated',
        category: '',
        categoryId: 'cat-deleted',
        location: '',
        locationId: 'dist-deleted',
        updatedAt: DateTime(2024),
        status: StoryStatus.draft,
        views: 0,
        engagement: 0,
        content: 'body',
      );
      final resolved = s.withResolvedNames(categories: cats, districts: dists);
      expect(resolved.category, isEmpty);
      expect(resolved.location, isEmpty);
    });

    test('withResolvedNames keeps existing display name when no ID is set', () {
      final s = ReporterStory(
        id: 'story-3',
        headline: 'Old draft',
        category: 'Sports',
        categoryId: null,
        location: 'Nallapadu',
        locationId: null,
        updatedAt: DateTime(2024),
        status: StoryStatus.draft,
        views: 0,
        engagement: 0,
        content: 'body',
      );
      final resolved = s.withResolvedNames(categories: cats, districts: dists);
      expect(resolved.category, 'Sports');
      expect(resolved.location, 'Nallapadu');
    });
  });

  // ---------------------------------------------------------------------------

  group('ReporterApiClient — submission with real IDs', () {
    test('upsertStory payload includes categoryId and regionId from story',
        () async {
      Map<String, dynamic>? capturedPayload;
      final dio = Dio();
      dio.interceptors.add(InterceptorsWrapper(
        onRequest: (options, handler) {
          capturedPayload = options.data as Map<String, dynamic>?;
          handler.resolve(Response(
            requestOptions: options,
            statusCode: 200,
            data: {
              'id': 'srv-story-1',
              'title': 'Draft title',
              'categoryId': 'cat-politics',
              'regionId': 'dist-guntur',
              'status': 'draft',
              'updatedAt': DateTime(2024).toIso8601String(),
            },
          ));
        },
      ));

      final client = ReporterApiClient(dio, authorId: 'author-1');
      final story = ReporterStory(
        id: 'story-local',
        headline: 'Draft title',
        category: 'Politics',
        categoryId: 'cat-politics',
        location: 'Guntur',
        locationId: 'dist-guntur',
        updatedAt: DateTime(2024),
        status: StoryStatus.draft,
        views: 0,
        engagement: 0,
        content: 'content body text for the story',
      );

      await client.upsertStory(story);

      expect(capturedPayload?['categoryId'], 'cat-politics');
      expect(capturedPayload?['regionId'], 'dist-guntur');
    });

    test('upsertStory omits categoryId/regionId when story has no IDs',
        () async {
      Map<String, dynamic>? capturedPayload;
      final dio = Dio();
      dio.interceptors.add(InterceptorsWrapper(
        onRequest: (options, handler) {
          capturedPayload = options.data as Map<String, dynamic>?;
          handler.resolve(Response(
            requestOptions: options,
            statusCode: 200,
            data: {
              'id': 'srv-story-2',
              'title': 'No-id draft',
              'status': 'draft',
              'updatedAt': DateTime(2024).toIso8601String(),
            },
          ));
        },
      ));

      final client = ReporterApiClient(dio, authorId: 'author-1');
      final story = ReporterStory(
        id: 'story-local',
        headline: 'No-id draft',
        category: '',
        categoryId: null,
        location: '',
        locationId: null,
        updatedAt: DateTime(2024),
        status: StoryStatus.draft,
        views: 0,
        engagement: 0,
        content: 'content body text for the story',
      );

      await client.upsertStory(story);

      // No fake UUID — field is absent entirely.
      expect(capturedPayload?.containsKey('categoryId'), isFalse);
      expect(capturedPayload?.containsKey('regionId'), isFalse);
    });

    test('_storyFromJson stores categoryId and locationId from API response',
        () async {
      final dio = Dio();
      dio.interceptors.add(InterceptorsWrapper(
        onRequest: (options, handler) {
          handler.resolve(Response(
            requestOptions: options,
            statusCode: 200,
            data: <String, dynamic>{
              'articles': [
                {
                  'id': 'srv-1',
                  'title': 'Story with IDs',
                  'categoryId': 'cat-politics',
                  'regionId': 'dist-guntur',
                  'status': 'draft',
                  'updatedAt': DateTime(2024).toIso8601String(),
                  'content': 'body',
                }
              ],
            },
          ));
        },
      ));

      final client = ReporterApiClient(dio, authorId: 'author-1');
      final stories = await client.fetchStories();

      expect(stories.single.categoryId, 'cat-politics');
      expect(stories.single.locationId, 'dist-guntur');
      // category/location are empty (resolved separately from taxonomy)
      expect(stories.single.category, isEmpty);
      expect(stories.single.location, isEmpty);
    });

    test('draft restoration: IDs survive round-trip through copyWith', () {
      final original = ReporterStory(
        id: 's1',
        headline: 'Draft',
        category: 'Politics',
        categoryId: 'cat-politics',
        location: 'Guntur',
        locationId: 'dist-guntur',
        updatedAt: DateTime(2024),
        status: StoryStatus.draft,
        views: 0,
        engagement: 0,
        content: 'body',
      );
      final s = original.copyWith(headline: 'Updated headline');
      // IDs are preserved through copyWith even when not explicitly passed.
      expect(s.categoryId, 'cat-politics');
      expect(s.locationId, 'dist-guntur');
    });
  });
}
