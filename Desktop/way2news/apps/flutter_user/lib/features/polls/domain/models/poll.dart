/// Poll model for interactive features
class Poll {
  const Poll({
    required this.id,
    required this.question,
    required this.options,
    required this.totalVotes,
    required this.userVote,
    required this.isClosed,
    required this.createdAt,
    required this.expiresAt,
    required this.relatedArticleId,
    required this.category,
  });

  final String id;
  final String question;
  final List<PollOption> options;
  final int totalVotes;
  final String? userVote; // ID of the option user voted for
  final bool isClosed;
  final DateTime createdAt;
  final DateTime expiresAt;
  final String? relatedArticleId;
  final String category;

  Poll copyWith({
    String? id,
    String? question,
    List<PollOption>? options,
    int? totalVotes,
    String? userVote,
    bool? isClosed,
    DateTime? createdAt,
    DateTime? expiresAt,
    String? relatedArticleId,
    String? category,
  }) {
    return Poll(
      id: id ?? this.id,
      question: question ?? this.question,
      options: options ?? this.options,
      totalVotes: totalVotes ?? this.totalVotes,
      userVote: userVote ?? this.userVote,
      isClosed: isClosed ?? this.isClosed,
      createdAt: createdAt ?? this.createdAt,
      expiresAt: expiresAt ?? this.expiresAt,
      relatedArticleId: relatedArticleId ?? this.relatedArticleId,
      category: category ?? this.category,
    );
  }

  bool get hasVoted => userVote != null;

  bool get isActive => !isClosed && DateTime.now().isBefore(expiresAt);

  List<PollResult> getResults() {
    return options.map((option) {
      final percentage = totalVotes > 0
          ? (option.votes / totalVotes * 100).toStringAsFixed(1)
          : '0.0';
      return PollResult(
        option: option,
        percentage: double.parse(percentage),
        votes: option.votes,
        isSelected: option.id == userVote,
      );
    }).toList();
  }
}

class PollOption {
  const PollOption({
    required this.id,
    required this.text,
    required this.votes,
  });

  final String id;
  final String text;
  final int votes;

  PollOption copyWith({
    String? id,
    String? text,
    int? votes,
  }) {
    return PollOption(
      id: id ?? this.id,
      text: text ?? this.text,
      votes: votes ?? this.votes,
    );
  }
}

class PollResult {
  final PollOption option;
  final double percentage;
  final int votes;
  final bool isSelected;

  PollResult({
    required this.option,
    required this.percentage,
    required this.votes,
    required this.isSelected,
  });
}
