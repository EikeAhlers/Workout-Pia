import 'package:hive/hive.dart';
import '../../domain/entities/exercise.dart';
import '../../domain/entities/workout.dart';
import '../../domain/entities/workout_session.dart';
import '../../domain/entities/user_progress.dart';

abstract class LocalStorageDataSource {
  Future<void> saveExercise(Exercise exercise);
  Future<void> saveWorkout(Workout workout);
  Future<void> saveWorkoutSession(WorkoutSession session);
  Future<void> saveUserProgress(UserProgress progress);

  Future<Exercise?> getExercise(String id);
  Future<List<Exercise>> getAllExercises();
  Future<Workout?> getWorkout(String id);
  Future<List<Workout>> getAllWorkouts();
  Future<WorkoutSession?> getWorkoutSession(String id);
  Future<List<WorkoutSession>> getAllWorkoutSessions();
  Future<UserProgress?> getUserProgress();

  Future<void> deleteExercise(String id);
  Future<void> deleteWorkout(String id);
  Future<void> deleteWorkoutSession(String id);
  Future<void> clearAllData();
  Future<void> clearAllExercises();

  // Generic methods for other data types
  Future<List<dynamic>> getList(String key);
  Future<void> saveList(String key, List<dynamic> data);
  Future<void> delete(String key);
}

class LocalStorageDataSourceImpl implements LocalStorageDataSource {
  static const String _exercisesBox = 'exercises';
  static const String _workoutsBox = 'workouts';
  static const String _sessionsBox = 'sessions';
  static const String _progressBox = 'progress';
  static const String _progressKey = 'user_progress';

  Box<dynamic> get _exercises => Hive.box(_exercisesBox);
  Box<dynamic> get _workouts => Hive.box(_workoutsBox);
  Box<dynamic> get _sessions => Hive.box(_sessionsBox);
  Box<dynamic> get _progress => Hive.box(_progressBox);

  @override
  Future<void> saveExercise(Exercise exercise) async {
    try {
      await _exercises.put(exercise.id, exercise.toJson());
    } catch (e) {
      throw StorageException('Failed to save exercise: $e');
    }
  }

  @override
  Future<void> saveWorkout(Workout workout) async {
    try {
      await _workouts.put(workout.id, workout.toJson());
    } catch (e) {
      throw StorageException('Failed to save workout: $e');
    }
  }

  @override
  Future<void> saveWorkoutSession(WorkoutSession session) async {
    try {
      await _sessions.put(session.id, session.toJson());
    } catch (e) {
      throw StorageException('Failed to save workout session: $e');
    }
  }

  @override
  Future<void> saveUserProgress(UserProgress progress) async {
    try {
      await _progress.put(_progressKey, progress.toJson());
    } catch (e) {
      throw StorageException('Failed to save user progress: $e');
    }
  }

  @override
  Future<Exercise?> getExercise(String id) async {
    try {
      final data = _exercises.get(id);
      if (data == null) return null;
      return Exercise.fromJson(Map<String, dynamic>.from(data as Map));
    } catch (e) {
      throw StorageException('Failed to get exercise: $e');
    }
  }

  @override
  Future<List<Exercise>> getAllExercises() async {
    try {
      final exercises = <Exercise>[];
      for (final key in _exercises.keys) {
        try {
          final data = _exercises.get(key);
          if (data != null) {
            exercises
                .add(Exercise.fromJson(Map<String, dynamic>.from(data as Map)));
          }
        } catch (e) {
          print('Error parsing exercise $key: $e');
          // Skip corrupted exercise data
          continue;
        }
      }
      return exercises;
    } catch (e) {
      print('Error getting all exercises: $e');
      return []; // Return empty list instead of throwing
    }
  }

  @override
  Future<Workout?> getWorkout(String id) async {
    try {
      final data = _workouts.get(id);
      if (data == null) return null;
      return Workout.fromJson(Map<String, dynamic>.from(data as Map));
    } catch (e) {
      throw StorageException('Failed to get workout: $e');
    }
  }

