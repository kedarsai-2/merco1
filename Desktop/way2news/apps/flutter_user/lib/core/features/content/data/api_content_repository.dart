import 'package:dio/dio.dart';
import '../../../constants/api_constants.dart';
import '../../../error/failures.dart';
import '../../../error/typedefs.dart';
import '../../../network/api_exception_mapper.dart';
import '../../../../shared/models/article_preview.dart';
import '../../../../shared/models/comment_preview.dart';
import '../domain/entities/content_entities.dart';
import '../domain/repositories/content_repository.dart';
import 'demo_article_metadata.dart';
import 'sample_content_catalog.dart';

class ApiContentRepository implements ContentRepository {
  ApiContentRepository(this._dio);
  final Dio _dio;

  /// Categories as the *backend* defines them, remembered from the last
  /// successful [getCategories]. Article payloads reference categories by
  /// id, and the ids a real deployment issues (UUIDs) have nothing to do
  /// with the numeric ids in [SampleContentCatalog] — so without this the
  /// sample catalog is the only lookup table available and every live
  /// article resolves to the "News" default.
  final Map<String, CategoryItem> _apiCategoriesById = {};
  final Map<String, CategoryItem> _apiCategoriesBySlug = {};

  @override
  ResultFuture<List<CategoryItem>> getCategories() async {
    return _guard(() async {
      final response = await _dio.get<List<dynamic>>('/categories');
      final categories = (response.data ?? [])
          .whereType<Map<String, dynamic>>()
          .map(_categoryFromJson)
          .toList();
      _rememberCategories(categories);
      return categories;
    });
  }

  void _rememberCategories(List<CategoryItem> categories) {
    if (categories.isEmpty) return;
    _apiCategoriesById.clear();
    _apiCategoriesBySlug.clear();
    for (final category in categories) {
      if (category.id.isNotEmpty) _apiCategoriesById[category.id] = category;
      if (category.slug.isNotEmpty) {
        _apiCategoriesBySlug[category.slug] = category;
      }
    }
  }

  @override
  ResultFuture<List<ArticlePreview>> getFeed({
    String? categorySlug,
    int limit = 20,
    String? cursor,
    List<String>? languages,
    List<String>? interests,
    String? district,
    String? mandalId,
    String? localityId,
    String? mandalName,
    String? localityName,
    List<String>? suppressedInterests,
  }) async {
    return _guard(() async {
      // Personalized ranking + feedReason live on feed-service (`GET /feed`),
      // not content-service's article list. Category chips map to feedType=
      // category when a resolvable categoryId is available.
      final categoryId = _categoryIdForSlug(categorySlug);
      final isCategoryFeed = categoryId != null;
      final response = await _dio.get<dynamic>(
        ApiConstants.feed,
        queryParameters: {
          'limit': limit.toString(),
          if (isCategoryFeed) 'feedType': 'category',
          if (cursor != null) 'cursor': cursor,
          if (categoryId != null) 'categoryId': categoryId,
          if (languages != null && languages.isNotEmpty)
            'languages': languages.join(','),
          if (interests != null && interests.isNotEmpty)
            'interests': interests.map((i) => i.toLowerCase()).join(','),
          if (suppressedInterests != null && suppressedInterests.isNotEmpty)
            'suppressedInterests':
                suppressedInterests.map((i) => i.toLowerCase()).join(','),
          if (district != null && district.isNotEmpty) 'district': district,
          if (mandalId != null && mandalId.isNotEmpty) 'mandalId': mandalId,
          if (localityId != null && localityId.isNotEmpty)
            'localityId': localityId,
          if (mandalName != null && mandalName.isNotEmpty)
            'mandalName': mandalName,
          if (localityName != null && localityName.isNotEmpty)
            'localityName': localityName,
        },
      );
      return _extractArticleList(response.data).map(_previewFromJson).toList();
    });
  }

