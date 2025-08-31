import 'package:equatable/equatable.dart';

enum AchievementCategory {
  streaks,
  workouts,
  milestones,
  special,
}

enum AchievementType {
  // Streak achievements
  firstWorkout,
  streak3Days,
  streak7Days,
  streak14Days,
  streak30Days,
  streak100Days,

  // Workout count achievements
  workouts10,
  workouts25,
  workouts50,
  workouts100,
  workouts250,
  workouts500,

  // Special achievements
  earlyBird, // Workout before 6am
  nightOwl, // Workout after 10pm
  weekendWarrior, // Workouts on weekends
  perfectWeek, // 7 workouts in a week
  customWorkoutCreator, // Create first custom workout
}

class Achievement extends Equatable {
  final String id;
  final AchievementType type;
  final AchievementCategory category;
  final String title;
  final String description;
  final String iconAsset;
  final int targetValue;
  final int currentProgress;
  final bool isUnlocked;
  final DateTime? unlockedAt;
  final int points;
  final String? shareText;

  const Achievement({
    required this.id,
    required this.type,
    required this.category,
    required this.title,
    required this.description,
    required this.iconAsset,
    required this.targetValue,
    this.currentProgress = 0,
    this.isUnlocked = false,
    this.unlockedAt,
    this.points = 10,
    this.shareText,
  });

  @override
  List<Object?> get props => [
        id,
        type,
        category,
        title,
        description,
        iconAsset,
        targetValue,
        currentProgress,
        isUnlocked,
        unlockedAt,
        points,
        shareText,
      ];

  Achievement copyWith({
    String? id,
    AchievementType? type,
    AchievementCategory? category,
    String? title,
    String? description,
    String? iconAsset,
    int? targetValue,
    int? currentProgress,
    bool? isUnlocked,
    DateTime? unlockedAt,
    int? points,
    String? shareText,
  }) {
    return Achievement(
      id: id ?? this.id,
      type: type ?? this.type,
      category: category ?? this.category,
      title: title ?? this.title,
      description: description ?? this.description,
      iconAsset: iconAsset ?? this.iconAsset,
      targetValue: targetValue ?? this.targetValue,
      currentProgress: currentProgress ?? this.currentProgress,
      isUnlocked: isUnlocked ?? this.isUnlocked,
      unlockedAt: unlockedAt ?? this.unlockedAt,
      points: points ?? this.points,
      shareText: shareText ?? this.shareText,
    );
  }

  double get progressPercentage {
    if (targetValue == 0) return 1.0;
    return (currentProgress / targetValue).clamp(0.0, 1.0);
  }

