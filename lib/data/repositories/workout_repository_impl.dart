import 'dart:math';
import '../../domain/entities/workout.dart';
import '../../domain/entities/workout_session.dart';
import '../../domain/entities/workout_category.dart';
import '../../domain/entities/exercise_progress.dart';
import '../../domain/entities/exercise.dart';
import '../../domain/repositories/workout_repository.dart';
import '../datasources/local_storage_datasource.dart';
import '../data/exercise_library.dart';

class WorkoutRepositoryImpl implements WorkoutRepository {
  final LocalStorageDataSource localDataSource;

  WorkoutRepositoryImpl({required this.localDataSource});

  @override
  Future<List<Workout>> getWorkoutsByCategory(WorkoutCategory category) async {
    try {
      final allWorkouts = await localDataSource.getAllWorkouts();

      if (allWorkouts.isEmpty) {
        await initializeDefaultWorkouts();
        final newWorkouts = await localDataSource.getAllWorkouts();
        return newWorkouts.where((w) => w.category == category).toList();
      }

      return allWorkouts.where((w) => w.category == category).toList();
    } catch (e) {
      throw WorkoutRepositoryException(
          'Failed to get workouts by category: $e');
    }
  }

  @override
  Future<Workout?> getWorkoutById(String id) async {
    try {
      return await localDataSource.getWorkout(id);
    } catch (e) {
      throw WorkoutRepositoryException('Failed to get workout by id: $e');
    }
  }

  @override
  Future<Workout> getRandomWorkout() async {
    try {
      final allWorkouts = await localDataSource.getAllWorkouts();

      if (allWorkouts.isEmpty) {
        await initializeDefaultWorkouts();
        final newWorkouts = await localDataSource.getAllWorkouts();
        return newWorkouts[Random().nextInt(newWorkouts.length)];
      }

      return allWorkouts[Random().nextInt(allWorkouts.length)];
    } catch (e) {
      throw WorkoutRepositoryException('Failed to get random workout: $e');
    }
  }

  @override
  Future<WorkoutSession> startWorkoutSession(String workoutId) async {
    try {
      final workout = await localDataSource.getWorkout(workoutId);
      if (workout == null) {
        throw WorkoutRepositoryException('Workout not found: $workoutId');
      }

      final sessionId = 'session_${DateTime.now().millisecondsSinceEpoch}';
      final exerciseProgress = workout.exercises
          .map((exercise) => ExerciseProgress(
                exerciseId: exercise.id,
                completed: false,
                secondsCompleted: 0,
                startTime: DateTime.now(),
              ))
          .toList();

      final session = WorkoutSession(
        id: sessionId,
        workoutId: workoutId,
        startTime: DateTime.now(),
        completed: false,
        caloriesBurned: 0,
        exerciseProgress: exerciseProgress,
      );

      await localDataSource.saveWorkoutSession(session);
      return session;
    } catch (e) {
      throw WorkoutRepositoryException('Failed to start workout session: $e');
    }
  }

  @override
  Future<void> saveWorkoutSession(WorkoutSession session) async {
    try {
      await localDataSource.saveWorkoutSession(session);
    } catch (e) {
      throw WorkoutRepositoryException('Failed to save workout session: $e');
    }
  }

  @override
  Future<WorkoutSession?> getWorkoutSession(String sessionId) async {
    try {
      return await localDataSource.getWorkoutSession(sessionId);
    } catch (e) {
      throw WorkoutRepositoryException('Failed to get workout session: $e');
    }
  }

  @override
  Future<List<WorkoutSession>> getAllWorkoutSessions() async {
    try {
      return await localDataSource.getAllWorkoutSessions();
    } catch (e) {
      throw WorkoutRepositoryException(
          'Failed to get all workout sessions: $e');
    }
  }

  @override
  Future<void> initializeDefaultWorkouts() async {
    try {
      // Check if workouts already exist
      final existingWorkouts = await localDataSource.getAllWorkouts();
      if (existingWorkouts.isNotEmpty) {
        print('Default workouts already initialized');
        return;
      }

      print('Initializing default workouts and exercises...');

      // Get default exercises from the new library
      final defaultExercises = ExerciseLibrary.getAllExercises();

      // Create some default workouts
      final defaultWorkouts = _createDefaultWorkouts(defaultExercises);

      // Save all default exercises
      for (final exercise in defaultExercises) {
        await localDataSource.saveExercise(exercise);
      }

      // Save all default workouts
      for (final workout in defaultWorkouts) {
        await localDataSource.saveWorkout(workout);
      }

      print(
          'Initialized with ${defaultExercises.length} exercises and ${defaultWorkouts.length} workouts');
    } catch (e) {
      print('Error initializing: $e');
      throw WorkoutRepositoryException(
          'Failed to initialize empty database: $e');
    }
  }

  @override
  Future<void> saveCustomWorkout(Workout workout) async {
    try {
      await localDataSource.saveWorkout(workout);
    } catch (e) {
      throw WorkoutRepositoryException('Failed to save custom workout: $e');
    }
  }

