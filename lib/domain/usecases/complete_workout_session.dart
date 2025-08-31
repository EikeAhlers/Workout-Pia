import '../entities/workout_session.dart';
import '../entities/user_profile.dart';
import '../entities/exercise.dart';
import '../repositories/workout_repository.dart';
import '../repositories/progress_repository.dart';
import '../../core/services/muscle_tracking_service.dart';

class CompleteWorkoutSession {
  final WorkoutRepository workoutRepository;
  final ProgressRepository progressRepository;
  final MuscleTrackingService muscleTrackingService;

  CompleteWorkoutSession(
    this.workoutRepository,
    this.progressRepository,
    this.muscleTrackingService,
  );

  Future<void> call(WorkoutSession session) async {
    // Mark session as completed
    final completedSession = session.copyWith(
      completed: true,
      endTime: DateTime.now(),
    );

    // Save the completed session
    await workoutRepository.saveWorkoutSession(completedSession);

    // Update user progress
    await progressRepository.updateUserProgress(completedSession);

    // After saving, recalculate all muscle states with the complete, updated history.
    // NOTE: This assumes the repositories can provide the required data.
    // These methods might need to be implemented in the repository layer.
    final UserProfile userProfile = await progressRepository.getUserProfile(); 
    final List<WorkoutSession> workoutHistory = await workoutRepository.getAllWorkoutSessions();
    final List<Exercise> allExercises = await workoutRepository.getAllExercises();

    await muscleTrackingService.recalculateAllMuscleStates(
      userProfile: userProfile,
      workoutHistory: workoutHistory,
      allExercises: allExercises,
    );
  }
}
