/// Poll model for interactive features. Mirrors the content-service `/polls`
/// contract — vote counts and percentages are always server-computed, never
/// derived or trusted from client-side mutation.
enum PollStatus { draft, active, closed }

PollStatus pollStatusFromString(String? value) {
  return switch (value) {
    'active' => PollStatus.active,
    'closed' => PollStatus.closed,
    _ => PollStatus.draft,
  };
}

class PollOption {
  const PollOption({
    required this.id,
    required this.text,
    this.votes = 0,
    this.percentage = 0,
  });

  final String id;
  final String text;
  final int votes;
  final double percentage;

  factory PollOption.fromJson(Map<String, dynamic> json) {
    return PollOption(
      id: json['id']?.toString() ?? '',
      text: json['text']?.toString() ?? '',
      votes: int.tryParse(json['votes']?.toString() ?? '') ?? 0,
      percentage: double.tryParse(json['percentage']?.toString() ?? '') ?? 0,
    );
  }

  PollOption copyWith({
    String? id,
    String? text,
    int? votes,
    double? percentage,
  }) {
    return PollOption(
      id: id ?? this.id,
      text: text ?? this.text,
      votes: votes ?? this.votes,
      percentage: percentage ?? this.percentage,
    );
  }
}

class Poll {
  const Poll({
    required this.id,
    required this.question,
    required this.options,
    required this.totalVotes,
    required this.userVoteOptionId,
    required this.status,
    required this.isVotable,
    this.category = '',
    this.opensAt,
    this.closesAt,
    this.relatedArticleId,
  });

  final String id;
  final String question;
  final List<PollOption> options;
  final int totalVotes;

  /// ID of the option the current user voted for, or null if they haven't
  /// voted (or aren't authenticated). This product does not support
  /// changing a vote once cast.
  final String? userVoteOptionId;
  final PollStatus status;

  /// Server-computed: `status == active` and the current time is within
  /// [opensAt, closesAt]. Trust this over re-deriving it from the raw
  /// timestamps client-side — the backend is authoritative and avoids
  /// clock-skew disagreements.
  final bool isVotable;
  final String category;
  final DateTime? opensAt;
  final DateTime? closesAt;
  final String? relatedArticleId;

  bool get hasVoted => userVoteOptionId != null;
  bool get isClosed => status == PollStatus.closed;
  bool get canVote => isVotable && !hasVoted;

  factory Poll.fromJson(Map<String, dynamic> json) {
    final optionsJson = json['options'];
    return Poll(
      id: json['id']?.toString() ?? '',
      question: json['question']?.toString() ?? '',
      options: optionsJson is List
          ? optionsJson
              .whereType<Map<String, dynamic>>()
              .map(PollOption.fromJson)
              .toList()
          : const [],
      totalVotes: int.tryParse(json['totalVotes']?.toString() ?? '') ?? 0,
      userVoteOptionId: json['userVote']?.toString(),
      status: pollStatusFromString(json['status']?.toString()),
      isVotable: json['isVotable'] == true,
      category: json['category']?.toString() ?? '',
      opensAt: _parseDate(json['opensAt']),
      closesAt: _parseDate(json['closesAt']),
      relatedArticleId: json['articleId']?.toString(),
    );
  }

  Poll copyWith({
    String? id,
    String? question,
    List<PollOption>? options,
    int? totalVotes,
    Object? userVoteOptionId = _unset,
    PollStatus? status,
    bool? isVotable,
    String? category,
    DateTime? opensAt,
    DateTime? closesAt,
    String? relatedArticleId,
  }) {
    return Poll(
      id: id ?? this.id,
      question: question ?? this.question,
      options: options ?? this.options,
      totalVotes: totalVotes ?? this.totalVotes,
      userVoteOptionId: identical(userVoteOptionId, _unset)
          ? this.userVoteOptionId
          : userVoteOptionId as String?,
      status: status ?? this.status,
      isVotable: isVotable ?? this.isVotable,
      category: category ?? this.category,
      opensAt: opensAt ?? this.opensAt,
      closesAt: closesAt ?? this.closesAt,
      relatedArticleId: relatedArticleId ?? this.relatedArticleId,
    );
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    return DateTime.tryParse(value.toString());
  }
}

const _unset = Object();
