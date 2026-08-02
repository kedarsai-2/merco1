import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/dio_client.dart';
import '../../domain/models/job.dart';

@immutable
class JobsFilter {
  const JobsFilter({this.category, this.stateId});

  final String? category;
  final String? stateId;

  @override
  bool operator ==(Object other) =>
      other is JobsFilter &&
      other.category == category &&
      other.stateId == stateId;

  @override
  int get hashCode => Object.hash(category, stateId);
}

final jobsFilterProvider =
    StateProvider<JobsFilter>((ref) => const JobsFilter());

final jobsProvider = FutureProvider<List<Job>>((ref) async {
  final dio = ref.watch(dioProvider);
  final filter = ref.watch(jobsFilterProvider);

  final response = await dio.get<dynamic>(
    '/jobs',
    queryParameters: {
      if (filter.category != null) 'category': filter.category,
      if (filter.stateId != null) 'stateId': filter.stateId,
    },
  );
  return _parseJobs(response.data);
});

List<Job> _parseJobs(dynamic data) {
  final list = data is List
      ? data
      : (data is Map && data['data'] is List ? data['data'] as List : const []);
  return list.whereType<Map<String, dynamic>>().map(Job.fromJson).toList();
}

/// Job categories offered as filter chips. Slugs match the backend
/// jobs.category values.
const jobCategories = <(String slug, String label)>[
  ('government_job', 'Government'),
  ('bank_job', 'Bank'),
  ('railway', 'Railway'),
  ('defence', 'Defence'),
  ('psc', 'PSC'),
];