  @override
  ResultFuture<ArticleDetail> getArticleById(String id) async {
    return _guard(() async {
      // Fetch article + trust + local impact in a single round trip.
      final response = await _dio.get<Map<String, dynamic>>(
        '/articles/$id',
        queryParameters: const {
          'includeTrust': 'true',
          'includeImpact': 'true',
        },
      );
      return _detailFromJson(response.data ?? <String, dynamic>{});
    });
  }

  @override
  ResultFuture<List<ArticlePreview>> searchArticles(String query) async {
    return _guard(() async {
      final response = await _dio.get<dynamic>(
        '/search',
        queryParameters: {'q': query, 'limit': '20'},
      );
      return _extractSearchResults(response.data)
          .map(_previewFromJson)
          .toList();
    });
  }

  @override
  ResultFuture<List<String>> getSearchSuggestions(String query) async {
    return _guard(() async {
      final response = await _dio.get<dynamic>(
        '/search/suggestions',
        queryParameters: {'q': query, 'limit': '5'},
      );
      final data = response.data;
      if (data is List) return data.map((e) => e.toString()).toList();
      if (data is Map && data['suggestions'] is List) {
        return (data['suggestions'] as List).map((e) => e.toString()).toList();
      }
      return <String>[];
    });
  }

  @override
  ResultFuture<List<CommentPreview>> getComments(String articleId) async {
    return _guard(() async {
      final response = await _dio.get<dynamic>(
        '/articles/$articleId/comments',
        queryParameters: {'limit': '50'},
      );
      return _extractComments(response.data).map(_commentFromJson).toList();
    });
  }

  @override
  ResultFuture<CommentPreview> postComment(
      String articleId, String body) async {
    return _guard(() async {
      final response = await _dio.post<Map<String, dynamic>>(
        '/articles/$articleId/comments',
        data: {'articleId': articleId, 'body': body},
      );
      return _commentFromJson(response.data ?? <String, dynamic>{});
    });
  }

  @override
  ResultFuture<List<CommentPreview>> getReplies(
      String articleId, String commentId) async {
    return _guard(() async {
      final response = await _dio.get<dynamic>(
        ApiConstants.commentReplies(articleId, commentId),
        queryParameters: {'limit': '50'},
      );
      return _extractComments(response.data).map(_commentFromJson).toList();
    });
  }

  @override
  ResultFuture<CommentPreview> postReply(
      String articleId, String parentCommentId, String body) async {
    return _guard(() async {
      final response = await _dio.post<Map<String, dynamic>>(
        ApiConstants.commentReplies(articleId, parentCommentId),
        data: {'body': body},
      );
      return _commentFromJson(response.data ?? <String, dynamic>{});
    });
  }

  @override
  ResultFuture<CommentPreview> editComment(
      String articleId, String commentId, String newBody) async {
    return _guard(() async {
      final response = await _dio.patch<Map<String, dynamic>>(
        ApiConstants.commentById(articleId, commentId),
        data: {'body': newBody},
      );
      return _commentFromJson(response.data ?? <String, dynamic>{});
    });
  }

  @override
  ResultFuture<void> deleteComment(String articleId, String commentId) async {
    return _guard(() async {
      await _dio.delete<void>(ApiConstants.commentById(articleId, commentId));
    });
  }

  @override
  ResultFuture<CommentPreview> toggleCommentReaction(
      String articleId, String commentId) async {
    return _guard(() async {
      final response = await _dio.post<Map<String, dynamic>>(
        ApiConstants.commentReactions(articleId, commentId),
      );
      return _commentFromJson(response.data ?? <String, dynamic>{});
    });
  }

  @override
  ResultFuture<void> likeArticle(String articleId) async {
    return _guard(() async {
      await _dio.post<void>(ApiConstants.articleReactions(articleId));
    });
  }

  @override
  ResultFuture<void> unlikeArticle(String articleId) async {
    return _guard(() async {
      await _dio.delete<void>(ApiConstants.articleReactions(articleId));
    });
  }

