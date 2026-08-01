import '../domain/entities/content_entities.dart';
import '../../../../shared/models/article_preview.dart';
import '../../../../shared/models/comment_preview.dart';

/// Curated sample content aligned with content-service shapes.
/// Replaced by API-backed repository in Phase 8.
abstract final class SampleContentCatalog {
  SampleContentCatalog._();

  static const categories = <CategoryItem>[
    CategoryItem(id: '1', name: 'Politics', slug: 'politics'),
    CategoryItem(id: '2', name: 'Sports', slug: 'sports'),
    CategoryItem(id: '3', name: 'Business', slug: 'business'),
    CategoryItem(id: '4', name: 'Technology', slug: 'technology'),
    CategoryItem(id: '5', name: 'Entertainment', slug: 'entertainment'),
    CategoryItem(id: '6', name: 'Health', slug: 'health'),
  ];

  static final _articles = <ArticleDetail>[
    ArticleDetail(
      id: 'art-001',
      title:
          'State cabinet approves ₹2,400 crore irrigation package for drought-hit districts',
      slug: 'irrigation-package-drought-districts',
      excerpt:
          'The package targets 14 districts with delayed monsoon, focusing on canal restoration and micro-irrigation subsidies.',
      content:
          'The state cabinet on Tuesday cleared a ₹2,400 crore special irrigation package aimed at 14 districts that received deficient rainfall this season.\n\nOfficials said the first phase will restore 320 km of canal networks and provide drip-irrigation subsidies to small farmers. Water resources minister said tenders would be floated within 30 days.\n\nFarmers\' associations welcomed the move but demanded faster disbursement at the village level.',
      categoryId: '1',
      categoryName: 'Politics',
      categorySlug: 'politics',
      regionName: 'Amaravati',
      imageUrl: 'https://picsum.photos/seed/irrigation/800/450',
      authorName: 'R. Venkatesh',
      isBreaking: true,
      isFeatured: true,
      publishedAt: DateTime.now().subtract(const Duration(hours: 2)),
      aiSummary:
          'Cabinet approved ₹2,400 crore irrigation plan for 14 drought-hit districts, covering canal repairs and micro-irrigation support.',
      likeCount: 128,
      commentCount: 34,
    ),
    ArticleDetail(
      id: 'art-002',
      title:
          'Domestic cricketer hits unbeaten 186 as Ranji quarter-final goes to final day',
      slug: 'ranji-quarterfinal-century',
      excerpt:
          'A marathon innings kept the hosts alive after early collapses on a turning track.',
      content:
          'An unbeaten 186 from the home side\'s number five reshaped the Ranji Trophy quarter-final on day four, as the visitors faced a daunting fourth-innings chase.\n\nBowling coach credited improved footwork against spin, while the opposing captain called the pitch "challenging but fair."',
      categoryId: '2',
      categoryName: 'Sports',
      categorySlug: 'sports',
      regionName: 'Hyderabad',
      imageUrl: 'https://picsum.photos/seed/cricket/800/450',
      authorName: 'K. Suresh',
      publishedAt: DateTime.now().subtract(const Duration(hours: 5)),
      likeCount: 89,
      commentCount: 12,
    ),
    ArticleDetail(
      id: 'art-003',
      title:
          'Regional startups raise record seed funding as AI tools reach vernacular users',
      slug: 'regional-startups-ai-vernacular',
      excerpt:
          'Investors cite growing adoption of voice-first interfaces in tier-2 cities.',
      content:
          'Seed funding for regional-language technology startups hit a quarterly record, driven by products that summarize news and assist small retailers in local languages.\n\nAnalysts said unit economics improved as cloud inference costs fell and smartphone penetration deepened beyond metros.',
      categoryId: '4',
      categoryName: 'Technology',
      categorySlug: 'technology',
      regionName: 'Bengaluru',
      imageUrl: 'https://picsum.photos/seed/startup/800/450',
      authorName: 'A. Priya',
      publishedAt: DateTime.now().subtract(const Duration(hours: 8)),
      aiSummary:
          'Regional AI startups saw record seed funding as vernacular voice tools gained traction in tier-2 cities.',
      likeCount: 56,
      commentCount: 8,
    ),
    ArticleDetail(
      id: 'art-004',
      title:
          'Wholesale prices ease for third week as vegetable arrivals pick up',
      slug: 'wholesale-prices-vegetables-ease',
      excerpt:
          'Tomato and onion arrivals improved supply at major mandis, traders report.',
      content:
          'Wholesale vegetable prices softened for a third consecutive week as arrivals improved across major agricultural markets.\n\nTraders attributed the correction to better transport links and moderate demand ahead of upcoming festivals.',
      categoryId: '3',
      categoryName: 'Business',
      categorySlug: 'business',
      regionName: 'Nashik',
      imageUrl: 'https://picsum.photos/seed/market/800/450',
      authorName: 'M. Iqbal',
      publishedAt: DateTime.now().subtract(const Duration(hours: 11)),
      likeCount: 41,
      commentCount: 5,
    ),
    ArticleDetail(
      id: 'art-005',
      title:
          'Film festival opens with tribute to folk musicians from coastal districts',
      slug: 'film-festival-folk-tribute',
      excerpt:
          'Opening night featured restored recordings and a live ensemble performance.',
      content:
          'The regional film festival opened with a tribute concert honoring folk musicians from coastal districts, featuring restored archival recordings and a live ensemble.\n\nOrganizers announced grants for documentary projects on disappearing oral traditions.',
      categoryId: '5',
      categoryName: 'Entertainment',
      categorySlug: 'entertainment',
      regionName: 'Kochi',
      imageUrl: 'https://picsum.photos/seed/festival/800/450',
      authorName: 'L. Meera',
      publishedAt: DateTime.now().subtract(const Duration(hours: 14)),
      likeCount: 72,
      commentCount: 19,
    ),
    ArticleDetail(
      id: 'art-006',
      title:
          'Health department launches heatwave advisory for vulnerable populations',
      slug: 'heatwave-advisory-launch',
      excerpt:
          'Cooling centers and mobile hydration units will operate in high-risk wards.',
      content:
          'The health department issued a heatwave advisory activating cooling centers and mobile hydration units in high-risk urban wards.\n\nOfficials urged schools and outdoor employers to adjust schedules during peak afternoon hours.',
      categoryId: '6',
      categoryName: 'Health',
      categorySlug: 'health',
      regionName: 'Chennai',
      imageUrl: 'https://picsum.photos/seed/health/800/450',
      authorName: 'Dr. N. Reddy',
      publishedAt: DateTime.now().subtract(const Duration(hours: 18)),
      likeCount: 33,
      commentCount: 6,
    ),
    ArticleDetail(
      id: 'art-007',
      title: 'Opposition walks out over rural employment audit delays',
      slug: 'opposition-walkout-employment-audit',
      excerpt:
          'Legislators demanded a time-bound report on pending wage disbursements.',
      content:
          'Opposition members staged a walkout after the government declined to set a fixed deadline for completing audits of rural employment scheme wage disbursements.\n\nThe rural development minister said verification was ongoing and accused the opposition of politicizing administrative delays.',
      categoryId: '1',
      categoryName: 'Politics',
      categorySlug: 'politics',
      regionName: 'Patna',
      publishedAt: DateTime.now().subtract(const Duration(hours: 22)),
      likeCount: 64,
      commentCount: 27,
    ),
    ArticleDetail(
      id: 'art-008',
      title:
          'Women\'s league franchise signs local pace bowler after trial camp',
      slug: 'womens-league-local-signing',
      excerpt:
          'The 22-year-old took 11 wickets in the statewide selection tournament.',
      content:
          'A women\'s league franchise signed a local pace bowler following a statewide trial camp where she led the wicket charts.\n\nCoaches highlighted her ability to swing the ball early and maintain accuracy at the death.',
      categoryId: '2',
      categoryName: 'Sports',
      categorySlug: 'sports',
      regionName: 'Lucknow',
      imageUrl: 'https://picsum.photos/seed/bowler/800/450',
      authorName: 'S. Anita',
      publishedAt: DateTime.now().subtract(const Duration(days: 1)),
      likeCount: 95,
      commentCount: 14,
    ),
  ];

