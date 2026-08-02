/// The single strongest reason an article surfaced in the feed. Mirrors the
/// feed-service `FeedReason` contract. Never carries raw scores or user data.
enum FeedReasonCode {
  breakingNews,
  selectedLocality,
  selectedMandal,
  selectedDistrict,
  selectedState,
  followedTopic,
  chosenLanguage,
  trendingLocally,
  trending,
  editoriallyFeatured,
  generalFeed;

  static FeedReasonCode fromApi(String? value) {
    switch (value) {
      case 'BREAKING_NEWS':
        return breakingNews;
      case 'SELECTED_LOCALITY':
        return selectedLocality;
      case 'SELECTED_MANDAL':
        return selectedMandal;
      case 'SELECTED_DISTRICT':
        return selectedDistrict;
      case 'SELECTED_STATE':
        return selectedState;
      case 'FOLLOWED_TOPIC':
        return followedTopic;
      case 'CHOSEN_LANGUAGE':
        return chosenLanguage;
      case 'TRENDING_LOCALLY':
        return trendingLocally;
      case 'TRENDING':
        return trending;
      case 'EDITORIALLY_FEATURED':
        return editoriallyFeatured;
      default:
        return generalFeed;
    }
  }
}

enum FeedReasonAction { changeLocation, manageTopics, showFewer }

class FeedReason {
  const FeedReason({
    required this.reasonCode,
    this.displayParameters = const {},
    this.availableActions = const [],
  });

  final FeedReasonCode reasonCode;
  final Map<String, String> displayParameters;
  final List<FeedReasonAction> availableActions;

  /// Safe default — used whenever the backend omitted the field or it failed
  /// to parse. Never null in an [ArticlePreview].
  static const FeedReason general = FeedReason(
    reasonCode: FeedReasonCode.generalFeed,
    availableActions: [FeedReasonAction.showFewer],
  );

  factory FeedReason.fromJson(Map<String, dynamic>? json) {
    if (json == null) return general;
    final params = <String, String>{};
    final rawParams = json['displayParameters'];
    if (rawParams is Map) {
      rawParams.forEach((key, value) {
        if (value != null) params[key.toString()] = value.toString();
      });
    }
    final actions = ((json['availableActions'] as List<dynamic>?) ?? const [])
        .map((a) => _actionFromApi(a?.toString()))
        .whereType<FeedReasonAction>()
        .toList();
    return FeedReason(
      reasonCode: FeedReasonCode.fromApi(json['reasonCode']?.toString()),
      displayParameters: params,
      availableActions: actions,
    );
  }

  static FeedReasonAction? _actionFromApi(String? value) {
    switch (value) {
      case 'CHANGE_LOCATION':
        return FeedReasonAction.changeLocation;
      case 'MANAGE_TOPICS':
        return FeedReasonAction.manageTopics;
      case 'SHOW_FEWER':
        return FeedReasonAction.showFewer;
      default:
        return null;
    }
  }
}
