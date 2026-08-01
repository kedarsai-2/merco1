// Domain models for the reporter desk.

import 'dart:convert';

// ---------------------------------------------------------------------------
// Taxonomy models — loaded from backend; serialised for SharedPreferences cache
// ---------------------------------------------------------------------------

class TaxonomyCategory {
  const TaxonomyCategory({
    required this.id,
    required this.name,
    required this.slug,
    this.parentId,
    this.sortOrder = 0,
  });

  final String id;
  final String name;
  final String slug;
  final String? parentId;
  final int sortOrder;

  factory TaxonomyCategory.fromJson(Map<String, dynamic> json) =>
      TaxonomyCategory(
        id: json['id'].toString(),
        name: json['name'].toString(),
        slug: json['slug']?.toString() ?? '',
        parentId: json['parentId']?.toString(),
        sortOrder: (json['sortOrder'] as num?)?.toInt() ?? 0,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'slug': slug,
        if (parentId != null) 'parentId': parentId,
        'sortOrder': sortOrder,
      };

  static List<TaxonomyCategory> listFromJsonString(String raw) {
    final decoded = jsonDecode(raw);
    if (decoded is! List) return const [];
    return decoded
        .whereType<Map<String, dynamic>>()
        .map(TaxonomyCategory.fromJson)
        .toList();
  }

  static String listToJsonString(List<TaxonomyCategory> items) =>
      jsonEncode(items.map((c) => c.toJson()).toList());
}

class TaxonomyDistrict {
  const TaxonomyDistrict({
    required this.id,
    required this.name,
    this.city,
    this.state,
    this.languageCode = 'te',
  });

  final String id;
  final String name;
  final String? city;

  /// State display name (e.g. "Andhra Pradesh") used for server-side filtering
  /// via GET /districts?state=<name>.
  final String? state;
  final String languageCode;

  factory TaxonomyDistrict.fromJson(Map<String, dynamic> json) =>
      TaxonomyDistrict(
        id: json['id'].toString(),
        name: json['name'].toString(),
        city: json['city']?.toString(),
        state: json['state']?.toString(),
        languageCode: json['languageCode']?.toString() ?? 'te',
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        if (city != null) 'city': city,
        if (state != null) 'state': state,
        'languageCode': languageCode,
      };

  static List<TaxonomyDistrict> listFromJsonString(String raw) {
    final decoded = jsonDecode(raw);
    if (decoded is! List) return const [];
    return decoded
        .whereType<Map<String, dynamic>>()
        .map(TaxonomyDistrict.fromJson)
        .toList();
  }

  static String listToJsonString(List<TaxonomyDistrict> items) =>
      jsonEncode(items.map((d) => d.toJson()).toList());
}

/// A geographic state/province returned by GET /states.
/// [id] is a URL-safe slug (e.g. "andhra-pradesh"), not a UUID.
/// [name] is the display name used as the filter value in GET /districts?state=<name>.
class GeoState {
  const GeoState({required this.id, required this.name});

  final String id;
  final String name;

  factory GeoState.fromJson(Map<String, dynamic> json) =>
      GeoState(id: json['id'].toString(), name: json['name'].toString());

  Map<String, dynamic> toJson() => {'id': id, 'name': name};

  static List<GeoState> listFromJsonString(String raw) {
    final decoded = jsonDecode(raw);
    if (decoded is! List) return const [];
    return decoded
        .whereType<Map<String, dynamic>>()
        .map(GeoState.fromJson)
        .toList();
  }

  static String listToJsonString(List<GeoState> items) =>
      jsonEncode(items.map((s) => s.toJson()).toList());
}

// ---------------------------------------------------------------------------

enum AssignmentStatus { newTask, accepted, declined, submitted }

enum StoryStatus { draft, pendingReview, approved, changesRequested }

enum MediaType { image, video }

class ReporterProfile {
  const ReporterProfile({
    required this.id,
    required this.name,
    required this.district,
    required this.language,
    required this.storiesPublished,
    required this.monthlyViews,
    required this.rating,
  });

  final String id;
  final String name;
  final String district;
  final String language;
  final int storiesPublished;
  final int monthlyViews;
  final double rating;
}

class Assignment {
  const Assignment({
    required this.id,
    required this.title,
    required this.location,
    required this.dueAt,
    required this.priority,
    required this.status,
    required this.brief,
  });

  final String id;
  final String title;
  final String location;
  final DateTime dueAt;
  final String priority;
  final AssignmentStatus status;
  final String brief;

  Assignment copyWith({AssignmentStatus? status}) => Assignment(
        id: id,
        title: title,
        location: location,
        dueAt: dueAt,
        priority: priority,
        status: status ?? this.status,
        brief: brief,
      );
}

