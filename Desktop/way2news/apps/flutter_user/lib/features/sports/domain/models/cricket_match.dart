/// Cricket match model for the sports section
class CricketMatch {
  const CricketMatch({
    required this.id,
    required this.homeTeam,
    required this.awayTeam,
    required this.venue,
    required this.series,
    required this.matchDate,
    required this.status,
    required this.currentScore,
    required this.currentInnings,
    required this.toss,
    required this.homeTeamSquad,
    required this.awayTeamSquad,
    this.homeTeamScore = '',
    this.awayTeamScore = '',
    this.matchResult = '',
    this.manOfTheMatch = '',
    this.isLive = false,
  });

  final String id;
  final String homeTeam;
  final String awayTeam;
  final String venue;
  final String series;
  final DateTime matchDate;
  final String status;
  final String currentScore;
  final String currentInnings;
  final String toss;
  final List<String> homeTeamSquad;
  final List<String> awayTeamSquad;
  final String homeTeamScore;
  final String awayTeamScore;
  final String matchResult;
  final String manOfTheMatch;
  final bool isLive;

  CricketMatch copyWith({
    String? id,
    String? homeTeam,
    String? awayTeam,
    String? venue,
    String? series,
    DateTime? matchDate,
    String? status,
    String? currentScore,
    String? currentInnings,
    String? toss,
    List<String>? homeTeamSquad,
    List<String>? awayTeamSquad,
    String? homeTeamScore,
    String? awayTeamScore,
    String? matchResult,
    String? manOfTheMatch,
    bool? isLive,
  }) {
    return CricketMatch(
      id: id ?? this.id,
      homeTeam: homeTeam ?? this.homeTeam,
      awayTeam: awayTeam ?? this.awayTeam,
      venue: venue ?? this.venue,
      series: series ?? this.series,
      matchDate: matchDate ?? this.matchDate,
      status: status ?? this.status,
      currentScore: currentScore ?? this.currentScore,
      currentInnings: currentInnings ?? this.currentInnings,
      toss: toss ?? this.toss,
      homeTeamSquad: homeTeamSquad ?? this.homeTeamSquad,
      awayTeamSquad: awayTeamSquad ?? this.awayTeamSquad,
      homeTeamScore: homeTeamScore ?? this.homeTeamScore,
      awayTeamScore: awayTeamScore ?? this.awayTeamScore,
      matchResult: matchResult ?? this.matchResult,
      manOfTheMatch: manOfTheMatch ?? this.manOfTheMatch,
      isLive: isLive ?? this.isLive,
    );
  }
}
