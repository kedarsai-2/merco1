import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/dio_client.dart';
import '../../../../core/storage/storage_providers.dart';
import '../../domain/models/hyperlocal_models.dart';

const _mandalCachePrefix = 'cache_mandals_';
const _localityCachePrefix = 'cache_localities_';
const _districtsCacheKey = 'cache_districts';

/// Resolves a district display name to its backing `regions.id`, which the
/// mandals endpoint needs. Returns null when the district isn't found (e.g. no
/// regions seeded yet) so the caller can present a graceful skip state.
final districtIdForNameProvider =
    FutureProvider.family<String?, String>((ref, districtName) async {
  final dio = ref.watch(dioProvider);
  final prefs = ref.watch(sharedPreferencesProvider);

  List<dynamic> districts;
  try {
    final response = await dio.get<dynamic>('/districts');
    districts = _asList(response.data);
    await prefs.setString(_districtsCacheKey, jsonEncode(districts));
  } on DioException {
    final cached = prefs.getString(_districtsCacheKey);
    if (cached == null) return null;
    districts = _asList(jsonDecode(cached));
  }

  final target = districtName.trim().toLowerCase();
  for (final entry in districts.whereType<Map<String, dynamic>>()) {
    final name = (entry['name'] ?? entry['city'] ?? '').toString();
    if (name.trim().toLowerCase() == target) {
      return entry['id']?.toString();
    }
  }
  return null;
});

/// Mandals for a district. Network-first, then a SharedPreferences cache so the
/// list still renders offline and on slow networks. Returns an empty list
/// (never throws) when nothing is available — the UI shows a skip/empty state.
final mandalsProvider =
    FutureProvider.family<List<Mandal>, String>((ref, districtId) async {
  final dio = ref.watch(dioProvider);
  final prefs = ref.watch(sharedPreferencesProvider);
  final cacheKey = '$_mandalCachePrefix$districtId';

  try {
    final response = await dio.get<dynamic>(
      '/mandals',
      queryParameters: {'districtId': districtId},
    );
    final list = _parseMandals(response.data);
    await prefs.setString(
      cacheKey,
      jsonEncode(list.map((m) => m.toJson()).toList()),
    );
    return list;
  } on DioException {
    final cached = prefs.getString(cacheKey);
    if (cached != null) {
      final decoded = jsonDecode(cached);
      return _parseMandals(decoded);
    }
    return const [];
  }
});

/// Localities for a mandal, with the same cache-on-failure behaviour.
final localitiesProvider =
    FutureProvider.family<List<Locality>, String>((ref, mandalId) async {
  final dio = ref.watch(dioProvider);
  final prefs = ref.watch(sharedPreferencesProvider);
  final cacheKey = '$_localityCachePrefix$mandalId';

  try {
    final response = await dio.get<dynamic>(
      '/localities',
      queryParameters: {'mandalId': mandalId},
    );
    final list = _parseLocalities(response.data);
    await prefs.setString(
      cacheKey,
      jsonEncode(list.map((l) => l.toJson()).toList()),
    );
    return list;
  } on DioException {
    final cached = prefs.getString(cacheKey);
    if (cached != null) {
      final decoded = jsonDecode(cached);
      return _parseLocalities(decoded);
    }
    return const [];
  }
});

List<Mandal> _parseMandals(dynamic data) {
  final list = _asList(data);
  return list
      .whereType<Map<String, dynamic>>()
      .map(Mandal.fromJson)
      .toList(growable: false);
}

List<Locality> _parseLocalities(dynamic data) {
  final list = _asList(data);
  return list
      .whereType<Map<String, dynamic>>()
      .map(Locality.fromJson)
      .toList(growable: false);
}

List<dynamic> _asList(dynamic data) {
  if (data is List) return data;
  if (data is Map && data['data'] is List) return data['data'] as List;
  return const [];
}
