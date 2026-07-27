/// Reading streak model for user engagement tracking
class ReadingStreak {
  const ReadingStreak({
    required this.currentStreak,
    required this.longestStreak,
    required this.lastReadDate,
    required this.totalArticlesRead,
    required this.currentMonthReads,
    required this.weeklyReads,
    required this.readingHistory,
  });

  final int currentStreak;
  final int longestStreak;
  final DateTime lastReadDate;
  final int totalArticlesRead;
  final int currentMonthReads;
  final List<int> weeklyReads;
  final List<DateTime> readingHistory;

  ReadingStreak copyWith({
    int? currentStreak,
    int? longestStreak,
    DateTime? lastReadDate,
    int? totalArticlesRead,
    int? currentMonthReads,
    List<int>? weeklyReads,
    List<DateTime>? readingHistory,
  }) {
    return ReadingStreak(
      currentStreak: currentStreak ?? this.currentStreak,
      longestStreak: longestStreak ?? this.longestStreak,
      lastReadDate: lastReadDate ?? this.lastReadDate,
      totalArticlesRead: totalArticlesRead ?? this.totalArticlesRead,
      currentMonthReads: currentMonthReads ?? this.currentMonthReads,
      weeklyReads: weeklyReads ?? this.weeklyReads,
      readingHistory: readingHistory ?? this.readingHistory,
    );
  }

  bool get hasReadToday {
    final today = DateTime.now();
    final lastRead = DateTime(
      lastReadDate.year,
      lastReadDate.month,
      lastReadDate.day,
    );
    final currentDate = DateTime(today.year, today.month, today.day);
    return lastRead.isAtSameMomentAs(currentDate);
  }
}
