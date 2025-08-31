import 'dart:math' as math;

/// Advanced recovery timer service with workout history tracking
class AdvancedRecoveryTimerService {
  final Map<String, List<WorkoutImpact>> _muscleWorkoutHistory = {};
  final Map<String, RecoveryTimer> _activeTimers = {};

  /// Records workout impact on muscles
  void recordWorkoutImpact({
    required String muscleId,
    required double load,
    required int sets,
    required double intensity,
    required ExerciseType exerciseType,
    required DateTime timestamp,
  }) {
    final impact = WorkoutImpact(
      muscleId: muscleId,
      load: load,
      sets: sets,
      intensity: intensity,
      exerciseType: exerciseType,
      timestamp: timestamp,
      estimatedRecoveryHours:
          _calculateRecoveryTime(load, intensity, exerciseType),
    );

    _muscleWorkoutHistory.putIfAbsent(muscleId, () => []).add(impact);
    _updateRecoveryTimer(muscleId, impact);
    _cleanOldHistory(muscleId);
  }

  /// Calculates current recovery percentage
  double calculateCurrentRecovery(String muscleId) {
    final timer = _activeTimers[muscleId];
    if (timer == null) return 100.0;

    final hoursSinceWorkout =
        DateTime.now().difference(timer.workoutTime).inHours;
    if (hoursSinceWorkout >= timer.totalRecoveryHours) {
      _activeTimers.remove(muscleId);
      return 100.0;
    }

    final recoveryProgress = hoursSinceWorkout / timer.totalRecoveryHours;
    final recoveryPercentage =
        _calculateRecoveryCurve(recoveryProgress, timer.intensity);
    return (recoveryPercentage * 100).clamp(0.0, 100.0);
  }

  /// Gets detailed recovery information
  RecoveryDetails getRecoveryDetails(String muscleId) {
    final timer = _activeTimers[muscleId];
    final history = _muscleWorkoutHistory[muscleId] ?? [];
    final recentHistory = history
        .where((h) => DateTime.now().difference(h.timestamp).inDays <= 7)
        .toList();

    if (timer == null) {
      return RecoveryDetails(
        currentRecovery: 100.0,
        timeToFullRecovery: Duration.zero,
        lastWorkout:
            recentHistory.isNotEmpty ? recentHistory.last.timestamp : null,
        weeklyVolume: _calculateWeeklyVolume(recentHistory),
      );
    }

    final currentRecovery = calculateCurrentRecovery(muscleId);
    final remainingHours = (timer.totalRecoveryHours -
            DateTime.now().difference(timer.workoutTime).inHours)
        .clamp(0, timer.totalRecoveryHours)
        .toInt();

    return RecoveryDetails(
      currentRecovery: currentRecovery,
      timeToFullRecovery: Duration(hours: remainingHours),
      lastWorkout: timer.workoutTime,
      weeklyVolume: _calculateWeeklyVolume(recentHistory),
    );
  }

  /// Gets weekly analysis for all muscles
  WeeklyAnalysis getWeeklyAnalysis() {
    final analysis = <String, MuscleWeeklyData>{};

    for (final muscleId in _muscleWorkoutHistory.keys) {
      final weeklyHistory = _muscleWorkoutHistory[muscleId]!
          .where((h) => DateTime.now().difference(h.timestamp).inDays <= 7)
          .toList();

      analysis[muscleId] = MuscleWeeklyData(
        totalSets: weeklyHistory.fold(0, (sum, h) => sum + h.sets),
        totalVolume: weeklyHistory.fold(0.0, (sum, h) => sum + h.load),
        workoutCount: weeklyHistory.length,
        recoveryScore: calculateCurrentRecovery(muscleId),
        lastTrained:
            weeklyHistory.isNotEmpty ? weeklyHistory.last.timestamp : null,
      );
    }

    return WeeklyAnalysis(
      muscleData: analysis,
      overallBalance: _calculateOverallBalance(analysis),
      recommendations: _generateRecommendations(analysis),
    );
  }

  // Private methods
  double _calculateRecoveryTime(
      double load, double intensity, ExerciseType exerciseType) {
    double baseHours = load * intensity * 0.1;
    final typeMultiplier = switch (exerciseType) {
      ExerciseType.compound => 1.5,
      ExerciseType.isolation => 1.0,
      ExerciseType.plyometric => 1.8,
      ExerciseType.cardio => 0.5,
    };
    return (baseHours * typeMultiplier).clamp(6.0, 72.0);
  }

