/// Advertisement model for the ad system
class Advertisement {
  const Advertisement({
    required this.id,
    required this.title,
    required this.description,
    required this.imageUrl,
    required this.targetUrl,
    required this.adType,
    required this.placement,
    required this.category,
    required this.targetAudience,
    required this.budget,
    required this.impressions,
    required this.clicks,
    required this.isActive,
    required this.startDate,
    required this.endDate,
    required this.priority,
  });

  final String id;
  final String title;
  final String description;
  final String imageUrl;
  final String targetUrl;
  final AdType adType;
  final AdPlacement placement;
  final String category;
  final List<String> targetAudience;
  final double budget;
  final int impressions;
  final int clicks;
  final bool isActive;
  final DateTime startDate;
  final DateTime endDate;
  final int priority;

  Advertisement copyWith({
    String? id,
    String? title,
    String? description,
    String? imageUrl,
    String? targetUrl,
    AdType? adType,
    AdPlacement? placement,
    String? category,
    List<String>? targetAudience,
    double? budget,
    int? impressions,
    int? clicks,
    bool? isActive,
    DateTime? startDate,
    DateTime? endDate,
    int? priority,
  }) {
    return Advertisement(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      targetUrl: targetUrl ?? this.targetUrl,
      adType: adType ?? this.adType,
      placement: placement ?? this.placement,
      category: category ?? this.category,
      targetAudience: targetAudience ?? this.targetAudience,
      budget: budget ?? this.budget,
      impressions: impressions ?? this.impressions,
      clicks: clicks ?? this.clicks,
      isActive: isActive ?? this.isActive,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      priority: priority ?? this.priority,
    );
  }

  double get ctr => impressions > 0 ? (clicks / impressions * 100) : 0.0;

  bool get isRunning =>
      isActive &&
      DateTime.now().isAfter(startDate) &&
      DateTime.now().isBefore(endDate);
}

enum AdType {
  banner,
  interstitial,
  native,
  video,
}

enum AdPlacement {
  homeFeed,
  articleContent,
  bottomNavigation,
  splashScreen,
  bookmarkList,
  searchResults,
}
