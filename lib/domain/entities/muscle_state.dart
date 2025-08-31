import 'package:equatable/equatable.dart';
import '../../core/constants/muscle_constants.dart';
import 'user_profile.dart';
import 'workout_session.dart';
import 'exercise.dart'; // Needed to determine trained muscles from a session

/// Represents the recovery state of a single muscle group based on scientific principles.
class MuscleState extends Equatable {
  final String muscleId;
  final DateTime? lastTrainedDate;
  final double recoveryPercentage; // 0.0 to 1.0
  final Duration adjustedRecoveryTime;
  final double recoveryRate; // The multiplier that was applied

  const MuscleState({
    required this.muscleId,
    this.lastTrainedDate,
    this.recoveryPercentage = 1.0,
    this.adjustedRecoveryTime = const Duration(hours: 48),
    this.recoveryRate = 1.0,
  });

  /// Creates a new MuscleState by calculating recovery based on user profile and workout history.
  /// This replaces the old readiness calculation.
  factory MuscleState.calculateRecovery({
    required String muscleId,
    required UserProfile userProfile,
    required List<WorkoutSession> recentWorkouts,
    required List<Exercise> allExercises, // To map exercises to muscles
  }) {
    // Find the last time this muscle was trained significantly
    DateTime? lastTrainingDate;
    for (var session in recentWorkouts) {
      for (var progress in session.exerciseProgress) {
        Exercise? exercise;
        try {
          exercise = allExercises.firstWhere((e) => e.id == progress.exerciseId);
        } catch (e) {
          exercise = null;
        }

        if (exercise != null) {
          final isTrained = exercise.primaryMuscles.any((m) => m.muscleId == muscleId) ||
                            exercise.secondaryMuscles.any((m) => m.muscleId == muscleId);
          if (isTrained) {
            if (lastTrainingDate == null || session.startTime.isAfter(lastTrainingDate)) {
              lastTrainingDate = session.startTime;
            }
          }
        }
      }
    }

    if (lastTrainingDate == null) {
      // If never trained, it's fully recovered.
      return MuscleState(muscleId: muscleId);
    }

    final baseRecoveryTime = MuscleConstants.muscleRecoveryTimes[muscleId] ?? const Duration(hours: 48);

    // Individuelle Faktoren berücksichtigen
    double recoveryMultiplier = 1.0;

    // Alter: Langsamere Regeneration mit dem Alter
    if (userProfile.age > 30) {
      recoveryMultiplier *= (1.0 - (userProfile.age - 30) * 0.008);
    }

    // Schlafqualität: Schlechter Schlaf = langsamere Regeneration
    if (userProfile.averageSleepHours < 7) {
      recoveryMultiplier *= 0.85;
    } else if (userProfile.averageSleepHours > 8) {
      recoveryMultiplier *= 1.1;
    }

    // Trainingshäufigkeit: Übertrainingssignale erkennen
    final recentMuscleSessions = recentWorkouts.where((w) {
      // This is a simplified check. A real implementation would need to resolve exercises
      // in the session to the muscles they train.
      return DateTime.now().difference(w.startTime).inDays <= 7;
    }).length; // This logic needs to be more specific to the muscleId

    if (recentMuscleSessions > 2) {
      recoveryMultiplier *= 0.75; // Übertrainings-Penalty
    }

    // Trainingserfahrung: Erfahrene Athleten regenerieren effizienter
    if (userProfile.fitnessLevel == FitnessLevel.ADVANCED) {
      recoveryMultiplier *= 1.15;
    } else if (userProfile.fitnessLevel == FitnessLevel.BEGINNER) {
      recoveryMultiplier *= 0.9;
    }

    final adjustedRecoveryTime = Duration(
        milliseconds: (baseRecoveryTime.inMilliseconds * recoveryMultiplier).round());

    final timeSinceTraining = DateTime.now().difference(lastTrainingDate);
    final recoveryPercentage = (timeSinceTraining.inMilliseconds /
            adjustedRecoveryTime.inMilliseconds)
        .clamp(0.0, 1.0);

    return MuscleState(
      muscleId: muscleId,
      lastTrainedDate: lastTrainingDate,
      recoveryPercentage: recoveryPercentage,
      adjustedRecoveryTime: adjustedRecoveryTime,
      recoveryRate: recoveryMultiplier,
    );
  }

  @override
  List<Object?> get props => [
        muscleId,
        lastTrainedDate,
        recoveryPercentage,
        adjustedRecoveryTime,
        recoveryRate,
      ];

  MuscleState copyWith({
    String? muscleId,
    DateTime? lastTrainedDate,
    double? recoveryPercentage,
    Duration? adjustedRecoveryTime,
    double? recoveryRate,
  }) {
    return MuscleState(
      muscleId: muscleId ?? this.muscleId,
      lastTrainedDate: lastTrainedDate ?? this.lastTrainedDate,
      recoveryPercentage: recoveryPercentage ?? this.recoveryPercentage,
      adjustedRecoveryTime: adjustedRecoveryTime ?? this.adjustedRecoveryTime,
      recoveryRate: recoveryRate ?? this.recoveryRate,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'muscleId': muscleId,
      'lastTrainedDate': lastTrainedDate?.toIso8601String(),
      'recoveryPercentage': recoveryPercentage,
      'adjustedRecoveryTime': adjustedRecoveryTime.inMilliseconds,
      'recoveryRate': recoveryRate,
    };
  }

  factory MuscleState.fromJson(Map<String, dynamic> json) {
    return MuscleState(
      muscleId: json['muscleId'] as String,
      lastTrainedDate: json['lastTrainedDate'] != null
          ? DateTime.parse(json['lastTrainedDate'] as String)
          : null,
      recoveryPercentage: (json['recoveryPercentage'] as num?)?.toDouble() ?? 1.0,
      adjustedRecoveryTime: Duration(milliseconds: json['adjustedRecoveryTime'] as int? ?? 0),
      recoveryRate: (json['recoveryRate'] as num?)?.toDouble() ?? 1.0,
    );
  }
}