  bool get isCompleted => currentProgress >= targetValue;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type.toString().split('.').last,
      'category': category.toString().split('.').last,
      'title': title,
      'description': description,
      'iconAsset': iconAsset,
      'targetValue': targetValue,
      'currentProgress': currentProgress,
      'isUnlocked': isUnlocked,
      'unlockedAt': unlockedAt?.toIso8601String(),
      'points': points,
      'shareText': shareText,
    };
  }

  factory Achievement.fromJson(Map<String, dynamic> json) {
    return Achievement(
      id: json['id'] as String,
      type: AchievementType.values.firstWhere(
        (e) => e.toString().split('.').last == json['type'],
      ),
      category: AchievementCategory.values.firstWhere(
        (e) => e.toString().split('.').last == json['category'],
      ),
      title: json['title'] as String,
      description: json['description'] as String,
      iconAsset: json['iconAsset'] as String,
      targetValue: json['targetValue'] as int,
      currentProgress: json['currentProgress'] as int? ?? 0,
      isUnlocked: json['isUnlocked'] as bool? ?? false,
      unlockedAt: json['unlockedAt'] != null
          ? DateTime.parse(json['unlockedAt'] as String)
          : null,
      points: json['points'] as int? ?? 10,
      shareText: json['shareText'] as String?,
    );
  }

  static List<Achievement> getDefaultAchievements() {
    return [
      // Streak achievements
      Achievement(
        id: 'first_workout',
        type: AchievementType.firstWorkout,
        category: AchievementCategory.streaks,
        title: 'Erster Schritt',
        description: 'Absolviere dein erstes Training',
        iconAsset: 'assets/icons/trophy.png',
        targetValue: 1,
        points: 10,
        shareText:
            '🎉 Ich habe mein erstes Training mit FreeFitness absolviert!',
      ),

      Achievement(
        id: 'streak_3_days',
        type: AchievementType.streak3Days,
        category: AchievementCategory.streaks,
        title: 'Auf dem Weg',
        description: 'Erreiche eine 3-Tage-Serie',
        iconAsset: 'assets/icons/fire.png',
        targetValue: 3,
        points: 25,
        shareText: '🔥 3 Tage in Folge trainiert! Die Serie läuft!',
      ),

      Achievement(
        id: 'streak_7_days',
        type: AchievementType.streak7Days,
        category: AchievementCategory.streaks,
        title: 'Woche geschafft',
        description: 'Erreiche eine 7-Tage-Serie',
        iconAsset: 'assets/icons/calendar.png',
        targetValue: 7,
        points: 50,
        shareText: '📅 Eine ganze Woche durchgehalten! 7 Tage Serie!',
      ),

      Achievement(
        id: 'streak_30_days',
        type: AchievementType.streak30Days,
        category: AchievementCategory.streaks,
        title: 'Monats-Champion',
        description: 'Erreiche eine 30-Tage-Serie',
        iconAsset: 'assets/icons/crown.png',
        targetValue: 30,
        points: 200,
        shareText: '👑 30 Tage Serie erreicht! Ich bin unstoppbar!',
      ),

      // Workout count achievements
      Achievement(
        id: 'workouts_10',
        type: AchievementType.workouts10,
        category: AchievementCategory.workouts,
        title: 'Erste Erfolge',
        description: 'Absolviere 10 Trainings',
        iconAsset: 'assets/icons/medal.png',
        targetValue: 10,
        points: 30,
        shareText: '💪 10 Trainings geschafft! Der Anfang ist gemacht!',
      ),

      Achievement(
        id: 'workouts_50',
        type: AchievementType.workouts50,
        category: AchievementCategory.workouts,
        title: 'Halbhundert',
        description: 'Absolviere 50 Trainings',
        iconAsset: 'assets/icons/star.png',
        targetValue: 50,
        points: 100,
        shareText: '⭐ 50 Trainings absolviert! Fitness wird zur Gewohnheit!',
      ),

      Achievement(
        id: 'workouts_100',
        type: AchievementType.workouts100,
        category: AchievementCategory.workouts,
        title: 'Jahrhundert',
        description: 'Absolviere 100 Trainings',
        iconAsset: 'assets/icons/diamond.png',
        targetValue: 100,
        points: 250,
        shareText: '💎 100 Trainings erreicht! Fitness-Legende in the making!',
      ),

      // Special achievements
      Achievement(
        id: 'early_bird',
        type: AchievementType.earlyBird,
        category: AchievementCategory.special,
        title: 'Früher Vogel',
        description: 'Trainiere vor 6:00 Uhr morgens',
        iconAsset: 'assets/icons/sunrise.png',
        targetValue: 1,
        points: 40,
        shareText: '🌅 Frühsport geschafft! Der frühe Vogel fängt den Wurm!',
      ),

      Achievement(
        id: 'custom_workout_creator',
        type: AchievementType.customWorkoutCreator,
        category: AchievementCategory.special,
        title: 'Workout-Designer',
        description: 'Erstelle dein erstes eigenes Workout',
        iconAsset: 'assets/icons/palette.png',
        targetValue: 1,
        points: 30,
        shareText:
            '🎨 Mein erstes eigenes Workout erstellt! Kreativität meets Fitness!',
      ),

      Achievement(
        id: 'perfect_week',
        type: AchievementType.perfectWeek,
        category: AchievementCategory.special,
        title: 'Perfekte Woche',
        description: 'Trainiere 7 Tage in einer Woche',
        iconAsset: 'assets/icons/perfect.png',
        targetValue: 7,
        points: 100,
        shareText: '🏆 Perfekte Woche! 7 von 7 Tagen trainiert!',
      ),
    ];
  }
}
