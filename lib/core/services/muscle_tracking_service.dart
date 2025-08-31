import 'dart:convert';
import 'package:flutter/services.dart';

import '../../domain/entities/muscle_group.dart';
import '../../domain/entities/muscle_state.dart';
import '../../domain/entities/workout_session.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/entities/exercise.dart';
import '../../data/datasources/local_storage_datasource.dart';

/// Service for tracking muscle states and recovery based on the new scientific model.
class MuscleTrackingService {
  final LocalStorageDataSource _localDataSource;

  Map<String, MuscleGroup>? _muscleGroups;
  Map<String, MuscleState>? _muscleStates;

  MuscleTrackingService(this._localDataSource);

  /// Initialize the service with data from assets.
  Future<void> initialize() async {
    await _loadMuscleGroups();
    await _loadMuscleStates();
  }

  /// Load muscle groups from assets.
  Future<void> _loadMuscleGroups() async {
    try {
      final jsonString = await rootBundle.loadString('assets/data/muscle_groups.json');
      final data = json.decode(jsonString);

      _muscleGroups = {};
      for (final groupData in data['muscleGroups']) {
        final group = MuscleGroup.fromJson(groupData);
        _muscleGroups![group.id] = group;
      }
    } catch (e) {
      print('Error loading muscle groups: $e');
      _muscleGroups = {};
    }
  }

  /// Load muscle states from local storage.
  Future<void> _loadMuscleStates() async {
    try {
      final data = await _localDataSource.getList('muscle_states');
      _muscleStates = {};
      for (final stateData in data) {
        final state = MuscleState.fromJson(stateData as Map<String, dynamic>);
        _muscleStates![state.muscleId] = state;
      }
    } catch (e) {
      print('Error loading muscle states: $e');
      _muscleStates = {};
    }
    // Ensure states exist for all muscle groups, creating if necessary.
    await _initializeMissingMuscleStates();
  }

  /// If a user opens the app and some muscle groups don't have a state, create a default one.
  Future<void> _initializeMissingMuscleStates() async {
    if (_muscleGroups == null) return;
    _muscleStates ??= {};
    bool needsSave = false;
    for (final groupId in _muscleGroups!.keys) {
      if (!_muscleStates!.containsKey(groupId)) {
        _muscleStates![groupId] = MuscleState(muscleId: groupId);
        needsSave = true;
      }
    }
    if (needsSave) {
      await _saveMuscleStates();
    }
  }

  /// Save all current muscle states to local storage.
  Future<void> _saveMuscleStates() async {
    if (_muscleStates == null) return;
    try {
      final data = _muscleStates!.values.map((state) => state.toJson()).toList();
      await _localDataSource.saveList('muscle_states', data);
    } catch (e) {
      print('Error saving muscle states: $e');
    }
  }

  /// Recalculates all muscle states based on the user's profile and entire workout history.
  /// This is the new central method for updating muscle recovery.
  Future<void> recalculateAllMuscleStates({
    required UserProfile userProfile,
    required List<WorkoutSession> workoutHistory,
    required List<Exercise> allExercises,
  }) async {
    if (_muscleGroups == null) await initialize();

    final newStates = <String, MuscleState>{};
    for (final muscleId in _muscleGroups!.keys) {
      newStates[muscleId] = MuscleState.calculateRecovery(
        muscleId: muscleId,
        userProfile: userProfile,
        recentWorkouts: workoutHistory,
        allExercises: allExercises,
      );
    }
    _muscleStates = newStates;
    await _saveMuscleStates();
  }

  /// Get recommended muscle groups for training based on recovery percentage.
  List<String> getRecommendedMuscleGroups({
    int maxGroups = 3,
    double minRecoveryPercentage = 0.85, // Recommend muscles that are at least 85% recovered
  }) {
    if (_muscleStates == null) return [];

    final recommendations = <String>[];
    final sortedMuscles = _muscleStates!.entries.toList()
      ..sort((a, b) => b.value.recoveryPercentage.compareTo(a.value.recoveryPercentage));

    for (final entry in sortedMuscles) {
      if (recommendations.length >= maxGroups) break;
      if (entry.value.recoveryPercentage >= minRecoveryPercentage) {
        recommendations.add(entry.key);
      }
    }
    return recommendations;
  }

  /// Get current muscle state for a specific muscle group.
  MuscleState? getMuscleState(String muscleId) {
    return _muscleStates?[muscleId];
  }

  /// Get all muscle states.
  Map<String, MuscleState> getAllMuscleStates() {
    return Map.from(_muscleStates ?? {});
  }

  /// Get muscle group definition.
  MuscleGroup? getMuscleGroup(String muscleId) {
    return _muscleGroups?[muscleId];
  }

  /// Get all muscle groups.
  Map<String, MuscleGroup> getAllMuscleGroups() {
    return Map.from(_muscleGroups ?? {});
  }
  
  /// Get muscle groups by category
  List<MuscleGroup> getMuscleGroupsByCategory(MuscleGroupCategory category) {
    if (_muscleGroups == null) return [];
    return _muscleGroups!.values
        .where((group) => group.category == category)
        .toList();
  }

  /// Get overall body readiness summary.
  Map<MuscleGroupCategory, double> getBodyReadinessSummary() {
    if (_muscleStates == null || _muscleGroups == null) return {};

    final summary = <MuscleGroupCategory, List<double>>{};

    // Group recovery percentages by category
    for (final group in _muscleGroups!.values) {
      final state = _muscleStates![group.id];
      if (state != null) {
        summary.putIfAbsent(group.category, () => []).add(state.recoveryPercentage);
      }
    }

    // Calculate average recovery per category
    final result = <MuscleGroupCategory, double>{};
    for (final entry in summary.entries) {
      if (entry.value.isNotEmpty) {
        final average = entry.value.reduce((a, b) => a + b) / entry.value.length;
        result[entry.key] = average;
      }
    }
    return result;
  }
}