  @override
  ResultFuture<void> hideArticle(String articleId) async {
    return _guard(() async {
      await _dio.post<void>(ApiConstants.hiddenArticle(articleId));
    });
  }

  @override
  ResultFuture<void> unhideArticle(String articleId) async {
    return _guard(() async {
      await _dio.delete<void>(ApiConstants.hiddenArticle(articleId));
    });
  }

  @override
  ResultFuture<void> reportComment(
      String articleId, String commentId, String reason) async {
    return _guard(() async {
      await _dio.post<void>(
        ApiConstants.commentReport(articleId, commentId),
        data: {'reason': reason},
      );
    });
  }

  @override
  ResultFuture<void> reportArticle(String articleId, String reason) async {
    return _guard(() async {
      await _dio.post<void>(
        ApiConstants.articleReport(articleId),
        data: {'reason': reason},
      );
    });
  }

  @override
  ResultFuture<List<ArticlePreview>> getRelatedArticles(
      String articleId) async {
    return _guard(() async {
      final response = await _dio.get<dynamic>(
        ApiConstants.articleRelated(articleId),
      );
      return _extractArticleList(response.data).map(_previewFromJson).toList();
    });
  }

  @override
  ResultFuture<List<String>> getMutedSources() async {
    return _guard(() async {
      final response = await _dio.get<dynamic>(ApiConstants.mutedSources);
      final data = response.data;
      final list = data is List
          ? data
          : (data is Map && data['sources'] is List)
              ? data['sources'] as List
              : (data is Map && data['mutedSources'] is List)
                  ? data['mutedSources'] as List
                  : <dynamic>[];
      return list
          .map((e) => e is Map
              ? (e['sourceId']?.toString() ?? e['id']?.toString() ?? '')
              : e.toString())
          .where((s) => s.isNotEmpty)
          .toList();
    });
  }

  @override
  ResultFuture<void> muteSource(String sourceId) async {
    return _guard(() async {
      await _dio.post<void>(
        ApiConstants.mutedSources,
        data: {'sourceId': sourceId},
      );
    });
  }

  @override
  ResultFuture<void> unmuteSource(String sourceId) async {
    return _guard(() async {
      await _dio.delete<void>(ApiConstants.mutedSource(sourceId));
    });
  }

  @override
  ResultFuture<List<NotificationItem>> getNotifications() async {
    return _guard(() async {
      final response = await _dio.get<dynamic>('/notifications');
      final list = response.data is List
          ? response.data as List
          : (response.data is Map && response.data['notifications'] is List)
              ? response.data['notifications'] as List
              : <dynamic>[];
      return list
          .whereType<Map<String, dynamic>>()
          .map(_notificationFromJson)
          .toList();
    });
  }

  @override
  ResultFuture<void> markNotificationRead(String id) async {
    return _guard(() async {
      await _dio.post<void>(ApiConstants.notificationMarkRead(id));
    });
  }

  @override
  ResultFuture<int> markAllNotificationsRead() async {
    return _guard(() async {
      final response = await _dio.post<Map<String, dynamic>>(
        ApiConstants.notificationsMarkAllRead,
      );
      final updated = response.data?['updated'];
      return updated is int ? updated : int.tryParse('$updated') ?? 0;
    });
  }

  @override
  ResultFuture<int> getUnreadNotificationsCount() async {
    return _guard(() async {
      final response = await _dio.get<Map<String, dynamic>>(
        ApiConstants.notificationsUnreadCount,
      );
      final count = response.data?['count'];
      return count is int ? count : int.tryParse('$count') ?? 0;
    });
  }

  @override
  Future<void> recordArticleRead(String articleId,
      {int readDurationSeconds = 0}) async {
    try {
      await _dio.post<void>(
        ApiConstants.meHistoryRecord,
        data: {
          'articleId': articleId,
          'readDurationSeconds': readDurationSeconds,
        },
      );
    } catch (_) {
      // Best-effort — never block the reader UI.
    }
  }

