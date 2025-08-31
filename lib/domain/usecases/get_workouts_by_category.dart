import '../entities/workout.dart';
import '../entities/workout_category.dart';
import '../repositories/workout_repository.dart';

class GetWorkoutsByCategory {
  final WorkoutRepository repository;

  GetWorkoutsByCategory(this.repository);

  Future<List<Workout>> call(WorkoutCategory category) async {
    return await repository.getWorkoutsByCategory(category);
  }
}