  @override
  Future<List<Workout>> getAllWorkouts() async {
    try {
      final workouts = <Workout>[];
      for (final key in _workouts.keys) {
        try {
          final data = _workouts.get(key);
          if (data != null) {
            workouts
                .add(Workout.fromJson(Map<String, dynamic>.from(data as Map)));
          }
        } catch (e) {
          print('Error parsing workout $key: $e');
          // Skip corrupted workout data
          continue;
        }
      }
      return workouts;
    } catch (e) {
      print('Error getting all workouts: $e');
      return []; // Return empty list instead of throwing
    }
  }

  @override
  Future<WorkoutSession?> getWorkoutSession(String id) async {
    try {
      final data = _sessions.get(id);
      if (data == null) return null;
      return WorkoutSession.fromJson(Map<String, dynamic>.from(data as Map));
    } catch (e) {
      throw StorageException('Failed to get workout session: $e');
    }
  }

  @override
  Future<List<WorkoutSession>> getAllWorkoutSessions() async {
    try {
      final sessions = <WorkoutSession>[];
      for (final key in _sessions.keys) {
        final data = _sessions.get(key);
        if (data != null) {
          sessions.add(
              WorkoutSession.fromJson(Map<String, dynamic>.from(data as Map)));
        }
      }
      // Sort by start time, most recent first
      sessions.sort((a, b) => b.startTime.compareTo(a.startTime));
      return sessions;
    } catch (e) {
      throw StorageException('Failed to get all workout sessions: $e');
    }
  }

  @override
  Future<UserProgress?> getUserProgress() async {
    try {
      final data = _progress.get(_progressKey);
      if (data == null) return null;
      return UserProgress.fromJson(Map<String, dynamic>.from(data as Map));
    } catch (e) {
      print('Storage error getting user progress: $e');
      // Clear corrupted data and return null
      try {
        await _progress.delete(_progressKey);
      } catch (deleteError) {
        print('Error deleting corrupted progress data: $deleteError');
      }
      return null;
    }
  }

  @override
  Future<void> deleteExercise(String id) async {
    try {
      await _exercises.delete(id);
    } catch (e) {
      throw StorageException('Failed to delete exercise: $e');
    }
  }

  @override
  Future<void> clearAllExercises() async {
    try {
      await _exercises.clear();
    } catch (e) {
      throw StorageException('Failed to clear exercises: $e');
    }
  }

  @override
  Future<void> deleteWorkout(String id) async {
    try {
      await _workouts.delete(id);
    } catch (e) {
      throw StorageException('Failed to delete workout: $e');
    }
  }

  @override
  Future<void> deleteWorkoutSession(String id) async {
    try {
      await _sessions.delete(id);
    } catch (e) {
      throw StorageException('Failed to delete workout session: $e');
    }
  }

  @override
  Future<void> clearAllData() async {
    try {
      await _exercises.clear();
      await _workouts.clear();
      await _sessions.clear();
      await _progress.clear();
    } catch (e) {
      throw StorageException('Failed to clear all data: $e');
    }
  }

  @override
  Future<List<dynamic>> getList(String key) async {
    try {
      final data = _progress.get(key);
      if (data == null) return [];
      // Convert List<dynamic> to List<Map<String, dynamic>> for proper type handling
      final listData = data as List;
      return listData
          .map((item) => item is Map ? Map<String, dynamic>.from(item) : item)
          .toList();
    } catch (e) {
      return [];
    }
  }

  @override
  Future<void> saveList(String key, List<dynamic> data) async {
    try {
      await _progress.put(key, data);
    } catch (e) {
      throw StorageException('Failed to save list: $e');
    }
  }

  @override
  Future<void> delete(String key) async {
    try {
      await _progress.delete(key);
    } catch (e) {
      throw StorageException('Failed to delete key: $e');
    }
  }
}

class StorageException implements Exception {
  final String message;

  const StorageException(this.message);

  @override
  String toString() => 'StorageException: $message';
}
