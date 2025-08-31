import 'dart:convert';
import '../../domain/entities/user_progress.dart';
import '../../domain/entities/workout_session.dart';
import '../../domain/repositories/progress_repository.dart';
import '../datasources/local_storage_datasource.dart';
import '../../core/services/settings_service.dart';
import '../../core/services/streak_service.dart';

class ProgressRepositoryImpl implements ProgressRepository {
  final LocalStorageDataSource localDataSource;
  final SettingsService settingsService;
  final StreakService streakService;

  ProgressRepositoryImpl({
    required this.localDataSource,
    required this.settingsService,
    required this.streakService,
  });

  @override
  Future<UserProgress> getUserProgress() async {
    try {
      final progress = await localDataSource.getUserProgress();
      if (progress == null) {
        // Return empty progress if none exists
        final emptyProgress = UserProgress.empty();
        await localDataSource.saveUserProgress(emptyProgress);
        return emptyProgress;
      }

      // Migrate existing streak data if needed
      await _migrateStreakDataIfNeeded(progress);

      // Use StreakService to calculate current streak
      final currentStreak = await streakService.calculateCurrentStreak();

      // Update progress if streak has changed (e.g., due to day transition)
      if (currentStreak != progress.currentStreak) {
        final updatedProgress = progress.copyWith(
          currentStreak: currentStreak,
          longestStreak: currentStreak > progress.longestStreak
              ? currentStreak
              : progress.longestStreak,
        );
        await localDataSource.saveUserProgress(updatedProgress);
        return updatedProgress;
      }

      return progress;
    } catch (e) {
      print('Error getting user progress: $e');
      // Return empty progress on any error
      final emptyProgress = UserProgress.empty();
      try {
        await localDataSource.saveUserProgress(emptyProgress);
      } catch (saveError) {
        print('Error saving empty progress: $saveError');
      }
      return emptyProgress;
    }
  }

  @override
  Future<void> updateUserProgress(WorkoutSession completedSession) async {
    try {
      final currentProgress = await getUserProgress();
      final sessions = await localDataSource.getAllWorkoutSessions();

      // Check if already worked out today (using 3am reset)
      final workoutDay = _getWorkoutDay(completedSession.startTime);

      final alreadyWorkedOutToday = sessions.any((session) =>
          session.completed &&
          _getWorkoutDay(session.startTime).isAtSameMomentAs(workoutDay) &&
          session.id != completedSession.id);

      // Calculate new streak (only if haven't worked out today already)
      int newStreak = currentProgress.currentStreak;
      if (!alreadyWorkedOutToday) {
        newStreak = _calculateStreakWithNewSession(sessions, completedSession);
      }

      final newLongestStreak = newStreak > currentProgress.longestStreak
          ? newStreak
          : currentProgress.longestStreak;

      // Update calendar (using workout day, not calendar day)
      final updatedCalendar =
          Map<DateTime, bool>.from(currentProgress.workoutCalendar);
      updatedCalendar[workoutDay] = true;

      // Get recent sessions (last 30 days)
      final thirtyDaysAgo = DateTime.now().subtract(const Duration(days: 30));
      final recentSessions = sessions
          .where((session) => session.startTime.isAfter(thirtyDaysAgo))
          .toList();

      final updatedProgress = currentProgress.copyWith(
        totalWorkouts: currentProgress.totalWorkouts + 1,
        currentStreak: newStreak,
        longestStreak: newLongestStreak,
        lastWorkoutDate: completedSession.startTime,
        totalCaloriesBurned: currentProgress.totalCaloriesBurned +
            completedSession.caloriesBurned,
        workoutCalendar: updatedCalendar,
        recentSessions: recentSessions,
      );

      await localDataSource.saveUserProgress(updatedProgress);
    } catch (e) {
      throw ProgressRepositoryException('Failed to update user progress: $e');
    }
  }

  @override
  Future<void> resetProgress() async {
    try {
      final emptyProgress = UserProgress.empty();
      await localDataSource.saveUserProgress(emptyProgress);
      // Also reset the streak start date to today instead of null
      await settingsService.setStreakStartDate(DateTime.now());
    } catch (e) {
      throw ProgressRepositoryException('Failed to reset progress: $e');
    }
  }

  @override
  Future<String> exportProgressData() async {
    try {
      final progress = await getUserProgress();
      final sessions = await localDataSource.getAllWorkoutSessions();

      final exportData = {
        'progress': progress.toJson(),
        'sessions': sessions.map((s) => s.toJson()).toList(),
        'exportDate': DateTime.now().toIso8601String(),
        'version': '1.0',
      };

      return jsonEncode(exportData);
    } catch (e) {
      throw ProgressRepositoryException('Failed to export progress data: $e');
    }
  }

