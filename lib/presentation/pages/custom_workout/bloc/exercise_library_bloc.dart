import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../domain/usecases/get_workouts_by_category.dart';

import '../../../../data/data/default_workouts.dart';
import 'exercise_library_event.dart';
import 'exercise_library_state.dart';

class ExerciseLibraryBloc
    extends Bloc<ExerciseLibraryEvent, ExerciseLibraryState> {
  final GetWorkoutsByCategory getWorkoutsByCategory;

  ExerciseLibraryBloc({
    required this.getWorkoutsByCategory,
  }) : super(ExerciseLibraryInitial()) {
    on<LoadExercises>(_onLoadExercises);
  }

  Future<void> _onLoadExercises(
    LoadExercises event,
    Emitter<ExerciseLibraryState> emit,
  ) async {
    try {
      emit(ExerciseLibraryLoading());

      // Get all exercises from default workouts
      final exercises = DefaultWorkouts.getDefaultExercises();

      emit(ExerciseLibraryLoaded(exercises: exercises));
    } catch (e) {
      emit(ExerciseLibraryError(
          'Fehler beim Laden der Übungen: ${e.toString()}'));
    }
  }
}