  @override
  Future<void> recordArticleShare(String articleId) async {
    try {
      await _dio.post<void>(ApiConstants.articleShare(articleId));
    } catch (_) {
      // Best-effort — never block the share sheet.
    }
  }

  @override
  String? getBreakingHeadline() => null;

  Future<Either<Failure, T>> _guard<T>(Future<T> Function() action) async {
    try {
      return Right(await action());
    } on DioException catch (e) {
      return Left(mapDioExceptionToFailure(e));
    } catch (e) {
      return Left(Failure.unknown(message: e.toString()));
    }
  }

  List<Map<String, dynamic>> _extractArticleList(dynamic data) {
    if (data is List) return data.whereType<Map<String, dynamic>>().toList();
    if (data is Map && data['articles'] is List) {
      return (data['articles'] as List)
          .whereType<Map<String, dynamic>>()
          .toList();
    }
    if (data is Map &&
        data['data'] is Map &&
        data['data']['articles'] is List) {
      return (data['data']['articles'] as List)
          .whereType<Map<String, dynamic>>()
          .toList();
    }
    return const [];
  }

  List<Map<String, dynamic>> _extractSearchResults(dynamic data) {
    if (data is Map && data['results'] is List) {
      return (data['results'] as List)
          .whereType<Map<String, dynamic>>()
          .toList();
    }
    if (data is Map && data['articles'] is List) {
      return (data['articles'] as List)
          .whereType<Map<String, dynamic>>()
          .toList();
    }
    if (data is Map && data['data'] is Map && data['data']['results'] is List) {
      return (data['data']['results'] as List)
          .whereType<Map<String, dynamic>>()
          .toList();
    }
    return _extractArticleList(data);
  }

  List<Map<String, dynamic>> _extractComments(dynamic data) {
    if (data is Map && data['comments'] is List) {
      return (data['comments'] as List)
          .whereType<Map<String, dynamic>>()
          .toList();
    }
    if (data is Map &&
        data['data'] is Map &&
        data['data']['comments'] is List) {
      return (data['data']['comments'] as List)
          .whereType<Map<String, dynamic>>()
          .toList();
    }
    return const [];
  }

  CommentPreview _commentFromJson(Map<String, dynamic> json) {
    return CommentPreview(
      id: json['id']?.toString() ?? '',
      authorName: json['authorName']?.toString() ?? 'Anonymous',
      body: json['body']?.toString() ?? '',
      createdAt: _parseDate(json['createdAt']) ?? DateTime.now(),
      authorAvatarUrl: json['authorAvatarUrl']?.toString(),
      likeCount: int.tryParse(json['likeCount']?.toString() ?? '') ??
          int.tryParse(json['likesCount']?.toString() ?? '') ??
          0,
      isLiked: json['isLiked'] == true || json['liked'] == true,
      replyCount: int.tryParse(json['replyCount']?.toString() ?? '') ??
          int.tryParse(json['repliesCount']?.toString() ?? '') ??
          0,
      parentId:
          json['parentId']?.toString() ?? json['parentCommentId']?.toString(),
      authorId: json['authorId']?.toString(),
      isOwn: json['isOwn'] == true || json['own'] == true,
      isEdited: json['isEdited'] == true || json['edited'] == true,
      isDeleted: json['isDeleted'] == true || json['deleted'] == true,
      moderationStatus: _moderationStatusFrom(json['moderationStatus']),
    );
  }

  CommentModerationStatus? _moderationStatusFrom(dynamic value) {
    final raw = value?.toString().toLowerCase().trim();
    return switch (raw) {
      'approved' => CommentModerationStatus.approved,
      'pending' => CommentModerationStatus.pending,
      'flagged' => CommentModerationStatus.flagged,
      'hidden' => CommentModerationStatus.hidden,
      _ => null,
    };
  }

