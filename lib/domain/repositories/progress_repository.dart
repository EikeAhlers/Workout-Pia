import '../entities/user_progress.dart';
import '../entities/workout_session.dart';

abstract class ProgressRepository {
  Future<UserProgress> getUserProgress();
  Future<void> updateUserProgress(WorkoutSession completedSession);
  Future<void> resetProgress();
  Future<String> exportProgressData();
  Future<void> importProgressData(String data);
  Future<void> adjustStreak(DateTime startDate, int streakDays);
}
