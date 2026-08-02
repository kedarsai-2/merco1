import 'package:flutter/foundation.dart';

@immutable
class Job {
  const Job({
    required this.id,
    required this.title,
    required this.organization,
    this.description,
    this.category,
    this.qualification,
    this.totalPosts,
    this.applyEndDate,
    required this.officialUrl,
    this.sourceName,
  });

  final String id;
  final String title;
  final String organization;
  final String? description;
  final String? category;
  final String? qualification;
  final int? totalPosts;
  final DateTime? applyEndDate;
  final String officialUrl;
  final String? sourceName;

  /// Days until the application deadline; null when no deadline is known.
  int? get daysUntilDeadline {
    final end = applyEndDate;
    if (end == null) return null;
    final today = DateTime.now();
    final endDay = DateTime(end.year, end.month, end.day);
    final todayDay = DateTime(today.year, today.month, today.day);
    return endDay.difference(todayDay).inDays;
  }

  factory Job.fromJson(Map<String, dynamic> json) => Job(
        id: json['id']?.toString() ?? '',
        title: json['title']?.toString() ?? '',
        organization: json['organization']?.toString() ?? '',
        description: json['description']?.toString(),
        category: json['category']?.toString(),
        qualification: json['qualification']?.toString(),
        totalPosts: json['totalPosts'] is int
            ? json['totalPosts'] as int
            : int.tryParse(json['totalPosts']?.toString() ?? ''),
        applyEndDate: DateTime.tryParse(json['applyEndDate']?.toString() ?? ''),
        officialUrl: json['officialUrl']?.toString() ?? '',
        sourceName: json['sourceName']?.toString(),
      );
}
