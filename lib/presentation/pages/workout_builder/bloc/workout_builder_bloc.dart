import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../domain/entities/exercise.dart';

import '../../../../domain/repositories/workout_repository.dart';
import '../../../../core/services/muscle_tracking_service.dart';
import '../../../../data/data/exercise_library.dart';
import '../../../../data/data/muscle_exercise_mappings.dart';
import 'workout_builder_event.dart';
import 'workout_builder_state.dart';

class WorkoutBuilderBloc
    extends Bloc<WorkoutBuilderEvent, WorkoutBuilderState> {
  final WorkoutRepository workoutRepository;
  final MuscleTrackingService muscleTrackingService;

  WorkoutBuilderBloc({
    required this.workoutRepository,
    required this.muscleTrackingService,
  }) : super(WorkoutBuilderInitial()) {
    on<LoadExerciseLibrary>(_onLoadExerciseLibrary);
    on<LoadExistingWorkout>(_onLoadExistingWorkout);
    on<ToggleExercise>(_onToggleExercise);
    on<RemoveExercise>(_onRemoveExercise);
    on<ReorderExercises>(_onReorderExercises);
    on<SaveWorkout>(_onSaveWorkout);
  }

  Future<void> _onLoadExerciseLibrary(
    LoadExerciseLibrary event,
    Emitter<WorkoutBuilderState> emit,
  ) async {
    try {
      emit(WorkoutBuilderLoading());

      // Load exercises from library
      final exercises = ExerciseLibrary.getAllExercises();

      // Load muscle data
      final muscleGroups = MuscleExerciseMappings.getAllMuscleGroups();
      final exerciseMappings = MuscleExerciseMappings.getExerciseMappings();

      emit(WorkoutBuilderLoaded(
        exercises: exercises,
        selectedExercises: [],
        muscleGroups: muscleGroups,
        exerciseMappings: exerciseMappings,
      ));
    } catch (e) {
      emit(WorkoutBuilderError('Fehler beim Laden der Übungen: $e'));
    }
  }

  Future<void> _onLoadExistingWorkout(
    LoadExistingWorkout event,
    Emitter<WorkoutBuilderState> emit,
  ) async {
    try {
      emit(WorkoutBuilderLoading());

      // Load exercises from library
      final exercises = ExerciseLibrary.getAllExercises();

      // Load muscle data
      final muscleGroups = MuscleExerciseMappings.getAllMuscleGroups();
      final exerciseMappings = MuscleExerciseMappings.getAllExerciseMappings();

      emit(WorkoutBuilderLoaded(
        exercises: exercises,
        selectedExercises: List.from(event.workout.exercises),
        muscleGroups: muscleGroups,
        exerciseMappings: exerciseMappings,
      ));
    } catch (e) {
      emit(WorkoutBuilderError('Fehler beim Laden des Workouts: $e'));
    }
  }

  void _onToggleExercise(
    ToggleExercise event,
    Emitter<WorkoutBuilderState> emit,
  ) {
    if (state is WorkoutBuilderLoaded) {
      final currentState = state as WorkoutBuilderLoaded;
      final selectedExercises =
          List<Exercise>.from(currentState.selectedExercises);

      if (selectedExercises.any((e) => e.id == event.exercise.id)) {
        selectedExercises.removeWhere((e) => e.id == event.exercise.id);
      } else {
        selectedExercises.add(event.exercise);
      }

      emit(currentState.copyWith(selectedExercises: selectedExercises));
    }
  }

  void _onRemoveExercise(
    RemoveExercise event,
    Emitter<WorkoutBuilderState> emit,
  ) {
    if (state is WorkoutBuilderLoaded) {
      final currentState = state as WorkoutBuilderLoaded;
      final selectedExercises =
          List<Exercise>.from(currentState.selectedExercises);
      selectedExercises.removeWhere((e) => e.id == event.exercise.id);

      emit(currentState.copyWith(selectedExercises: selectedExercises));
    }
  }

  void _onReorderExercises(
    ReorderExercises event,
    Emitter<WorkoutBuilderState> emit,
  ) {
    if (state is WorkoutBuilderLoaded) {
      final currentState = state as WorkoutBuilderLoaded;
      final selectedExercises =
          List<Exercise>.from(currentState.selectedExercises);

      if (event.oldIndex < selectedExercises.length &&
          event.newIndex <= selectedExercises.length) {
        final exercise = selectedExercises.removeAt(event.oldIndex);
        final insertIndex = event.newIndex > event.oldIndex
            ? event.newIndex - 1
            : event.newIndex;
        selectedExercises.insert(insertIndex, exercise);

        emit(currentState.copyWith(selectedExercises: selectedExercises));
      }
    }
  }

  Future<void> _onSaveWorkout(
    SaveWorkout event,
    Emitter<WorkoutBuilderState> emit,
  ) async {
    try {
      if (state is WorkoutBuilderLoaded) {
        emit(WorkoutBuilderSaving());

        await workoutRepository.saveCustomWorkout(event.workout);

        emit(WorkoutSaved(event.workout));
      }
    } catch (e) {
      emit(WorkoutBuilderError('Fehler beim Speichern: $e'));
    }
  }
}