  static final _comments = <String, List<CommentPreview>>{
    'art-001': [
      CommentPreview(
        id: 'c1',
        authorName: 'Ravi K.',
        body: 'Hope the canal work starts before the next dry spell.',
        createdAt: DateTime.now().subtract(const Duration(hours: 1)),
        likeCount: 12,
      ),
      CommentPreview(
        id: 'c2',
        authorName: 'Sunitha M.',
        body: 'Subsidy process should be simple for small farmers.',
        createdAt: DateTime.now().subtract(const Duration(hours: 2)),
        likeCount: 8,
      ),
    ],
    'art-002': [
      CommentPreview(
        id: 'c3',
        authorName: 'Arjun P.',
        body: 'What an innings! Final day will be tense.',
        createdAt: DateTime.now().subtract(const Duration(hours: 3)),
        likeCount: 5,
      ),
    ],
  };

  static final notifications = <NotificationItem>[
    NotificationItem(
      id: 'n1',
      title: 'Breaking: Irrigation package approved',
      body: 'Cabinet clears ₹2,400 crore plan for drought-hit districts.',
      createdAt: DateTime.now().subtract(const Duration(minutes: 30)),
      articleId: 'art-001',
      type: NotificationType.breaking,
    ),
    NotificationItem(
      id: 'n2',
      title: 'Your saved story was updated',
      body: 'Ranji quarter-final report has new photos.',
      createdAt: DateTime.now().subtract(const Duration(hours: 4)),
      articleId: 'art-002',
      isRead: true,
      type: NotificationType.article,
    ),
    NotificationItem(
      id: 'n3',
      title: 'Weekly digest ready',
      body: 'Top stories from politics, sports, and technology.',
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
      type: NotificationType.general,
      isRead: true,
    ),
  ];

  static List<ArticleDetail> get allArticles => List.unmodifiable(_articles);

  static ArticleDetail? findById(String id) {
    try {
      return _articles.firstWhere((a) => a.id == id);
    } catch (_) {
      return null;
    }
  }

  static ArticlePreview toPreview(ArticleDetail article,
      {bool isBookmarked = false}) {
    return ArticlePreview(
      id: article.id,
      title: article.title,
      excerpt: article.excerpt,
      content: article.content,
      imageUrl: article.imageUrl,
      categoryName: article.categoryName,
      categorySlug: article.categorySlug,
      locationName: article.regionName,
      publishedAt: article.publishedAt,
      authorName: article.authorName,
      isBreaking: article.isBreaking,
      isFeatured: article.isFeatured,
      isBookmarked: isBookmarked,
      likeCount: article.likeCount,
      commentCount: article.commentCount,
      isLiked: article.isLiked,
      aiSummary: article.aiSummary,
    );
  }

  static List<CommentPreview> commentsFor(String articleId) =>
      List.unmodifiable(_comments[articleId] ?? []);
}
