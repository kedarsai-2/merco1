/// Full article entity for detail views — maps to content-service ArticleRecord.
class ArticleDetail {
  const ArticleDetail({
    required this.id,
    required this.title,
    required this.slug,
    this.excerpt,
    required this.content,
    required this.categoryId,
    required this.categoryName,
    required this.categorySlug,
    this.regionName,
    this.imageUrl,
    this.videoUrl,
    this.authorName,
    this.authorId,
    this.sourceName,
    this.sourceUrl,
    this.imageCaption,
    this.imageAltText,
    this.isBreaking = false,
    this.isFeatured = false,
    this.publishedAt,
    this.updatedAt,
    this.aiSummary,
    this.likeCount = 0,
    this.commentCount = 0,
    this.isLiked = false,
    this.audioUrl,
    this.corrections,
    this.isDeleted = false,
    this.isUnpublished = false,
    this.trustData,
    this.localImpacts,
  });

  final String id;
  final String title;
  final String slug;
  final String? excerpt;
  final String content;
  final String categoryId;
  final String categoryName;
  final String categorySlug;
  final String? regionName;
  final String? imageUrl;
  final String? videoUrl;
  final String? authorName;
  final String? authorId;
  final String? sourceName;
  final String? sourceUrl;
  final String? imageCaption;
  final String? imageAltText;
  final bool isBreaking;
  final bool isFeatured;
  final DateTime? publishedAt;
  final DateTime? updatedAt;
  final String? aiSummary;
  final int likeCount;
  final int commentCount;
  final bool isLiked;
  final String? audioUrl;
  final List<ArticleCorrection>? corrections;
  final bool isDeleted;
  final bool isUnpublished;

  /// Populated when the article was loaded with `?includeTrust=true`.
  /// Null means trust data was not fetched (e.g. offline load failed) —
  /// callers must treat null distinctly from "no corrections".
  final TrustData? trustData;

  /// Populated when the article was loaded with `?includeImpact=true`.
  /// Null means impacts were not fetched. Empty list means none exist.
  final List<LocalImpact>? localImpacts;
}

// ─── Trust Card ───────────────────────────────────────────────────────────────

/// Editorial verification state. NEVER inferred from data. Absence of a strong
/// state means "unverified" — it does not mean "untrustworthy".
enum VerificationState {
  verifiedSource,
  officialSource,
  partnerSource,
  communityReport,
  developing,
  disputed,
  unverified;

  static VerificationState fromApi(String? value) {
    switch (value) {
      case 'VERIFIED_SOURCE':
        return verifiedSource;
      case 'OFFICIAL_SOURCE':
        return officialSource;
      case 'PARTNER_SOURCE':
        return partnerSource;
      case 'COMMUNITY_REPORT':
        return communityReport;
      case 'DEVELOPING':
        return developing;
      case 'DISPUTED':
        return disputed;
      default:
        return unverified;
    }
  }

  String get apiValue {
    switch (this) {
      case VerificationState.verifiedSource:
        return 'VERIFIED_SOURCE';
      case VerificationState.officialSource:
        return 'OFFICIAL_SOURCE';
      case VerificationState.partnerSource:
        return 'PARTNER_SOURCE';
      case VerificationState.communityReport:
        return 'COMMUNITY_REPORT';
      case VerificationState.developing:
        return 'DEVELOPING';
      case VerificationState.disputed:
        return 'DISPUTED';
      case VerificationState.unverified:
        return 'UNVERIFIED';
    }
  }
}

class PublisherInfo {
  const PublisherInfo({
    required this.id,
    required this.name,
    this.logoUrl,
    required this.sourceType,
    this.websiteUrl,
  });

  final String id;
  final String name;
  final String? logoUrl;
  final String sourceType;
  final String? websiteUrl;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'logoUrl': logoUrl,
        'sourceType': sourceType,
        'websiteUrl': websiteUrl,
      };

  static PublisherInfo? fromJson(Object? value) {
    if (value is! Map) return null;
    final name = value['name']?.toString();
    if (name == null || name.isEmpty) return null;
    return PublisherInfo(
      id: value['id']?.toString() ?? '',
      name: name,
      logoUrl: value['logoUrl']?.toString(),
      sourceType: value['sourceType']?.toString() ?? 'UNVERIFIED',
      websiteUrl: value['websiteUrl']?.toString(),
    );
  }
}

class SourceLink {
  const SourceLink({
    required this.id,
    required this.url,
    this.label,
    required this.isPrimary,
  });

  final String id;
  final String url;
  final String? label;
  final bool isPrimary;

  Map<String, dynamic> toJson() => {
        'id': id,
        'url': url,
        'label': label,
        'isPrimary': isPrimary,
      };

  static SourceLink? fromJson(Object? value) {
    if (value is! Map) return null;
    final url = value['url']?.toString();
    if (url == null || url.isEmpty) return null;
    return SourceLink(
      id: value['id']?.toString() ?? '',
      url: url,
      label: value['label']?.toString(),
      isPrimary: value['isPrimary'] == true,
    );
  }
}

