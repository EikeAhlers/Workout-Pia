import '../../domain/entities/workout_session.dart';
import '../../domain/repositories/workout_session_repository.dart';
import '../datasources/local_storage_datasource.dart';

class WorkoutSessionRepositoryImpl implements WorkoutSessionRepository {
  final LocalStorageDataSource _localDataSource;
  static const String _sessionsKey = 'workout_sessions';

  WorkoutSessionRepositoryImpl(this._localDataSource);

  @override
  Future<List<WorkoutSession>> getAllSessions() async {
    try {
      final sessionsData = await _localDataSource.getList(_sessionsKey);
      return sessionsData
          .map((data) =>
              WorkoutSession.fromJson(Map<String, dynamic>.from(data as Map)))
          .toList()
        ..sort(
            (a, b) => b.startTime.compareTo(a.startTime)); // Most recent first
    } catch (e) {
      return [];
    }
  }

  @override
  Future<List<WorkoutSession>> getSessionsByDateRange(
      DateTime start, DateTime end) async {
    final allSessions = await getAllSessions();
    return allSessions.where((session) {
      return session.startTime
              .isAfter(start.subtract(const Duration(days: 1))) &&
          session.startTime.isBefore(end.add(const Duration(days: 1)));
    }).toList();
  }

  @override
  Future<List<WorkoutSession>> getRecentSessions({int limit = 10}) async {
    final allSessions = await getAllSessions();
    return allSessions.take(limit).toList();
  }

  @override
  Future<void> saveSession(WorkoutSession session) async {
    final sessions = await getAllSessions();
    sessions.add(session);
    await _saveSessions(sessions);
  }

  @override
  Future<void> updateSession(WorkoutSession session) async {
    final sessions = await getAllSessions();
    final index = sessions.indexWhere((s) => s.id == session.id);

    if (index != -1) {
      sessions[index] = session;
      await _saveSessions(sessions);
    }
  }

  @override
  Future<void> deleteSession(String sessionId) async {
    final sessions = await getAllSessions();
    sessions.removeWhere((s) => s.id == sessionId);
    await _saveSessions(sessions);
  }

  @override
  Future<WorkoutSession?> getSessionById(String sessionId) async {
    final sessions = await getAllSessions();
    try {
      return sessions.firstWhere((s) => s.id == sessionId);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<int> getCompletedSessionsCount() async {
    final sessions = await getAllSessions();
    return sessions.where((s) => s.completed).length;
  }

  @override
  Future<List<WorkoutSession>> getSessionsForDate(DateTime date) async {
    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    return await getSessionsByDateRange(startOfDay, endOfDay);
  }

  /// Save sessions to local storage
  Future<void> _saveSessions(List<WorkoutSession> sessions) async {
    await _localDataSource.saveList(
      _sessionsKey,
      sessions.map((s) => s.toJson()).toList(),
    );
  }
}