  void _updateRecoveryTimer(String muscleId, WorkoutImpact impact) {
    _activeTimers[muscleId] = RecoveryTimer(
      muscleId: muscleId,
      workoutTime: impact.timestamp,
      totalRecoveryHours: impact.estimatedRecoveryHours,
      intensity: impact.intensity,
      load: impact.load,
    );
  }

  double _calculateRecoveryCurve(double progress, double intensity) {
    final curveFactor = 1.0 + (intensity - 1.0) * 0.5;
    return 1.0 - math.pow(1.0 - progress, curveFactor);
  }

  void _cleanOldHistory(String muscleId) {
    final history = _muscleWorkoutHistory[muscleId];
    if (history != null) {
      final thirtyDaysAgo = DateTime.now().subtract(const Duration(days: 30));
      history.removeWhere((impact) => impact.timestamp.isBefore(thirtyDaysAgo));
    }
  }

  double _calculateWeeklyVolume(List<WorkoutImpact> history) {
    return history.fold(0.0, (sum, impact) => sum + impact.load);
  }

  double _calculateOverallBalance(Map<String, MuscleWeeklyData> analysis) {
    if (analysis.isEmpty) return 100.0;
    final volumes = analysis.values.map((data) => data.totalVolume).toList();
    final mean = volumes.reduce((a, b) => a + b) / volumes.length;
    final variance =
        volumes.map((v) => math.pow(v - mean, 2)).reduce((a, b) => a + b) /
            volumes.length;
    final coefficientOfVariation =
        variance > 0 ? math.sqrt(variance) / mean : 0.0;
    return math
        .max(0.0, 100.0 - (coefficientOfVariation * 100))
        .clamp(0.0, 100.0);
  }

  List<String> _generateRecommendations(
      Map<String, MuscleWeeklyData> analysis) {
    final recommendations = <String>[];
    final undertrainedMuscles = analysis.entries
        .where((entry) => entry.value.totalSets < 6)
        .map((entry) => entry.key)
        .toList();

    if (undertrainedMuscles.isNotEmpty) {
      recommendations
          .add('Untertrainierte Muskeln: ${undertrainedMuscles.join(", ")}');
    }

    return recommendations;
  }
}

// Data classes
class WorkoutImpact {
  final String muscleId;
  final double load;
  final int sets;
  final double intensity;
  final ExerciseType exerciseType;
  final DateTime timestamp;
  final double estimatedRecoveryHours;

  const WorkoutImpact({
    required this.muscleId,
    required this.load,
    required this.sets,
    required this.intensity,
    required this.exerciseType,
    required this.timestamp,
    required this.estimatedRecoveryHours,
  });
}

class RecoveryTimer {
  final String muscleId;
  final DateTime workoutTime;
  final double totalRecoveryHours;
  final double intensity;
  final double load;

  const RecoveryTimer({
    required this.muscleId,
    required this.workoutTime,
    required this.totalRecoveryHours,
    required this.intensity,
    required this.load,
  });
}

class RecoveryDetails {
  final double currentRecovery;
  final Duration timeToFullRecovery;
  final DateTime? lastWorkout;
  final double weeklyVolume;

  const RecoveryDetails({
    required this.currentRecovery,
    required this.timeToFullRecovery,
    required this.lastWorkout,
    required this.weeklyVolume,
  });
}

class MuscleWeeklyData {
  final int totalSets;
  final double totalVolume;
  final int workoutCount;
  final double recoveryScore;
  final DateTime? lastTrained;

  const MuscleWeeklyData({
    required this.totalSets,
    required this.totalVolume,
    required this.workoutCount,
    required this.recoveryScore,
    required this.lastTrained,
  });
}

class WeeklyAnalysis {
  final Map<String, MuscleWeeklyData> muscleData;
  final double overallBalance;
  final List<String> recommendations;

  const WeeklyAnalysis({
    required this.muscleData,
    required this.overallBalance,
    required this.recommendations,
  });
}

enum ExerciseType { compound, isolation, plyometric, cardio }