class TrustData {
  const TrustData({
    this.publisher,
    required this.verificationState,
    this.isDeveloping = false,
    this.isSponsored = false,
    this.sponsorDisclosure,
    this.sourceLinks = const [],
    this.correctionCount = 0,
    this.verificationChangedAt,
  });

  final PublisherInfo? publisher;
  final VerificationState verificationState;
  final bool isDeveloping;
  final bool isSponsored;
  final String? sponsorDisclosure;
  final List<SourceLink> sourceLinks;
  final int correctionCount;
  final DateTime? verificationChangedAt;

  Map<String, dynamic> toJson() => {
        'publisher': publisher?.toJson(),
        'verificationState': verificationState.apiValue,
        'isDeveloping': isDeveloping,
        'isSponsored': isSponsored,
        'sponsorDisclosure': sponsorDisclosure,
        'sourceLinks': sourceLinks.map((l) => l.toJson()).toList(),
        'correctionCount': correctionCount,
        'verificationChangedAt': verificationChangedAt?.toIso8601String(),
      };

  static TrustData? fromJson(Object? value) {
    if (value is! Map) return null;
    return TrustData(
      publisher: PublisherInfo.fromJson(value['publisher']),
      verificationState:
          VerificationState.fromApi(value['verificationState']?.toString()),
      isDeveloping: value['isDeveloping'] == true,
      isSponsored: value['isSponsored'] == true,
      sponsorDisclosure: value['sponsorDisclosure']?.toString(),
      sourceLinks: (value['sourceLinks'] as List<dynamic>? ?? const [])
          .map(SourceLink.fromJson)
          .whereType<SourceLink>()
          .toList(),
      correctionCount:
          int.tryParse(value['correctionCount']?.toString() ?? '') ?? 0,
      verificationChangedAt: _parseIso(value['verificationChangedAt']),
    );
  }
}

// ─── Local Impact ─────────────────────────────────────────────────────────────

enum ImpactType {
  serviceInterruption,
  roadClosure,
  weatherAlert,
  deadline,
  examSchedule,
  schoolUpdate,
  transportChange,
  governmentService,
  publicSafety,
  event,
  other;

  static ImpactType fromApi(String? v) {
    switch (v) {
      case 'SERVICE_INTERRUPTION':
        return serviceInterruption;
      case 'ROAD_CLOSURE':
        return roadClosure;
      case 'WEATHER_ALERT':
        return weatherAlert;
      case 'DEADLINE':
        return deadline;
      case 'EXAM_SCHEDULE':
        return examSchedule;
      case 'SCHOOL_UPDATE':
        return schoolUpdate;
      case 'TRANSPORT_CHANGE':
        return transportChange;
      case 'GOVERNMENT_SERVICE':
        return governmentService;
      case 'PUBLIC_SAFETY':
        return publicSafety;
      case 'EVENT':
        return event;
      default:
        return other;
    }
  }

  String get apiValue {
    switch (this) {
      case ImpactType.serviceInterruption:
        return 'SERVICE_INTERRUPTION';
      case ImpactType.roadClosure:
        return 'ROAD_CLOSURE';
      case ImpactType.weatherAlert:
        return 'WEATHER_ALERT';
      case ImpactType.deadline:
        return 'DEADLINE';
      case ImpactType.examSchedule:
        return 'EXAM_SCHEDULE';
      case ImpactType.schoolUpdate:
        return 'SCHOOL_UPDATE';
      case ImpactType.transportChange:
        return 'TRANSPORT_CHANGE';
      case ImpactType.governmentService:
        return 'GOVERNMENT_SERVICE';
      case ImpactType.publicSafety:
        return 'PUBLIC_SAFETY';
      case ImpactType.event:
        return 'EVENT';
      case ImpactType.other:
        return 'OTHER';
    }
  }
}

enum ImpactStatus {
  announced,
  confirmed,
  changed,
  cancelled,
  expired;

  static ImpactStatus fromApi(String? v) {
    switch (v) {
      case 'CONFIRMED':
        return confirmed;
      case 'CHANGED':
        return changed;
      case 'CANCELLED':
        return cancelled;
      case 'EXPIRED':
        return expired;
      default:
        return announced;
    }
  }

  String get apiValue {
    switch (this) {
      case ImpactStatus.announced:
        return 'ANNOUNCED';
      case ImpactStatus.confirmed:
        return 'CONFIRMED';
      case ImpactStatus.changed:
        return 'CHANGED';
      case ImpactStatus.cancelled:
        return 'CANCELLED';
      case ImpactStatus.expired:
        return 'EXPIRED';
    }
  }
}

class ImpactLocation {
  const ImpactLocation({
    required this.locationLabel,
    this.stateId,
    this.districtId,
    this.mandalId,
    this.localityId,
  });

  final String locationLabel;
  final String? stateId;
  final String? districtId;
  final String? mandalId;
  final String? localityId;

  Map<String, dynamic> toJson() => {
        'locationLabel': locationLabel,
        'stateId': stateId,
        'districtId': districtId,
        'mandalId': mandalId,
        'localityId': localityId,
      };

