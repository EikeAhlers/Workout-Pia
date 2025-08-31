import '../entities/workout_session.dart';

abstract class WorkoutSessionRepository {
  /// Get all workout sessions
  Future<List<WorkoutSession>> getAllSessions();

  /// Get sessions by date range
  Future<List<WorkoutSession>> getSessionsByDateRange(
      DateTime start, DateTime end);

  /// Get recent sessions (last N sessions)
  Future<List<WorkoutSession>> getRecentSessions({int limit = 10});

  /// Save a workout session
  Future<void> saveSession(WorkoutSession session);

  /// Update a workout session
  Future<void> updateSession(WorkoutSession session);

  /// Delete a workout session
  Future<void> deleteSession(String sessionId);

  /// Get session by ID
  Future<WorkoutSession?> getSessionById(String sessionId);

  /// Get completed sessions count
  Future<int> getCompletedSessionsCount();

  /// Get sessions for a specific date
  Future<List<WorkoutSession>> getSessionsForDate(DateTime date);
}