  @override
  Future<void> importProgressData(String data) async {
    try {
      final importData = jsonDecode(data) as Map<String, dynamic>;

      // Validate import data
      if (!importData.containsKey('progress') ||
          !importData.containsKey('sessions')) {
        throw ProgressRepositoryException('Invalid import data format');
      }

      // Import progress
      final progress =
          UserProgress.fromJson(importData['progress'] as Map<String, dynamic>);
      await localDataSource.saveUserProgress(progress);

      // Import sessions
      final sessions = (importData['sessions'] as List)
          .map((s) => WorkoutSession.fromJson(s as Map<String, dynamic>))
          .toList();

      for (final session in sessions) {
        await localDataSource.saveWorkoutSession(session);
      }
    } catch (e) {
      throw ProgressRepositoryException('Failed to import progress data: $e');
    }
  }

  @override
  Future<void> adjustStreak(DateTime startDate, int streakDays) async {
    try {
      // Use StreakService to adjust streak start date
      await streakService.adjustStreakStartDate(startDate);

      // Recalculate progress with new streak
      final currentProgress = await getUserProgress();
      final newCurrentStreak = await streakService.calculateCurrentStreak();

      final updatedProgress = currentProgress.copyWith(
        currentStreak: newCurrentStreak,
        longestStreak: newCurrentStreak > currentProgress.longestStreak
            ? newCurrentStreak
            : currentProgress.longestStreak,
      );

      await localDataSource.saveUserProgress(updatedProgress);
    } catch (e) {
      throw ProgressRepositoryException('Failed to adjust streak: $e');
    }
  }

  /// Migrate existing streak data to use start date approach
  Future<void> _migrateStreakDataIfNeeded(UserProgress progress) async {
    try {
      // Get the streak start date from settings
      final startDate = settingsService.streakStartDate;

      // If streakStartDate returns the default value (yesterday), we need to migrate
      final yesterday = DateTime.now().subtract(const Duration(days: 1));
      final defaultDateString =
          DateTime(yesterday.year, yesterday.month, yesterday.day).toString();
      final startDateString =
          DateTime(startDate.year, startDate.month, startDate.day).toString();

      if (startDateString == defaultDateString) {
        // Need to migrate - no custom start date has been set

        // If user has a current streak, calculate approximate start date
        if (progress.currentStreak > 0) {
          final approximateStartDate = DateTime.now()
              .subtract(Duration(days: progress.currentStreak - 1));

          // Set the streak start date
          await settingsService.setStreakStartDate(approximateStartDate);

          print(
              'Migrated streak data: ${progress.currentStreak} days -> start date: $approximateStartDate');
        } else {
          // Initialize streak service for future use
          await streakService.initializeStreakStartDate();
        }
      }
    } catch (e) {
      print('Error migrating streak data: $e');
      // Initialize streak service as fallback
      await streakService.initializeStreakStartDate();
    }
  }

  /// Get the workout day for a given DateTime (day resets at 3am)
  DateTime _getWorkoutDay(DateTime dateTime) {
    // If it's before 3am, consider it part of the previous day
    if (dateTime.hour < 3) {
      final previousDay = dateTime.subtract(const Duration(days: 1));
      return DateTime(previousDay.year, previousDay.month, previousDay.day);
    } else {
      return DateTime(dateTime.year, dateTime.month, dateTime.day);
    }
  }

  /// Calculate streak including the new session
  int _calculateStreakWithNewSession(
      List<WorkoutSession> allSessions, WorkoutSession newSession) {
    final completedSessions = allSessions.where((s) => s.completed).toList();

    // Add the new session to the list for calculation
    final sessionsWithNew = [...completedSessions, newSession];

    if (sessionsWithNew.isEmpty) return 0;

    // Group sessions by workout day (3am reset)
    final Map<DateTime, List<WorkoutSession>> sessionsByDay = {};
    for (final session in sessionsWithNew) {
      final workoutDay = _getWorkoutDay(session.startTime);
      sessionsByDay.putIfAbsent(workoutDay, () => []).add(session);
    }

    // Get unique workout days and sort them (most recent first)
    final workoutDays = sessionsByDay.keys.toList()
      ..sort((a, b) => b.compareTo(a));

    if (workoutDays.isEmpty) return 0;

    final todayWorkoutDay = _getWorkoutDay(DateTime.now());
    final yesterdayWorkoutDay =
        _getWorkoutDay(DateTime.now().subtract(const Duration(days: 1)));

    // Check if the most recent workout day is today or yesterday
    final mostRecentWorkoutDay = workoutDays.first;
    if (!mostRecentWorkoutDay.isAtSameMomentAs(todayWorkoutDay) &&
        !mostRecentWorkoutDay.isAtSameMomentAs(yesterdayWorkoutDay)) {
      return 0; // Streak is broken
    }

    // Count consecutive workout days
    int streak = 0;
    DateTime expectedDay = mostRecentWorkoutDay;

    for (final workoutDay in workoutDays) {
      if (workoutDay.isAtSameMomentAs(expectedDay)) {
        streak++;
        expectedDay = expectedDay.subtract(const Duration(days: 1));
      } else {
        // Gap in streak
        break;
      }
    }

    return streak;
  }
}

class ProgressRepositoryException implements Exception {
  final String message;

  const ProgressRepositoryException(this.message);

  @override
  String toString() => 'ProgressRepositoryException: $message';
}
