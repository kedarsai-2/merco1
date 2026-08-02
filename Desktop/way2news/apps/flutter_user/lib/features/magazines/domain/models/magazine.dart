import 'package:flutter/foundation.dart';

@immutable
class MagazineEdition {
  const MagazineEdition({
    required this.id,
    required this.magazineSlug,
    required this.title,
    this.editionDate,
    this.coverImageUrl,
    this.summary,
    required this.language,
    this.articles = const [],
  });

  final String id;
  final String magazineSlug;
  final String title;
  final DateTime? editionDate;
  final String? coverImageUrl;
  final String? summary;
  final String language;
  final List<MagazineArticle> articles;

  factory MagazineEdition.fromJson(Map<String, dynamic> json) =>
      MagazineEdition(
        id: json['id']?.toString() ?? '',
        magazineSlug: json['magazineSlug']?.toString() ?? '',
        title: json['title']?.toString() ?? '',
        editionDate: DateTime.tryParse(json['editionDate']?.toString() ?? ''),
        coverImageUrl: json['coverImageUrl']?.toString(),
        summary: json['summary']?.toString(),
        language: json['language']?.toString() ?? 'te',
        articles: (json['articles'] is List)
            ? (json['articles'] as List)
                .whereType<Map<String, dynamic>>()
                .map(MagazineArticle.fromJson)
                .toList()
            : const [],
      );
}

@immutable
class MagazineArticle {
  const MagazineArticle({
    required this.articleId,
    required this.title,
    this.excerpt,
  });

  final String articleId;
  final String title;
  final String? excerpt;

  factory MagazineArticle.fromJson(Map<String, dynamic> json) =>
      MagazineArticle(
        articleId: json['articleId']?.toString() ?? '',
        title: json['title']?.toString() ?? '',
        excerpt: json['excerpt']?.toString(),
      );
}
