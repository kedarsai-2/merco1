import 'package:dio/dio.dart';
import '../../../constants/api_constants.dart';
import '../domain/models.dart';

class ReporterApiClient {
  ReporterApiClient(this._dio, {required this.authorId});
  final Dio _dio;
  final String authorId;

  Future<ReporterProfile> fetchProfile() async {
    final response = await _dio.get<Map<String, dynamic>>(ApiConstants.me);
    final data = response.data ?? {};
    return ReporterProfile(
      id: data['id']?.toString() ?? authorId,
      name: data['name']?.toString() ?? 'Reporter',
      district: data['district']?.toString() ?? '—',
      language: data['language']?.toString() ?? 'English',
      storiesPublished: (data['storiesPublished'] as num?)?.toInt() ?? 0,
      monthlyViews: (data['monthlyViews'] as num?)?.toInt() ?? 0,
      rating: (data['rating'] as num?)?.toDouble() ?? 0,
    );
  }

  Future<List<ReporterStory>> fetchStories() async {
    final response = await _dio.get<dynamic>(
      ApiConstants.articles,
      queryParameters: {
        'authorId': authorId,
        'limit': '50',
      },
    );
    final articles = _extractArticles(response.data);
    return articles.map(_storyFromJson).toList();
  }

  /// Saves or updates a story on the server.
  ///
  /// [story.categoryId] and [story.locationId] must be stable backend UUIDs.
  /// If either is null the field is omitted from the payload, which the
  /// backend treats as a validation error — no fake UUID is ever sent.
  Future<ReporterStory> upsertStory(ReporterStory story) async {
    final payload = <String, dynamic>{
      'title': story.headline,
      'excerpt': story.content.length > 160
          ? story.content.substring(0, 160)
          : story.content,
      'content': story.content.padRight(100, '.'),
      if (story.categoryId != null) 'categoryId': story.categoryId,
      if (story.locationId != null) 'regionId': story.locationId,
      'authorId': authorId,
      'publisherId': ApiConstants.defaultPublisherId,
    };

    final isLocalDraft = story.id.startsWith('story-');
    final Response<Map<String, dynamic>> response;
    if (isLocalDraft) {
      response = await _dio.post<Map<String, dynamic>>(
        ApiConstants.articles,
        data: payload,
      );
    } else {
      response = await _dio.patch<Map<String, dynamic>>(
        ApiConstants.articleById(story.id),
        data: payload,
      );
    }

    return _storyFromJson(response.data ?? {});
  }

  Future<ReporterStory> publishStory(String id) async {
    final response = await _dio.post<Map<String, dynamic>>(
      ApiConstants.publishArticle(id),
    );
    return _storyFromJson(response.data ?? {});
  }

  /// Creates article first if it is a local draft, then submits for review.
  Future<ReporterStory> submitForReview(ReporterStory story) async {
    final saved = await upsertStory(story);
    await _dio.post<void>('/articles/${saved.id}/submitForReview');
    return saved.copyWith(status: StoryStatus.pendingReview);
  }

  List<Map<String, dynamic>> _extractArticles(dynamic data) {
    if (data is List) {
      return data.whereType<Map<String, dynamic>>().toList();
    }
    if (data is Map && data['articles'] is List) {
      return (data['articles'] as List)
          .whereType<Map<String, dynamic>>()
          .toList();
    }
    return [];
  }

  /// Parses a story from the backend ArticleRecord JSON.
  ///
  /// [categoryId] and [locationId] store the stable backend UUIDs so that
  /// display names can be resolved from the taxonomy cache even after restart.
  /// The [category] and [location] fields are left empty here; callers that
  /// hold a loaded taxonomy should call [ReporterStory.withResolvedNames].
  ReporterStory _storyFromJson(Map<String, dynamic> json) {
    final status = json['status']?.toString() ?? 'draft';
    return ReporterStory(
      id: json['id']?.toString() ??
          'story-${DateTime.now().millisecondsSinceEpoch}',
      headline: json['title']?.toString() ?? 'Untitled',
      categoryId: json['categoryId']?.toString(),
      category: json['categoryName']?.toString() ?? '',
      locationId: json['regionId']?.toString(),
      location: json['regionName']?.toString() ?? '',
      updatedAt: DateTime.tryParse(json['updatedAt']?.toString() ?? '') ??
          DateTime.now(),
      status: _mapStoryStatus(status),
      views: (json['views'] as num?)?.toInt() ?? 0,
      engagement: (json['engagement'] as num?)?.toDouble() ?? 0,
      content: json['content']?.toString() ?? '',
    );
  }