  @override
  Future<List<Workout>> getCustomWorkouts() async {
    try {
      final allWorkouts = await localDataSource.getAllWorkouts();
      return allWorkouts.where((w) => w.id.startsWith('custom_')).toList();
    } catch (e) {
      throw WorkoutRepositoryException('Failed to get custom workouts: $e');
    }
  }

  @override
  Future<void> deleteCustomWorkout(String workoutId) async {
    try {
      await localDataSource.deleteWorkout(workoutId);
    } catch (e) {
      throw WorkoutRepositoryException('Failed to delete custom workout: $e');
    }
  }

  @override
  Future<void> clearAllExercises() async {
    try {
      await localDataSource.clearAllExercises();
    } catch (e) {
      throw WorkoutRepositoryException('Failed to clear all exercises: $e');
    }
  }

  @override
  Future<void> saveExercise(Exercise exercise) async {
    try {
      await localDataSource.saveExercise(exercise);
    } catch (e) {
      throw WorkoutRepositoryException('Failed to save exercise: $e');
    }
  }

  @override
  Future<List<Exercise>> getAllExercises() async {
    try {
      return await localDataSource.getAllExercises();
    } catch (e) {
      throw WorkoutRepositoryException('Failed to get all exercises: $e');
    }
  }

  @override
  Future<List<Workout>> getAllWorkouts() async {
    try {
      return await localDataSource.getAllWorkouts();
    } catch (e) {
      throw WorkoutRepositoryException('Failed to get all workouts: $e');
    }
  }

  List<Workout> _createDefaultWorkouts(List<Exercise> exercises) {
    return [
      // Quick 7-Minute Workout
      Workout(
        id: 'quick_7min',
        name: '7-Minuten Express',
        category: WorkoutCategory.fullBody,
        exercises: [
          exercises.firstWhere((e) => e.id == 'jumping_jacks'),
          exercises.firstWhere((e) => e.id == 'squats'),
          exercises.firstWhere((e) => e.id == 'pushups'),
          exercises.firstWhere((e) => e.id == 'plank'),
          exercises.firstWhere((e) => e.id == 'lunges'),
          exercises.firstWhere((e) => e.id == 'crunches'),
          exercises.firstWhere((e) => e.id == 'burpees'),
        ],
        totalDurationMinutes: 7,
        description: 'Schnelles Ganzkörper-Workout für jeden Tag',
      ),

      // Upper Body Focus
      Workout(
        id: 'upper_body_focus',
        name: 'Oberkörper Power',
        category: WorkoutCategory.fullBody,
        exercises: [
          exercises.firstWhere((e) => e.id == 'pushups'),
          exercises.firstWhere((e) => e.id == 'pike_pushups'),
          exercises.firstWhere((e) => e.id == 'tricep_dips'),
          exercises.firstWhere((e) => e.id == 'plank'),
          exercises.firstWhere((e) => e.id == 'mountain_climbers'),
        ],
        totalDurationMinutes: 10,
        description: 'Intensives Training für Arme, Schultern und Brust',
      ),

      // Lower Body Focus
      Workout(
        id: 'lower_body_focus',
        name: 'Bein-Power',
        category: WorkoutCategory.legs,
        exercises: [
          exercises.firstWhere((e) => e.id == 'squats'),
          exercises.firstWhere((e) => e.id == 'lunges'),
          exercises.firstWhere((e) => e.id == 'glute_bridges'),
          exercises.firstWhere((e) => e.id == 'calf_raises'),
          exercises.firstWhere((e) => e.id == 'star_jumps'),
        ],
        totalDurationMinutes: 8,
        description: 'Kraftvolles Training für Beine und Gesäß',
      ),

      // Core Focus
      Workout(
        id: 'core_focus',
        name: 'Core Crusher',
        category: WorkoutCategory.abs,
        exercises: [
          exercises.firstWhere((e) => e.id == 'plank'),
          exercises.firstWhere((e) => e.id == 'crunches'),
          exercises.firstWhere((e) => e.id == 'bicycle_crunches'),
          exercises.firstWhere((e) => e.id == 'mountain_climbers'),
        ],
        totalDurationMinutes: 6,
        description: 'Intensives Core-Training für eine starke Körpermitte',
      ),

      // Cardio Blast
      Workout(
        id: 'cardio_blast',
        name: 'Cardio Blast',
        category: WorkoutCategory.fullBody,
        exercises: [
          exercises.firstWhere((e) => e.id == 'jumping_jacks'),
          exercises.firstWhere((e) => e.id == 'high_knees'),
          exercises.firstWhere((e) => e.id == 'butt_kicks'),
          exercises.firstWhere((e) => e.id == 'burpees'),
          exercises.firstWhere((e) => e.id == 'star_jumps'),
        ],
        totalDurationMinutes: 12,
        description:
            'Hochintensives Cardio-Training für maximale Fettverbrennung',
      ),
    ];
  }
}

class WorkoutRepositoryException implements Exception {
  final String message;

  const WorkoutRepositoryException(this.message);

  @override
  String toString() => 'WorkoutRepositoryException: $message';
}
