import 'package:equatable/equatable.dart';
import 'workout_session.dart';

class UserProgress extends Equatable {
  final int totalWorkouts;
  final int currentStreak;
  final int longestStreak;
  final DateTime? lastWorkoutDate;
  final int totalCaloriesBurned;
  final Map<DateTime, bool> workoutCalendar;
  final List<WorkoutSession> recentSessions;

  const UserProgress({
    required this.totalWorkouts,
    required this.currentStreak,
    required this.longestStreak,
    this.lastWorkoutDate,
    required this.totalCaloriesBurned,
    required this.workoutCalendar,
    required this.recentSessions,
  });

  @override
  List<Object?> get props => [
        totalWorkouts,
        currentStreak,
        longestStreak,
        lastWorkoutDate,
        totalCaloriesBurned,
        workoutCalendar,
        recentSessions,
      ];

  UserProgress copyWith({
    int? totalWorkouts,
    int? currentStreak,
    int? longestStreak,
    DateTime? lastWorkoutDate,
    int? totalCaloriesBurned,
    Map<DateTime, bool>? workoutCalendar,
    List<WorkoutSession>? recentSessions,
  }) {
    return UserProgress(
      totalWorkouts: totalWorkouts ?? this.totalWorkouts,
      currentStreak: currentStreak ?? this.currentStreak,
      longestStreak: longestStreak ?? this.longestStreak,
      lastWorkoutDate: lastWorkoutDate ?? this.lastWorkoutDate,
      totalCaloriesBurned: totalCaloriesBurned ?? this.totalCaloriesBurned,
      workoutCalendar: workoutCalendar ?? this.workoutCalendar,
      recentSessions: recentSessions ?? this.recentSessions,
    );
  }

  bool get hasWorkedOutToday {
    if (recentSessions.isEmpty) return false;

    final todayWorkoutDay = _getWorkoutDay(DateTime.now());

    return recentSessions.any((session) =>
        session.completed &&
        _getWorkoutDay(session.startTime).isAtSameMomentAs(todayWorkoutDay));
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

  int get workoutsThisWeek {
    final now = DateTime.now();
    final currentWorkoutDay = _getWorkoutDay(now);

    // Calculate the start of the workout week (Monday at 3am)
    final weekStart = currentWorkoutDay
        .subtract(Duration(days: currentWorkoutDay.weekday - 1));
    final weekStartWith3am =
        DateTime(weekStart.year, weekStart.month, weekStart.day, 3);

    // Group sessions by workout day to avoid counting multiple workouts on same day
    final Map<DateTime, bool> workoutDays = {};
    for (final session in recentSessions) {
      if (session.completed && session.startTime.isAfter(weekStartWith3am)) {
        final workoutDay = _getWorkoutDay(session.startTime);
        workoutDays[workoutDay] = true;
      }
    }

    return workoutDays.length;
  }

  int get workoutsThisMonth {
    final now = DateTime.now();
    final monthStart = DateTime(now.year, now.month, 1);
    return recentSessions
        .where((session) =>
            session.completed && session.startTime.isAfter(monthStart))
        .length;
  }

  Map<String, dynamic> toJson() {
    return {
      'totalWorkouts': totalWorkouts,
      'currentStreak': currentStreak,
      'longestStreak': longestStreak,
      'lastWorkoutDate': lastWorkoutDate?.toIso8601String(),
      'totalCaloriesBurned': totalCaloriesBurned,
      'workoutCalendar': workoutCalendar.map(
        (key, value) => MapEntry(key.toIso8601String(), value),
      ),
      'recentSessions': recentSessions.map((e) => e.toJson()).toList(),
    };
  }

  factory UserProgress.fromJson(Map<String, dynamic> json) {
    try {
      return UserProgress(
        totalWorkouts: json['totalWorkouts'] as int? ?? 0,
        currentStreak: json['currentStreak'] as int? ?? 0,
        longestStreak: json['longestStreak'] as int? ?? 0,
        lastWorkoutDate: json['lastWorkoutDate'] != null
            ? DateTime.parse(json['lastWorkoutDate'] as String)
            : null,
        totalCaloriesBurned: json['totalCaloriesBurned'] as int? ?? 0,
        workoutCalendar: _parseWorkoutCalendar(json['workoutCalendar']),
        recentSessions: _parseRecentSessions(json['recentSessions']),
      );
    } catch (e) {
      print('Error parsing UserProgress: $e');
      return UserProgress.empty();
    }
  }

  static Map<DateTime, bool> _parseWorkoutCalendar(dynamic data) {
    try {
      if (data == null) return {};
      final map = data as Map;
      return map.map(
        (key, value) => MapEntry(DateTime.parse(key.toString()), value as bool),
      );
    } catch (e) {
      print('Error parsing workout calendar: $e');
      return {};
    }
  }

  static List<WorkoutSession> _parseRecentSessions(dynamic data) {
    try {
      if (data == null) return [];
      final list = data as List;
      return list
          .map((e) =>
              WorkoutSession.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    } catch (e) {
      print('Error parsing recent sessions: $e');
      return [];
    }
  }

  static UserProgress empty() {
    return const UserProgress(
      totalWorkouts: 0,
      currentStreak: 0,
      longestStreak: 0,
      totalCaloriesBurned: 0,
      workoutCalendar: {},
      recentSessions: [],
    );
  }
}