class ReporterStory {
  const ReporterStory({
    required this.id,
    required this.headline,
    required this.category,
    required this.location,
    required this.updatedAt,
    required this.status,
    required this.views,
    required this.engagement,
    required this.content,
    this.summary = '',
    this.tags = const [],
    this.categoryId,
    this.locationId,
  });

  final String id;
  final String headline;

  /// Display name resolved from taxonomy; may be empty before taxonomy loads.
  final String category;

  /// Stable backend UUID for the category. Persisted in drafts and sent on
  /// submission. Never falls back to a fake UUID — null means unset.
  final String? categoryId;

  /// Display name resolved from taxonomy; may be empty before taxonomy loads.
  final String location;

  /// Stable backend UUID for the district/region (= regionId on the server).
  /// Never falls back to a fake UUID — null means unset.
  final String? locationId;

  final DateTime updatedAt;
  final StoryStatus status;
  final int views;
  final double engagement;
  final String content;
  final String summary;
  final List<String> tags;

  /// Returns a copy with display names resolved from the taxonomy lists.
  /// If categoryId or locationId is no longer active in the taxonomy lists, the
  /// display name is set to an empty string so the UI can surface a warning.
  ReporterStory withResolvedNames({
    required List<TaxonomyCategory> categories,
    required List<TaxonomyDistrict> districts,
  }) {
    final String resolvedCategory;
    if (categoryId == null) {
      resolvedCategory = category;
    } else {
      resolvedCategory = categories
              .where((c) => c.id == categoryId)
              .map((c) => c.name)
              .firstOrNull ??
          '';
    }
    final String resolvedLocation;
    if (locationId == null) {
      resolvedLocation = location;
    } else {
      resolvedLocation = districts
              .where((d) => d.id == locationId)
              .map((d) => d.name)
              .firstOrNull ??
          '';
    }
    return copyWith(category: resolvedCategory, location: resolvedLocation);
  }

  ReporterStory copyWith({
    String? headline,
    String? category,
    String? categoryId,
    String? location,
    String? locationId,
    DateTime? updatedAt,
    StoryStatus? status,
    int? views,
    double? engagement,
    String? content,
    String? summary,
    List<String>? tags,
  }) {
    return ReporterStory(
      id: id,
      headline: headline ?? this.headline,
      category: category ?? this.category,
      categoryId: categoryId ?? this.categoryId,
      location: location ?? this.location,
      locationId: locationId ?? this.locationId,
      updatedAt: updatedAt ?? this.updatedAt,
      status: status ?? this.status,
      views: views ?? this.views,
      engagement: engagement ?? this.engagement,
      content: content ?? this.content,
      summary: summary ?? this.summary,
      tags: tags ?? this.tags,
    );
  }
}

class ReporterMedia {
  const ReporterMedia({
    required this.id,
    required this.name,
    required this.type,
    required this.uploadedAt,
    required this.progress,
  });

  final String id;
  final String name;
  final MediaType type;
  final DateTime uploadedAt;
  final double progress;
}

class ReporterNotification {
  const ReporterNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.createdAt,
    required this.unread,
  });

  final String id;
  final String title;
  final String body;
  final DateTime createdAt;
  final bool unread;
}

class ReporterState {
  const ReporterState({
    required this.profile,
    required this.assignments,
    required this.stories,
    required this.media,
    required this.notifications,
  });

  final ReporterProfile profile;
  final List<Assignment> assignments;
  final List<ReporterStory> stories;
  final List<ReporterMedia> media;
  final List<ReporterNotification> notifications;

  ReporterState copyWith({
    ReporterProfile? profile,
    List<Assignment>? assignments,
    List<ReporterStory>? stories,
    List<ReporterMedia>? media,
    List<ReporterNotification>? notifications,
  }) {
    return ReporterState(
      profile: profile ?? this.profile,
      assignments: assignments ?? this.assignments,
      stories: stories ?? this.stories,
      media: media ?? this.media,
      notifications: notifications ?? this.notifications,
    );
  }
}

class ReporterViewState {
  const ReporterViewState({
    this.isLoading = false,
    this.error,
    required this.data,
    this.isOffline = false,
  });

  final bool isLoading;
  final String? error;
  final ReporterState data;
  final bool isOffline;

  ReporterViewState copyWith({
    bool? isLoading,
    String? error,
    ReporterState? data,
    bool? isOffline,
    bool clearError = false,
  }) {
    return ReporterViewState(
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
      data: data ?? this.data,
      isOffline: isOffline ?? this.isOffline,
    );
  }
}