  static ImpactLocation? fromJson(Object? value) {
    if (value is! Map) return null;
    final label = value['locationLabel']?.toString();
    if (label == null || label.isEmpty) return null;
    return ImpactLocation(
      locationLabel: label,
      stateId: value['stateId']?.toString(),
      districtId: value['districtId']?.toString(),
      mandalId: value['mandalId']?.toString(),
      localityId: value['localityId']?.toString(),
    );
  }
}

class LocalImpact {
  const LocalImpact({
    required this.id,
    required this.impactType,
    required this.status,
    required this.title,
    this.whoIsAffected,
    this.effectiveAt,
    this.deadlineAt,
    this.expiresAt,
    this.officialUrl,
    this.officialPhone,
    this.officialContactName,
    required this.verifiedAt,
    this.locations = const [],
  });

  final String id;
  final ImpactType impactType;
  final ImpactStatus status;
  final String title;
  final String? whoIsAffected;
  final DateTime? effectiveAt;
  final DateTime? deadlineAt;
  final DateTime? expiresAt;
  final String? officialUrl;
  final String? officialPhone;
  final String? officialContactName;
  final DateTime verifiedAt;
  final List<ImpactLocation> locations;

  bool get isExpired =>
      status == ImpactStatus.expired ||
      (expiresAt != null && expiresAt!.isBefore(DateTime.now()));

  Map<String, dynamic> toJson() => {
        'id': id,
        'impactType': impactType.apiValue,
        'status': status.apiValue,
        'title': title,
        'whoIsAffected': whoIsAffected,
        'effectiveAt': effectiveAt?.toIso8601String(),
        'deadlineAt': deadlineAt?.toIso8601String(),
        'expiresAt': expiresAt?.toIso8601String(),
        'officialUrl': officialUrl,
        'officialPhone': officialPhone,
        'officialContactName': officialContactName,
        'verifiedAt': verifiedAt.toIso8601String(),
        'locations': locations.map((l) => l.toJson()).toList(),
      };

  /// Parses a single impact from JSON. Returns null only when the payload is
  /// not a map; malformed individual fields degrade to safe defaults so a
  /// partially-corrupt offline cache still renders what it can.
  static LocalImpact? fromJson(Object? value) {
    if (value is! Map) return null;
    return LocalImpact(
      id: value['id']?.toString() ?? '',
      impactType: ImpactType.fromApi(value['impactType']?.toString()),
      status: ImpactStatus.fromApi(value['status']?.toString()),
      title: value['title']?.toString() ?? '',
      whoIsAffected: value['whoIsAffected']?.toString(),
      effectiveAt: _parseIso(value['effectiveAt']),
      deadlineAt: _parseIso(value['deadlineAt']),
      expiresAt: _parseIso(value['expiresAt']),
      officialUrl: value['officialUrl']?.toString(),
      officialPhone: value['officialPhone']?.toString(),
      officialContactName: value['officialContactName']?.toString(),
      verifiedAt: _parseIso(value['verifiedAt']) ?? DateTime.now(),
      locations: (value['locations'] as List<dynamic>? ?? const [])
          .map(ImpactLocation.fromJson)
          .whereType<ImpactLocation>()
          .toList(),
    );
  }

  /// Decodes a JSON array of impacts (already `jsonDecode`d). Returns null for
  /// non-list input so callers can distinguish "no cache" from "empty list".
  static List<LocalImpact>? listFromJson(Object? value) {
    if (value is! List) return null;
    return value.map(LocalImpact.fromJson).whereType<LocalImpact>().toList();
  }
}

/// Shared, defensive ISO-8601 parser for the trust/impact entities. Accepts a
/// `DateTime`, an ISO string, or epoch millis; returns null on anything else.
DateTime? _parseIso(Object? value) {
  if (value == null) return null;
  if (value is DateTime) return value;
  if (value is int) return DateTime.fromMillisecondsSinceEpoch(value);
  final parsed = DateTime.tryParse(value.toString());
  return parsed;
}

/// A published correction/retraction appended to an article after release.
class ArticleCorrection {
  const ArticleCorrection({
    required this.correctionText,
    required this.correctedAt,
  });

  final String correctionText;
  final DateTime correctedAt;
}

class CategoryItem {
  const CategoryItem({
    required this.id,
    required this.name,
    required this.slug,
  });

  final String id;
  final String name;
  final String slug;
}

class NotificationItem {
  const NotificationItem({
    required this.id,
    required this.title,
    required this.body,
    required this.createdAt,
    this.articleId,
    this.pollId,
    this.categoryId,
    this.isRead = false,
    this.type = NotificationType.general,
  });

  final String id;
  final String title;
  final String body;
  final DateTime createdAt;
  final String? articleId;
  final String? pollId;
  final String? categoryId;
  final bool isRead;
  final NotificationType type;

  NotificationItem copyWith({bool? isRead}) {
    return NotificationItem(
      id: id,
      title: title,
      body: body,
      createdAt: createdAt,
      articleId: articleId,
      pollId: pollId,
      categoryId: categoryId,
      isRead: isRead ?? this.isRead,
      type: type,
    );
  }
}

enum NotificationType { breaking, article, general }
