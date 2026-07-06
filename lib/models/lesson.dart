class Lesson {
  final String id;
  final String title;
  final String titleUrdu;
  final String description;
  final String descriptionUrdu;
  final String icon;
  final int durationMinutes;
  final List<LessonItem> items;
  final int rewardCoins;
  final bool isPremium;

  Lesson({
    required this.id,
    required this.title,
    required this.titleUrdu,
    required this.description,
    required this.descriptionUrdu,
    required this.icon,
    required this.durationMinutes,
    required this.items,
    this.rewardCoins = 10,
    this.isPremium = false,
  });
}

class LessonItem {
  final String id;
  final String english;
  final String urdu;
  final String romanUrdu;
  final String hint;
  final String type; // 'listen', 'repeat', 'translate', 'match'

  LessonItem({
    required this.id,
    required this.english,
    required this.urdu,
    required this.romanUrdu,
    required this.hint,
    required this.type,
  });
}

class UserProgress {
  final String lessonId;
  final int score;
  final bool completed;
  final DateTime completedAt;

  UserProgress({
    required this.lessonId,
    required this.score,
    required this.completed,
    required this.completedAt,
  });

  Map<String, dynamic> toJson() => {
        'lessonId': lessonId,
        'score': score,
        'completed': completed,
        'completedAt': completedAt.toIso8601String(),
      };

  factory UserProgress.fromJson(Map<String, dynamic> json) => UserProgress(
        lessonId: json['lessonId'] as String,
        score: json['score'] as int,
        completed: json['completed'] as bool,
        completedAt: DateTime.parse(json['completedAt'] as String),
      );
}
