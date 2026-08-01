/// Display metadata for Docker-seeded demo articles (`scripts/seed-flutter-user-e2e.sh`).
abstract final class DemoArticleMetadata {
  DemoArticleMetadata._();

  static const Map<String, DemoArticleMeta> byId = {
    'aaaaaaaa-1111-4111-8111-111111111111': DemoArticleMeta(
      categoryName: 'Politics',
      categorySlug: 'politics',
      regionName: 'Amaravati',
      authorName: 'R. Venkatesh',
      imageUrl: 'https://picsum.photos/seed/irrigation/800/450',
      aiSummary:
          'Cabinet approved a special irrigation package for drought-hit districts, covering canal repairs and micro-irrigation support.',
    ),
    'aaaaaaaa-2222-4222-8222-222222222222': DemoArticleMeta(
      categoryName: 'Business',
      categorySlug: 'business',
      regionName: 'Hyderabad',
      authorName: 'K. Suresh',
      imageUrl: 'https://picsum.photos/seed/metro/800/450',
    ),
    'aaaaaaaa-3333-4333-8333-333333333333': DemoArticleMeta(
      categoryName: 'Technology',
      categorySlug: 'technology',
      regionName: 'Bengaluru',
      authorName: 'A. Priya',
      imageUrl: 'https://picsum.photos/seed/startup/800/450',
      aiSummary:
          'Health-tech accelerator opens applications for founders building tools for rural primary care.',
    ),
    'aaaaaaaa-4444-4444-8444-444444444444': DemoArticleMeta(
      categoryName: 'Sports',
      categorySlug: 'sports',
      regionName: 'Hyderabad',
      authorName: 'K. Suresh',
      imageUrl: 'https://picsum.photos/seed/cricket/800/450',
    ),
    'aaaaaaaa-5555-4555-8555-555555555555': DemoArticleMeta(
      categoryName: 'Business',
      categorySlug: 'business',
      regionName: 'Nashik',
      authorName: 'M. Iqbal',
      imageUrl: 'https://picsum.photos/seed/market/800/450',
    ),
    'aaaaaaaa-6666-4666-8666-666666666666': DemoArticleMeta(
      categoryName: 'Entertainment',
      categorySlug: 'entertainment',
      regionName: 'Kochi',
      authorName: 'L. Meera',
      imageUrl: 'https://picsum.photos/seed/festival/800/450',
    ),
    'aaaaaaaa-7777-4777-8777-777777777777': DemoArticleMeta(
      categoryName: 'Health',
      categorySlug: 'health',
      regionName: 'Chennai',
      authorName: 'Dr. N. Reddy',
      imageUrl: 'https://picsum.photos/seed/health/800/450',
    ),
    'aaaaaaaa-8888-4888-8888-888888888888': DemoArticleMeta(
      categoryName: 'Politics',
      categorySlug: 'politics',
      regionName: 'Patna',
      authorName: 'S. Das',
      imageUrl: 'https://picsum.photos/seed/assembly/800/450',
    ),
  };

  static DemoArticleMeta? forId(String? id) => id == null ? null : byId[id];
}

final class DemoArticleMeta {
  const DemoArticleMeta({
    required this.categoryName,
    required this.categorySlug,
    required this.regionName,
    required this.authorName,
    required this.imageUrl,
    this.aiSummary,
  });

  final String categoryName;
  final String categorySlug;
  final String regionName;
  final String authorName;
  final String imageUrl;
  final String? aiSummary;
}
