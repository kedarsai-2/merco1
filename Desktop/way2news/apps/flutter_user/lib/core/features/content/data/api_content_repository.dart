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

  @override
  ResultFuture<List<CategoryItem>> getCategories() async {
    return _guard(() async {
      final response = await _dio.get<List<dynamic>>('/categories');
      return (response.data ?? [])
          .whereType<Map<String, dynamic>>()
          .map(_categoryFromJson)
          .toList();
    });
  }

  @override
  ResultFuture<List<ArticlePreview>> getFeed({
    String? categorySlug,
    int limit = 20,
    String? cursor,
  }) async {
    return _guard(() async {
      final categoryId = _categoryIdForSlug(categorySlug);
      final response = await _dio.get<dynamic>(
        '/articles',
        queryParameters: {
          'status': 'published',
          'limit': limit.toString(),
          if (cursor != null) 'cursor': cursor,
          if (categoryId != null) 'categoryId': categoryId,
        },
      );
      return _extractArticleList(response.data).map(_previewFromJson).toList();
    });
  }

  @override
  ResultFuture<ArticleDetail> getArticleById(String id) async {
    return _guard(() async {
      final response = await _dio.get<Map<String, dynamic>>('/articles/$id');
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
    // Current notification service exposes list/create only.
    return const Left(
      Failure.unknown(
        message: 'Notification read sync is not supported by the current API.',
      ),
    );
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
    );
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
        isLiked: preview.isLiked,
        aiSummary: preview.aiSummary,
      );
    }
    return preview;
  }

  ArticleDetail _detailFromJson(Map<String, dynamic> json) {
    final id = json['id']?.toString() ?? '';
    final demo = DemoArticleMetadata.forId(id);
    final category = demo != null
        ? CategoryItem(
            id: json['categoryId']?.toString() ?? '',
            name: demo.categoryName,
            slug: demo.categorySlug,
          )
        : _categoryForId(json['categoryId']?.toString());
    return ArticleDetail(
      id: id,
      title: json['title']?.toString() ?? 'Untitled story',
      slug: json['slug']?.toString() ?? '',
      excerpt: json['excerpt']?.toString(),
      content: json['content']?.toString() ?? '',
      categoryId: json['categoryId']?.toString() ?? category.id,
      categoryName: demo?.categoryName ?? category.name,
      categorySlug: demo?.categorySlug ?? category.slug,
      regionName: demo?.regionName ??
          json['regionName']?.toString() ??
          json['regionId']?.toString(),
      imageUrl: demo?.imageUrl ?? json['imageUrl']?.toString(),
      videoUrl: json['videoUrl']?.toString(),
      authorName: demo?.authorName ??
          json['authorName']?.toString() ??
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
      aiSummary: demo?.aiSummary ?? json['aiSummary']?.toString(),
      likeCount: int.tryParse(json['likeCount']?.toString() ?? '') ??
          int.tryParse(json['likesCount']?.toString() ?? '') ??
          0,
      commentCount: int.tryParse(json['commentCount']?.toString() ?? '') ??
          int.tryParse(json['commentsCount']?.toString() ?? '') ??
          0,
    );
  }

  NotificationItem _notificationFromJson(Map<String, dynamic> json) {
    return NotificationItem(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? 'Notification',
      body: json['body']?.toString() ?? json['message']?.toString() ?? '',
      createdAt: _parseDate(json['createdAt']) ?? DateTime.now(),
      articleId: json['articleId']?.toString(),
      isRead: json['isRead'] == true || json['read'] == true,
    );
  }

  CategoryItem _categoryForId(String? id) {
    return SampleContentCatalog.categories.firstWhere(
      (category) => category.id == id,
      orElse: () => const CategoryItem(id: '0', name: 'News', slug: 'news'),
    );
  }

  /// Category chip filtering is slug-based on the client. The articles list DTO
  /// only accepts UUID `categoryId`, and docker/demo category ids are numeric
  /// strings — skip the filter rather than sending an invalid UUID.
  String? _categoryIdForSlug(String? slug) {
    if (slug == null || slug == 'all') return null;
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