  CategoryItem _categoryFromJson(Map<String, dynamic> json) {
    return CategoryItem(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? 'Category',
      slug: json['slug']?.toString() ??
          json['name']?.toString().toLowerCase() ??
          'category',
    );
  }

  ArticlePreview _previewFromJson(Map<String, dynamic> json) {
    final detail = _detailFromJson(json);
    final preview = SampleContentCatalog.toPreview(detail);
    // Card-level differentiation signals — null-safe with calm defaults.
    final verificationState =
        VerificationState.fromApi(json['verificationState']?.toString());
    final feedReason =
        FeedReason.fromJson(json['feedReason'] as Map<String, dynamic>?);
    if (detail.content.isNotEmpty) {
      return ArticlePreview(
        id: preview.id,
        title: preview.title,
        excerpt: preview.excerpt,
        content: detail.content,
        imageUrl: preview.imageUrl,
        categoryName: preview.categoryName,
        categorySlug: preview.categorySlug,
        locationName: preview.locationName,
        publishedAt: preview.publishedAt,
        authorName: preview.authorName,
        authorAvatarUrl: preview.authorAvatarUrl,
        isBreaking: preview.isBreaking,
        isFeatured: preview.isFeatured,
        isBookmarked: preview.isBookmarked,
        likeCount: preview.likeCount,
        commentCount: preview.commentCount,
        isLiked: detail.isLiked,
        aiSummary: preview.aiSummary,
        verificationState: verificationState,
        feedReason: feedReason,
      );
    }
    return preview.copyWith(
      isLiked: detail.isLiked,
      verificationState: verificationState,
      feedReason: feedReason,
    );
  }

  ArticleDetail _detailFromJson(Map<String, dynamic> json) {
    final id = json['id']?.toString() ?? '';
    // Demo metadata only *fills gaps* in a payload — it must never override a
    // value the backend actually sent, or a live article whose id collided
    // with a seeded one would render someone else's image and byline.
    final demo = DemoArticleMetadata.forId(id);
    final category = _resolveCategory(json, demo);
    return ArticleDetail(
      id: id,
      title: json['title']?.toString() ?? 'Untitled story',
      slug: json['slug']?.toString() ?? '',
      excerpt: json['excerpt']?.toString(),
      content: json['content']?.toString() ?? '',
      categoryId: json['categoryId']?.toString() ?? category.id,
      categoryName: category.name,
      categorySlug: category.slug,
      regionName: json['regionName']?.toString() ??
          demo?.regionName ??
          json['regionId']?.toString(),
      imageUrl: json['imageUrl']?.toString() ?? demo?.imageUrl,
      videoUrl: json['videoUrl']?.toString(),
      authorName: json['authorName']?.toString() ??
          demo?.authorName ??
          json['authorId']?.toString(),
      authorId: json['authorId']?.toString(),
      sourceName: json['sourceName']?.toString() ??
          json['source']?.toString() ??
          json['publisherName']?.toString(),
      sourceUrl: json['sourceUrl']?.toString() ??
          json['sourceLink']?.toString() ??
          json['canonicalUrl']?.toString(),
      imageCaption:
          json['imageCaption']?.toString() ?? json['caption']?.toString(),
      imageAltText:
          json['imageAltText']?.toString() ?? json['imageAlt']?.toString(),
      isBreaking: json['breaking'] == true,
      isFeatured: json['featured'] == true,
      publishedAt:
          _parseDate(json['publishedAt']) ?? _parseDate(json['createdAt']),
      updatedAt: _parseDate(json['updatedAt']),
      aiSummary: json['aiSummary']?.toString() ?? demo?.aiSummary,
      likeCount: int.tryParse(json['likeCount']?.toString() ?? '') ??
          int.tryParse(json['likesCount']?.toString() ?? '') ??
          0,
      commentCount: int.tryParse(json['commentCount']?.toString() ?? '') ??
          int.tryParse(json['commentsCount']?.toString() ?? '') ??
          0,
      isLiked: json['isLiked'] == true || json['liked'] == true,
      audioUrl:
          json['audioUrl']?.toString() ?? json['audioSummaryUrl']?.toString(),
      corrections: _correctionsFrom(json['corrections']),
      isDeleted: json['isDeleted'] == true || json['deleted'] == true,
      isUnpublished: json['isUnpublished'] == true ||
          json['unpublished'] == true ||
          (json['status'] != null &&
              json['status'].toString().toLowerCase() == 'unpublished'),
      trustData: _trustDataFrom(json['trustData']),
      localImpacts: _localImpactsFrom(json['localImpacts']),
    );
  }

