import '../entities/workout.dart';
import '../repositories/workout_repository.dart';

class GetRandomWorkout {
  final WorkoutRepository repository;

  GetRandomWorkout(this.repository);

  Future<Workout> call() async {
    return await repository.getRandomWorkout();
  }
}
