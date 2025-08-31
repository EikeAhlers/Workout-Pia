import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/services/settings_service.dart';
import '../../../../domain/usecases/start_workout_session.dart';
import '../../../../domain/usecases/complete_workout_session.dart';
import '../../../../domain/entities/exercise_progress.dart';
import 'workout_session_event.dart';
import 'workout_session_state.dart';

class WorkoutSessionBloc
    extends Bloc<WorkoutSessionEvent, WorkoutSessionState> {
  final StartWorkoutSession startWorkoutSession;
  final CompleteWorkoutSession completeWorkoutSession;
  final SettingsService settingsService;

  Timer? _timer;
  int _currentExerciseIndex = 0;
  WorkoutPhase _currentPhase = WorkoutPhase.exercise;
  int _remainingSeconds = 0;
  int _totalElapsedSeconds = 0;

  WorkoutSessionBloc({
    required this.startWorkoutSession,
    required this.completeWorkoutSession,
    required this.settingsService,
  }) : super(WorkoutSessionInitial()) {
    on<StartWorkoutSessionEvent>(_onStartWorkoutSession);
    on<PauseWorkout>(_onPauseWorkout);
    on<ResumeWorkout>(_onResumeWorkout);
    on<NextExercise>(_onNextExercise);
    on<PreviousExercise>(_onPreviousExercise);
    on<CompleteExercise>(_onCompleteExercise);
    on<CompleteWorkout>(_onCompleteWorkout);
    on<ExitWorkout>(_onExitWorkout);
    on<UpdateTimer>(_onUpdateTimer);
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }

  Future<void> _onStartWorkoutSession(
    StartWorkoutSessionEvent event,
    Emitter<WorkoutSessionState> emit,
  ) async {
    try {
      emit(WorkoutSessionLoading());

      final session = await startWorkoutSession(event.workout.id);

      _currentExerciseIndex = 0;
      _currentPhase = WorkoutPhase.exercise;
      _remainingSeconds = settingsService.exerciseDuration;
      _totalElapsedSeconds = 0;

      // Calculate total workout duration using settings
      final exerciseDuration = settingsService.exerciseDuration;
      final restDuration = settingsService.restDuration;
      final totalWorkoutSeconds =
          (event.workout.exercises.length * exerciseDuration) +
              ((event.workout.exercises.length - 1) *
                  restDuration); // No rest after last exercise

      emit(WorkoutSessionActive(
        workout: event.workout,
        session: session,
        currentExerciseIndex: _currentExerciseIndex,
        currentExercise: event.workout.exercises[_currentExerciseIndex],
        phase: _currentPhase,
        status: WorkoutStatus.running,
        remainingSeconds: _remainingSeconds,
        totalElapsedSeconds: _totalElapsedSeconds,
        progress: 0.0,
        totalWorkoutSeconds: totalWorkoutSeconds,
      ));

      _startTimer();
    } catch (e) {
      emit(WorkoutSessionError('Failed to start workout: ${e.toString()}'));
    }
  }

  void _onPauseWorkout(
    PauseWorkout event,
    Emitter<WorkoutSessionState> emit,
  ) {
    if (state is WorkoutSessionActive) {
      final currentState = state as WorkoutSessionActive;
      _timer?.cancel();
      emit(currentState.copyWith(status: WorkoutStatus.paused));
    }
  }

  void _onResumeWorkout(
    ResumeWorkout event,
    Emitter<WorkoutSessionState> emit,
  ) {
    if (state is WorkoutSessionActive) {
      final currentState = state as WorkoutSessionActive;
      emit(currentState.copyWith(status: WorkoutStatus.running));
      _startTimer();
    }
  }

  void _onNextExercise(
    NextExercise event,
    Emitter<WorkoutSessionState> emit,
  ) {
    if (state is WorkoutSessionActive) {
      final currentState = state as WorkoutSessionActive;
      _timer?.cancel();

      // Add skipped time to total elapsed time
      if (_currentPhase == WorkoutPhase.exercise) {
        _totalElapsedSeconds += _remainingSeconds; // Add skipped exercise time

        // Check if this is the last exercise - if so, complete workout
        if (_currentExerciseIndex >=
            currentState.workout.exercises.length - 1) {
          add(CompleteWorkout());
          return;
        }

        // Move to rest phase (only if not the last exercise)
        _currentPhase = WorkoutPhase.rest;
        _remainingSeconds = settingsService.restDuration;
      } else {
        _totalElapsedSeconds += _remainingSeconds; // Add skipped rest time
        // Move to next exercise
        if (_currentExerciseIndex < currentState.workout.exercises.length - 1) {
          _currentExerciseIndex++;
          _currentPhase = WorkoutPhase.exercise;
          _remainingSeconds = settingsService.exerciseDuration;
        } else {
          // Workout completed
          add(CompleteWorkout());
          return;
        }
      }

      final progress = _totalElapsedSeconds / currentState.totalWorkoutSeconds;

      emit(currentState.copyWith(
        currentExerciseIndex: _currentExerciseIndex,
        currentExercise: currentState.workout.exercises[_currentExerciseIndex],
        phase: _currentPhase,
        remainingSeconds: _remainingSeconds,
        totalElapsedSeconds: _totalElapsedSeconds,
        progress: progress.clamp(0.0, 1.0),
      ));

      _startTimer();
    }
  }

  void _onPreviousExercise(
    PreviousExercise event,
    Emitter<WorkoutSessionState> emit,
  ) {
    if (state is WorkoutSessionActive) {
      final currentState = state as WorkoutSessionActive;
      _timer?.cancel();

      if (_currentPhase == WorkoutPhase.rest) {
        // Move back to exercise phase
        _currentPhase = WorkoutPhase.exercise;
        _remainingSeconds = settingsService.exerciseDuration;
      } else if (_currentExerciseIndex > 0) {
        // Move to previous exercise
        _currentExerciseIndex--;
        _currentPhase = WorkoutPhase.exercise;
        _remainingSeconds = settingsService.exerciseDuration;
      }

      final progress = (_currentExerciseIndex +
              (_currentPhase == WorkoutPhase.rest ? 0.5 : 0)) /
          currentState.workout.exercises.length;

      emit(currentState.copyWith(
        currentExerciseIndex: _currentExerciseIndex,
        currentExercise: currentState.workout.exercises[_currentExerciseIndex],
        phase: _currentPhase,
        remainingSeconds: _remainingSeconds,
        progress: progress,
      ));

      _startTimer();
    }
  }

  void _onCompleteExercise(
    CompleteExercise event,
    Emitter<WorkoutSessionState> emit,
  ) {
    add(NextExercise());
  }

  Future<void> _onCompleteWorkout(
    CompleteWorkout event,
    Emitter<WorkoutSessionState> emit,
  ) async {
    if (state is WorkoutSessionActive) {
      final currentState = state as WorkoutSessionActive;
      _timer?.cancel();

      try {
        // No calorie calculation needed

        // Update session with completion data
        // Create exercise progress based on actual completion status
        final List<ExerciseProgress> exerciseProgressList = [];

        // For each exercise in the workout, create progress based on whether it was completed
        for (int i = 0; i < currentState.workout.exercises.length; i++) {
          final exercise = currentState.workout.exercises[i];

          // Check if this exercise was completed (current or previous exercise)
          final bool isCompleted = i <= _currentExerciseIndex;
          final int secondsCompleted =
              isCompleted ? exercise.durationSeconds : 0;

          exerciseProgressList.add(ExerciseProgress(
            exerciseId: exercise.id,
            completed: isCompleted,
            secondsCompleted: secondsCompleted,
            startTime: currentState.session.startTime,
            endTime: DateTime.now(),
          ));
        }

        final completedSession = currentState.session.copyWith(
          completed: true,
          endTime: DateTime.now(),
          caloriesBurned: 0,
          exerciseProgress: exerciseProgressList,
        );

        await completeWorkoutSession(completedSession);

        emit(WorkoutSessionCompleted(
          workout: currentState.workout,
          session: completedSession,
          totalCaloriesBurned: 0, // Removed calorie functionality
          totalDuration: completedSession.duration,
        ));
      } catch (e) {
        emit(
            WorkoutSessionError('Failed to complete workout: ${e.toString()}'));
      }
    }
  }

  void _onExitWorkout(
    ExitWorkout event,
    Emitter<WorkoutSessionState> emit,
  ) {
    _timer?.cancel();
    emit(WorkoutSessionInitial());
  }

  void _onUpdateTimer(
    UpdateTimer event,
    Emitter<WorkoutSessionState> emit,
  ) {
    if (state is WorkoutSessionActive) {
      final currentState = state as WorkoutSessionActive;
      final progress = _totalElapsedSeconds / currentState.totalWorkoutSeconds;

      emit(currentState.copyWith(
        remainingSeconds: event.remainingSeconds,
        totalElapsedSeconds: _totalElapsedSeconds,
        progress: progress.clamp(0.0, 1.0),
      ));
    }
  }

  void _startTimer() {
    _timer?.cancel(); // Cancel any existing timer
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (state is WorkoutSessionActive) {
        final currentState = state as WorkoutSessionActive;
        if (currentState.status != WorkoutStatus.running) {
          timer.cancel();
          return;
        }
      }

      _remainingSeconds--;
      _totalElapsedSeconds++;

      add(UpdateTimer(_remainingSeconds));

      if (_remainingSeconds <= 0) {
        timer.cancel();
        add(NextExercise());
      }
    });
  }
}
