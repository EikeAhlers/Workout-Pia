import '../../domain/entities/achievement.dart';
import '../../domain/entities/workout_session.dart';

import '../../domain/entities/workout.dart';
import '../../domain/repositories/achievement_repository.dart';
import '../../domain/repositories/workout_session_repository.dart';

import 'streak_service.dart';

class AchievementService {
  final AchievementRepository _achievementRepository;
  final WorkoutSessionRepository _workoutSessionRepository;
  final StreakService _streakService;

  AchievementService({
    required AchievementRepository achievementRepository,
    required WorkoutSessionRepository workoutSessionRepository,
    required StreakService streakService,
  })  : _achievementRepository = achievementRepository,
        _workoutSessionRepository = workoutSessionRepository,
        _streakService = streakService;

  /// Evaluate achievements after workout completion
  Future<List<Achievement>> evaluateWorkoutAchievements(
      WorkoutSession session) async {
    final newlyUnlocked = <Achievement>[];

    try {
      if (!session.completed) return newlyUnlocked;

      // Get all achievements to check
      final achievements = await _achievementRepository.getAllAchievements();
      final unlockedAchievements = <Achievement>[];

      // Check first workout achievement
      final firstWorkoutAchievement = achievements.firstWhere(
        (a) => a.type == AchievementType.firstWorkout,
        orElse: () => achievements.first,
      );

      if (!firstWorkoutAchievement.isUnlocked) {
        await _achievementRepository
            .unlockAchievement(firstWorkoutAchievement.id);
        unlockedAchievements.add(firstWorkoutAchievement);
      }

      // Check workout count achievements
      final totalWorkouts = await _getTotalCompletedWorkouts();
      await _checkWorkoutCountAchievements(
          totalWorkouts, achievements, unlockedAchievements);

      // Check streak achievements
      final currentStreak = await _streakService.calculateCurrentStreak();
      await _checkStreakAchievements(
          currentStreak, achievements, unlockedAchievements);

      // Check special achievements
      await _checkSpecialAchievements(
          session, achievements, unlockedAchievements);

      newlyUnlocked.addAll(unlockedAchievements);
    } catch (e) {
      print('Error evaluating workout achievements: $e');
    }

    return newlyUnlocked;
  }

  /// Evaluate achievements after custom workout creation
  Future<List<Achievement>> evaluateCustomWorkoutAchievements(
      Workout customWorkout) async {
    final newlyUnlocked = <Achievement>[];

    try {
      final achievements = await _achievementRepository.getAllAchievements();

      // Check custom workout creator achievement
      final customWorkoutAchievement = achievements.firstWhere(
        (a) => a.type == AchievementType.customWorkoutCreator,
        orElse: () => achievements.first,
      );

      if (!customWorkoutAchievement.isUnlocked) {
        await _achievementRepository
            .unlockAchievement(customWorkoutAchievement.id);
        newlyUnlocked.add(customWorkoutAchievement);
      }
    } catch (e) {
      print('Error evaluating custom workout achievements: $e');
    }

    return newlyUnlocked;
  }

  /// Get recently unlocked achievements for notifications
  Future<List<Achievement>> getRecentlyUnlockedAchievements() async {
    return await _achievementRepository.getRecentlyUnlockedAchievements();
  }

  /// Mark achievements as seen (clear notification)
  Future<void> markAchievementsAsSeen(List<String> achievementIds) async {
    await _achievementRepository.markAchievementsAsSeen(achievementIds);
  }

  /// Get all achievements with current progress
  Future<List<Achievement>> getAllAchievements() async {
    return await _achievementRepository.getAllAchievements();
  }

  /// Get achievements by category
  Future<List<Achievement>> getAchievementsByCategory(
      AchievementCategory category) async {
    return await _achievementRepository.getAchievementsByCategory(category);
  }

  /// Get total achievement points
  Future<int> getTotalPoints() async {
    return await _achievementRepository.getTotalPoints();
  }

  /// Check workout count achievements
  Future<void> _checkWorkoutCountAchievements(
    int totalWorkouts,
    List<Achievement> achievements,
    List<Achievement> unlockedAchievements,
  ) async {
    final workoutCountAchievements = [
      AchievementType.workouts10,
      AchievementType.workouts25,
      AchievementType.workouts50,
      AchievementType.workouts100,
      AchievementType.workouts250,
      AchievementType.workouts500,
    ];

    for (final type in workoutCountAchievements) {
      final achievement = achievements.firstWhere(
        (a) => a.type == type,
        orElse: () => achievements.first,
      );

      if (!achievement.isUnlocked && totalWorkouts >= achievement.targetValue) {
        await _achievementRepository.unlockAchievement(achievement.id);
        unlockedAchievements.add(achievement);
      } else if (!achievement.isUnlocked) {
        // Update progress
        await _achievementRepository.updateAchievementProgress(
          achievement.id,
          totalWorkouts,
        );
      }
    }
  }

