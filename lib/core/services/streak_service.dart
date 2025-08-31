import '../../domain/entities/workout_session.dart';
import '../services/settings_service.dart';
import '../../data/datasources/local_storage_datasource.dart';

class StreakService {
  final SettingsService settingsService;
  final LocalStorageDataSource localDataSource;

  StreakService({
    required this.settingsService,
    required this.localDataSource,
  });

  /// Calculate current streak from start date and workout history
  Future<int> calculateCurrentStreak() async {
    final streakStartDate = settingsService.streakStartDate;

    // Check if this is the default (uninitialized) start date
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    final defaultDateString =
        DateTime(yesterday.year, yesterday.month, yesterday.day).toString();
    final startDateString = DateTime(
            streakStartDate.year, streakStartDate.month, streakStartDate.day)
        .toString();

    if (startDateString == defaultDateString) {
      // Initialize streak start date if it's still the default
      await initializeStreakStartDate();
      return _countConsecutiveDaysFromDate(
          await localDataSource.getAllWorkoutSessions(),
          settingsService.streakStartDate);
    }

    // For manually set streak start dates, use simple day calculation
    // This allows users to set their streak to any value (e.g., 400 days)
    final sessions = await localDataSource.getAllWorkoutSessions();
    return _calculateStreakFromStartDate(sessions, streakStartDate);
  }

  /// Adjust streak by changing start date
  Future<void> adjustStreakStartDate(DateTime newStartDate) async {
    await settingsService.setStreakStartDate(newStartDate);

    // The current streak will be recalculated automatically when getUserProgress is called
    // This ensures consistency across the app
  }

  /// Calculate streak from a specific start date
  int _countConsecutiveDaysFromDate(
      List<WorkoutSession> sessions, DateTime startDate) {
    final completedSessions = sessions.where((s) => s.completed).toList();

    if (completedSessions.isEmpty) return 0;

    // Group sessions by workout day (3am reset)
    final Map<DateTime, List<WorkoutSession>> sessionsByDay = {};
    for (final session in completedSessions) {
      final workoutDay = _getWorkoutDay(session.startTime);
      sessionsByDay.putIfAbsent(workoutDay, () => []).add(session);
    }

    final todayWorkoutDay = _getWorkoutDay(DateTime.now());
    final yesterdayWorkoutDay =
        todayWorkoutDay.subtract(const Duration(days: 1));

    // Get unique workout days and sort them (most recent first)
    final workoutDays = sessionsByDay.keys.toList()
      ..sort((a, b) => b.compareTo(a));

    if (workoutDays.isEmpty) return 0;

    // Check if the most recent workout day is today or yesterday
    final mostRecentWorkoutDay = workoutDays.first;
    if (!mostRecentWorkoutDay.isAtSameMomentAs(todayWorkoutDay) &&
        !mostRecentWorkoutDay.isAtSameMomentAs(yesterdayWorkoutDay)) {
      return 0; // Streak is broken if no workout today or yesterday
    }

    // Count consecutive workout days from the most recent workout
    int streak = 0;
    DateTime expectedDay = mostRecentWorkoutDay;

    for (final workoutDay in workoutDays) {
      if (workoutDay.isAtSameMomentAs(expectedDay)) {
        streak++;
        expectedDay = expectedDay.subtract(const Duration(days: 1));
      } else {
        // Gap in streak - stop counting
        break;
      }
    }

    return streak;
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

  /// Calculate what the current streak would be with a given start date
  /// This is useful for preview in the adjustment dialog
  Future<int> previewStreakFromDate(DateTime startDate) async {
    final sessions = await localDataSource.getAllWorkoutSessions();
    return _calculateStreakFromStartDate(sessions, startDate);
  }

  /// Calculate streak from a specific start date (for preview)
  /// This is for manual streak adjustment - simply calculates days from start date to today
  int _calculateStreakFromStartDate(
      List<WorkoutSession> sessions, DateTime startDate) {
    // Use simple date comparison without workout day logic for manual adjustment
    final startDate_clean =
        DateTime(startDate.year, startDate.month, startDate.day);
    final today_clean = DateTime.now();
    final today_date =
        DateTime(today_clean.year, today_clean.month, today_clean.day);

    // If start date is in the future, return 0
    if (startDate_clean.isAfter(today_date)) {
      return 0;
    }

    // Simple calculation: days from start date to today + 1 (inclusive)
    final daysDifference = today_date.difference(startDate_clean).inDays + 1;

    return daysDifference;
  }

  /// Initialize streak start date if not set
  Future<void> initializeStreakStartDate() async {
    // Check if this is the default (uninitialized) start date
    final streakStartDate = settingsService.streakStartDate;
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    final defaultDateString =
        DateTime(yesterday.year, yesterday.month, yesterday.day).toString();
    final startDateString = DateTime(
            streakStartDate.year, streakStartDate.month, streakStartDate.day)
        .toString();

    if (startDateString == defaultDateString) {
      final sessions = await localDataSource.getAllWorkoutSessions();
      final completedSessions = sessions.where((s) => s.completed).toList();

      if (completedSessions.isNotEmpty) {
        // Set start date to the first workout day to count all workouts
        final firstSession = completedSessions
            .reduce((a, b) => a.startTime.isBefore(b.startTime) ? a : b);
        final startDate = _getWorkoutDay(firstSession.startTime);
        await settingsService.setStreakStartDate(startDate);
      } else {
        // No workouts yet, set to today
        await settingsService.setStreakStartDate(DateTime.now());
      }
    }
  }
}
