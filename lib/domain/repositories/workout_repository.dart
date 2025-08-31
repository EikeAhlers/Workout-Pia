import '../entities/workout.dart';
import '../entities/workout_session.dart';
import '../entities/workout_category.dart';
import '../entities/exercise.dart';

abstract class WorkoutRepository {
  Future<List<Workout>> getWorkoutsByCategory(WorkoutCategory category);
  Future<Workout?> getWorkoutById(String id);
  Future<Workout> getRandomWorkout();
  Future<List<Workout>> getAllWorkouts();
  Future<WorkoutSession> startWorkoutSession(String workoutId);
  Future<void> saveWorkoutSession(WorkoutSession session);
  Future<WorkoutSession?> getWorkoutSession(String sessionId);
  Future<List<WorkoutSession>> getAllWorkoutSessions();
  Future<void> initializeDefaultWorkouts();
  Future<void> saveCustomWorkout(Workout workout);
  Future<List<Workout>> getCustomWorkouts();
  Future<void> deleteCustomWorkout(String workoutId);
  Future<void> clearAllExercises();
  Future<void> saveExercise(Exercise exercise);
  Future<List<Exercise>> getAllExercises();
}