  /// Null-safe: returns null when the payload has no `trustData` key (e.g. an
  /// old server or an offline load). A null result must be treated distinctly
  /// from "trust data loaded but empty".
  TrustData? _trustDataFrom(dynamic value) {
    if (value is! Map<String, dynamic>) return null;
    final publisherJson = value['publisher'];
    PublisherInfo? publisher;
    if (publisherJson is Map<String, dynamic>) {
      publisher = PublisherInfo(
        id: publisherJson['id']?.toString() ?? '',
        name: publisherJson['name']?.toString() ?? '',
        logoUrl: publisherJson['logoUrl']?.toString(),
        sourceType: publisherJson['sourceType']?.toString() ?? 'UNVERIFIED',
        websiteUrl: publisherJson['websiteUrl']?.toString(),
      );
    }

    final links = (value['sourceLinks'] as List<dynamic>? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map((l) {
          final url = l['url']?.toString();
          if (url == null || url.isEmpty) return null;
          return SourceLink(
            id: l['id']?.toString() ?? '',
            url: url,
            label: l['label']?.toString(),
            isPrimary: l['isPrimary'] == true,
          );
        })
        .whereType<SourceLink>()
        .toList();

    return TrustData(
      publisher: publisher,
      verificationState:
          VerificationState.fromApi(value['verificationState']?.toString()),
      isDeveloping: value['isDeveloping'] == true,
      isSponsored: value['isSponsored'] == true,
      sponsorDisclosure: value['sponsorDisclosure']?.toString(),
      sourceLinks: links,
      correctionCount:
          int.tryParse(value['correctionCount']?.toString() ?? '') ?? 0,
      verificationChangedAt: _parseDate(value['verificationChangedAt']),
    );
  }

  List<LocalImpact>? _localImpactsFrom(dynamic value) {
    if (value is! List) return null;
    return value
        .whereType<Map<String, dynamic>>()
        .map(_localImpactFromJson)
        .toList();
  }

  LocalImpact _localImpactFromJson(Map<String, dynamic> json) {
    final locations = (json['locations'] as List<dynamic>? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map((l) => ImpactLocation(
              locationLabel: l['locationLabel']?.toString() ?? '',
              stateId: l['stateId']?.toString(),
              districtId: l['districtId']?.toString(),
              mandalId: l['mandalId']?.toString(),
              localityId: l['localityId']?.toString(),
            ))
        .where((l) => l.locationLabel.isNotEmpty)
        .toList();

    return LocalImpact(
      id: json['id']?.toString() ?? '',
      impactType: ImpactType.fromApi(json['impactType']?.toString()),
      status: ImpactStatus.fromApi(json['status']?.toString()),
      title: json['title']?.toString() ?? '',
      whoIsAffected: json['whoIsAffected']?.toString(),
      effectiveAt: _parseDate(json['effectiveAt']),
      deadlineAt: _parseDate(json['deadlineAt']),
      expiresAt: _parseDate(json['expiresAt']),
      officialUrl: json['officialUrl']?.toString(),
      officialPhone: json['officialPhone']?.toString(),
      officialContactName: json['officialContactName']?.toString(),
      verifiedAt: _parseDate(json['verifiedAt']) ?? DateTime.now(),
      locations: locations,
    );
  }

  List<ArticleCorrection>? _correctionsFrom(dynamic value) {
    if (value is! List) return null;
    final corrections = value
        .whereType<Map<String, dynamic>>()
        .map((c) {
          final text = c['correctionText']?.toString() ??
              c['text']?.toString() ??
              c['note']?.toString();
          if (text == null || text.trim().isEmpty) return null;
          return ArticleCorrection(
            correctionText: text.trim(),
            correctedAt: _parseDate(c['correctedAt']) ??
                _parseDate(c['createdAt']) ??
                DateTime.now(),
          );
        })
        .whereType<ArticleCorrection>()
        .toList();
    return corrections.isEmpty ? null : corrections;
  }

  NotificationItem _notificationFromJson(Map<String, dynamic> json) {
    return NotificationItem(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? 'Notification',
      body: json['body']?.toString() ?? json['message']?.toString() ?? '',
      createdAt: _parseDate(json['createdAt']) ?? DateTime.now(),
      articleId: json['articleId']?.toString(),
      pollId: json['pollId']?.toString(),
      categoryId: json['categoryId']?.toString(),
      isRead: json['isRead'] == true || json['read'] == true,
    );
  }

  /// Resolves the category to display, most trustworthy source first:
  /// the article payload itself, then the categories the backend published
  /// via `/categories`, then demo seed metadata, then the sample catalog.
  /// The generic "News" item is a last resort, not the common case.
  CategoryItem _resolveCategory(
    Map<String, dynamic> json,
    DemoArticleMeta? demo,
  ) {
    final nested = json['category'];
    final nestedMap = nested is Map<String, dynamic> ? nested : null;
    final id = json['categoryId']?.toString() ?? nestedMap?['id']?.toString();
    final name =
        json['categoryName']?.toString() ?? nestedMap?['name']?.toString();
    final slug =
        json['categorySlug']?.toString() ?? nestedMap?['slug']?.toString();
    if (name != null && name.isNotEmpty) {
      return CategoryItem(
        id: id ?? '',
        name: name,
        slug: (slug != null && slug.isNotEmpty) ? slug : _slugify(name),
      );
    }
    final fromApi = id == null ? null : _apiCategoriesById[id];
    if (fromApi != null) return fromApi;
    if (slug != null && slug.isNotEmpty) {
      final bySlug = _apiCategoriesBySlug[slug];
      if (bySlug != null) return bySlug;
    }
    if (demo != null) {
      return CategoryItem(
        id: id ?? '',
        name: demo.categoryName,
        slug: demo.categorySlug,
      );
    }
    return _categoryForId(id);
  }

  static String _slugify(String value) =>
      value.trim().toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '-');

  CategoryItem _categoryForId(String? id) {
    return SampleContentCatalog.categories.firstWhere(
      (category) => category.id == id,
      orElse: () => const CategoryItem(id: '0', name: 'News', slug: 'news'),
    );
  }

  /// Category chip filtering is slug-based on the client, but the articles
  /// list DTO takes a `categoryId`. Prefer the ids the backend itself
  /// published via `/categories`; the sample catalog is only a dev/demo
  /// stand-in and its numeric ids must never be sent to a real API, so those
  /// stay behind a UUID check.
  String? _categoryIdForSlug(String? slug) {
    if (slug == null || slug == 'all') return null;
    final fromApi = _apiCategoriesBySlug[slug];
    if (fromApi != null && fromApi.id.isNotEmpty) return fromApi.id;
    for (final category in SampleContentCatalog.categories) {
      if (category.slug == slug) {
        final id = category.id;
        final uuid = RegExp(
          r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
        );
        return uuid.hasMatch(id) ? id : null;
      }
    }
    return null;
  }

  DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    return DateTime.tryParse(value.toString());
  }
}
