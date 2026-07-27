/// Achievement model for the gamification system
class Achievement {
  const Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.points,
    required this.category,
    required this.isUnlocked,
    required this.progress,
    required this.maxProgress,
    required this.unlockDate,
  });

  final String id;
  final String title;
  final String description;
  final String icon;
  final int points;
  final String category;
  final bool isUnlocked;
  final int progress;
  final int maxProgress;
  final DateTime? unlockDate;

  Achievement copyWith({
    String? id,
    String? title,
    String? description,
    String? icon,
    int? points,
    String? category,
    bool? isUnlocked,
    int? progress,
    int? maxProgress,
    DateTime? unlockDate,
  }) {
    return Achievement(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      icon: icon ?? this.icon,
      points: points ?? this.points,
      category: category ?? this.category,
      isUnlocked: isUnlocked ?? this.isUnlocked,
      progress: progress ?? this.progress,
      maxProgress: maxProgress ?? this.maxProgress,
      unlockDate: unlockDate ?? this.unlockDate,
    );
  }

  double get progressPercentage {
    if (maxProgress == 0) return 0;
    return (progress / maxProgress).clamp(0.0, 1.0);
  }
}