  StoryStatus _mapStoryStatus(String status) => switch (status) {
        'published' => StoryStatus.approved,
        'pending_review' || 'pendingReview' => StoryStatus.pendingReview,
        'changes_requested' ||
        'changesRequested' =>
          StoryStatus.changesRequested,
        _ => StoryStatus.draft,
      };

  Future<List<Assignment>> fetchAssignments() async {
    final response = await _dio.get<dynamic>(ApiConstants.assignments);
    final items = _extractList(response.data);
    return items.map(_assignmentFromJson).toList();
  }

  Future<Assignment> acceptAssignment(String id) async {
    final response = await _dio.patch<Map<String, dynamic>>(
      ApiConstants.assignmentAccept(id),
    );
    return _assignmentFromJson(response.data ?? {});
  }

  Future<Assignment> declineAssignment(String id) async {
    final response = await _dio.patch<Map<String, dynamic>>(
      ApiConstants.assignmentDecline(id),
    );
    return _assignmentFromJson(response.data ?? {});
  }

  Future<ReporterMedia> uploadMedia({
    required String fileName,
    required String mimeType,
    required List<int> bytes,
    required MediaType type,
  }) async {
    final presign = await _dio.post<Map<String, dynamic>>(
      ApiConstants.mediaPresign,
      data: {
        'fileName': fileName,
        'mimeType': mimeType,
        'contentLength': bytes.length,
        'type': type == MediaType.image ? 'image' : 'video',
      },
    );
    final data = presign.data ?? {};
    final assetId = data['assetId']?.toString() ?? '';
    final uploadUrl = data['uploadUrl']?.toString() ?? '';
    final headers = (data['headers'] as Map?)?.map(
          (k, v) => MapEntry(k.toString(), v.toString()),
        ) ??
        <String, String>{'Content-Type': mimeType};

    final uploadPath = uploadUrl.contains('/v1/')
        ? uploadUrl.substring(uploadUrl.indexOf('/v1/'))
        : uploadUrl;

    if (uploadPath.startsWith('/v1/')) {
      await _dio.put<void>(
        uploadPath,
        data: bytes,
        options: Options(headers: headers, contentType: mimeType),
      );
    } else {
      await Dio().put<void>(
        uploadUrl,
        data: bytes,
        options: Options(headers: headers, contentType: mimeType),
      );
    }

    await _dio.post<void>(
      ApiConstants.mediaConfirm,
      data: {'assetId': assetId},
    );

    return ReporterMedia(
      id: assetId,
      name: fileName,
      type: type,
      uploadedAt: DateTime.now(),
      progress: 1,
    );
  }

  List<Map<String, dynamic>> _extractList(dynamic data) {
    if (data is List) {
      return data.whereType<Map<String, dynamic>>().toList();
    }
    return [];
  }

  Assignment _assignmentFromJson(Map<String, dynamic> json) {
    final status = json['status']?.toString() ?? 'new';
    return Assignment(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? 'Assignment',
      location: json['location']?.toString() ?? '—',
      dueAt: DateTime.tryParse(json['dueAt']?.toString() ?? '') ??
          DateTime.now().add(const Duration(days: 1)),
      priority: json['priority']?.toString() ?? 'normal',
      status: _mapAssignmentStatus(status),
      brief: json['brief']?.toString() ?? '',
    );
  }

  AssignmentStatus _mapAssignmentStatus(String status) => switch (status) {
        'accepted' => AssignmentStatus.accepted,
        'declined' => AssignmentStatus.declined,
        'submitted' => AssignmentStatus.submitted,
        _ => AssignmentStatus.newTask,
      };
}
