import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/dio_client.dart';
import '../../domain/models/magazine.dart';

final magazineShelfProvider =
    FutureProvider<List<MagazineEdition>>((ref) async {
  final dio = ref.watch(dioProvider);
  final response = await dio.get<dynamic>('/magazines');
  return _parseList(response.data);
});

final magazineEditionProvider =
    FutureProvider.family<MagazineEdition, ({String slug, String editionId})>(
        (ref, args) async {
  final dio = ref.watch(dioProvider);
  final response =
      await dio.get<dynamic>('/magazines/${args.slug}/${args.editionId}');
  final data = response.data;
  final map = data is Map<String, dynamic>
      ? data
      : (data is Map && data['data'] is Map<String, dynamic>
          ? data['data'] as Map<String, dynamic>
          : <String, dynamic>{});
  return MagazineEdition.fromJson(map);
});

List<MagazineEdition> _parseList(dynamic data) {
  final list = data is List
      ? data
      : (data is Map && data['data'] is List ? data['data'] as List : const []);
  return list
      .whereType<Map<String, dynamic>>()
      .map(MagazineEdition.fromJson)
      .toList();
}