  /// Check streak achievements
  Future<void> _checkStreakAchievements(
    int currentStreak,
    List<Achievement> achievements,
    List<Achievement> unlockedAchievements,
  ) async {
    final streakAchievements = [
      AchievementType.streak3Days,
      AchievementType.streak7Days,
      AchievementType.streak14Days,
      AchievementType.streak30Days,
      AchievementType.streak100Days,
    ];

    for (final type in streakAchievements) {
      final achievement = achievements.firstWhere(
        (a) => a.type == type,
        orElse: () => achievements.first,
      );

      if (!achievement.isUnlocked && currentStreak >= achievement.targetValue) {
        await _achievementRepository.unlockAchievement(achievement.id);
        unlockedAchievements.add(achievement);
      } else if (!achievement.isUnlocked) {
        // Update progress
        await _achievementRepository.updateAchievementProgress(
          achievement.id,
          currentStreak,
        );
      }
    }
  }

  /// Check special achievements based on workout session
  Future<void> _checkSpecialAchievements(
    WorkoutSession session,
    List<Achievement> achievements,
    List<Achievement> unlockedAchievements,
  ) async {
    // Early bird achievement (workout before 6am)
    if (session.startTime.hour < 6) {
      final earlyBirdAchievement = achievements.firstWhere(
        (a) => a.type == AchievementType.earlyBird,
        orElse: () => achievements.first,
      );

      if (!earlyBirdAchievement.isUnlocked) {
        await _achievementRepository.unlockAchievement(earlyBirdAchievement.id);
        unlockedAchievements.add(earlyBirdAchievement);
      }
    }

    // Night owl achievement (workout after 10pm)
    if (session.startTime.hour >= 22) {
      final nightOwlAchievement = achievements.firstWhere(
        (a) => a.type == AchievementType.nightOwl,
        orElse: () => achievements.first,
      );

      if (!nightOwlAchievement.isUnlocked) {
        await _achievementRepository.unlockAchievement(nightOwlAchievement.id);
        unlockedAchievements.add(nightOwlAchievement);
      }
    }

    // Weekend warrior (workout on weekend)
    if (session.startTime.weekday >= 6) {
      // Saturday = 6, Sunday = 7
      final weekendWarriorAchievement = achievements.firstWhere(
        (a) => a.type == AchievementType.weekendWarrior,
        orElse: () => achievements.first,
      );

      if (!weekendWarriorAchievement.isUnlocked) {
        await _achievementRepository
            .unlockAchievement(weekendWarriorAchievement.id);
        unlockedAchievements.add(weekendWarriorAchievement);
      }
    }

    // Perfect week achievement (7 workouts in current week)
    await _checkPerfectWeekAchievement(
        session, achievements, unlockedAchievements);
  }

  /// Check perfect week achievement
  Future<void> _checkPerfectWeekAchievement(
    WorkoutSession session,
    List<Achievement> achievements,
    List<Achievement> unlockedAchievements,
  ) async {
    final perfectWeekAchievement = achievements.firstWhere(
      (a) => a.type == AchievementType.perfectWeek,
      orElse: () => achievements.first,
    );

    if (perfectWeekAchievement.isUnlocked) return;

    // Get start of current week (Monday)
    final now = session.startTime;
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    final startOfWeekDate =
        DateTime(startOfWeek.year, startOfWeek.month, startOfWeek.day);

    // Get end of current week (Sunday)
    final endOfWeek = startOfWeekDate
        .add(const Duration(days: 6, hours: 23, minutes: 59, seconds: 59));

    // Count workouts in current week
    final allSessions = await _workoutSessionRepository.getAllSessions();
    final weekWorkouts = allSessions
        .where((s) =>
            s.completed &&
            s.startTime.isAfter(startOfWeekDate) &&
            s.startTime.isBefore(endOfWeek))
        .length;

    if (weekWorkouts >= 7) {
      await _achievementRepository.unlockAchievement(perfectWeekAchievement.id);
      unlockedAchievements.add(perfectWeekAchievement);
    } else {
      // Update progress
      await _achievementRepository.updateAchievementProgress(
        perfectWeekAchievement.id,
        weekWorkouts,
      );
    }
  }

  /// Get total completed workouts count
  Future<int> _getTotalCompletedWorkouts() async {
    final sessions = await _workoutSessionRepository.getAllSessions();
    return sessions.where((s) => s.completed).length;
  }
}
