import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/dio_client.dart';

@immutable
class CricketTeamScore {
  const CricketTeamScore({
    required this.name,
    this.score,
    this.overs,
  });

  final String name;
  final String? score;
  final String? overs;

  factory CricketTeamScore.fromJson(Map<String, dynamic> json) =>
      CricketTeamScore(
        name: json['name']?.toString() ?? '',
        score: json['score']?.toString(),
        overs: json['overs']?.toString(),
      );
}

@immutable
class CricketMatchSummary {
  const CricketMatchSummary({
    required this.id,
    required this.status,
    required this.series,
    required this.venue,
    required this.statusText,
    required this.teamA,
    required this.teamB,
    required this.isSampleData,
  });

  final String id;
  final String status;
  final String series;
  final String venue;
  final String statusText;
  final CricketTeamScore teamA;
  final CricketTeamScore teamB;
  final bool isSampleData;

  factory CricketMatchSummary.fromJson(Map<String, dynamic> json) =>
      CricketMatchSummary(
        id: json['id']?.toString() ?? '',
        status: json['status']?.toString() ?? '',
        series: json['series']?.toString() ?? '',
        venue: json['venue']?.toString() ?? '',
        statusText: json['statusText']?.toString() ?? '',
        teamA: CricketTeamScore.fromJson(
            (json['teamA'] as Map?)?.cast<String, dynamic>() ?? const {}),
        teamB: CricketTeamScore.fromJson(
            (json['teamB'] as Map?)?.cast<String, dynamic>() ?? const {}),
        isSampleData: json['isSampleData'] == true,
      );
}

/// Matches for a given status ('live' | 'recent' | 'upcoming'), fetched from
/// the backend cricket provider abstraction. The provider currently returns
/// clearly labelled sample data; a licensed feed can be swapped in server-side
/// with no client change.
final cricketMatchesProvider =
    FutureProvider.family<List<CricketMatchSummary>, String>(
        (ref, status) async {
  final dio = ref.watch(dioProvider);
  final response = await dio.get<dynamic>(
    '/cricket/matches',
    queryParameters: {'status': status},
  );
  final data = response.data;
  final list = data is List
      ? data
      : (data is Map && data['data'] is List ? data['data'] as List : const []);
  return list
      .whereType<Map<String, dynamic>>()
      .map(CricketMatchSummary.fromJson)
      .toList();
});
