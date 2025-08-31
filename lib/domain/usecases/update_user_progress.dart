import '../entities/workout_session.dart';
import '../repositories/progress_repository.dart';

class UpdateUserProgress {
  final ProgressRepository repository;

  UpdateUserProgress(this.repository);

  Future<void> call(WorkoutSession completedSession) async {
    return await repository.updateUserProgress(completedSession);
  }
}
