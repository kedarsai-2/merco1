import 'package:dio/dio.dart';
import '../../../constants/api_constants.dart';
import '../domain/models.dart';

/// Fetches live taxonomy reference data from the content-service.
/// All three endpoints are @Public() — no auth token required, though the
/// authenticated Dio client is fine to use since it merely adds headers.
class TaxonomyRepository {
  const TaxonomyRepository(this._dio);
  final Dio _dio;

  Future<List<TaxonomyCategory>> fetchCategories() async {
    final res = await _dio.get<dynamic>(ApiConstants.categories);
    return _parseList(res.data, TaxonomyCategory.fromJson);
  }

  /// Pass [stateName] (e.g. "Andhra Pradesh") to receive only districts in
  /// that state. The backend filters by the display-name string, not a UUID.
  Future<List<TaxonomyDistrict>> fetchDistricts({String? stateName}) async {
    final res = await _dio.get<dynamic>(
      ApiConstants.districts,
      queryParameters: (stateName != null && stateName.isNotEmpty)
          ? {'state': stateName}
          : null,
    );
    return _parseList(res.data, TaxonomyDistrict.fromJson);
  }

  Future<List<GeoState>> fetchStates() async {
    final res = await _dio.get<dynamic>(ApiConstants.states);
    return _parseList(res.data, GeoState.fromJson);
  }

  List<T> _parseList<T>(
    dynamic data,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    if (data is List) {
      return data.whereType<Map<String, dynamic>>().map(fromJson).toList();
    }
    return const [];
  }
}
