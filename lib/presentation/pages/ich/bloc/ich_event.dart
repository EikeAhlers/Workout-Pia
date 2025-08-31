import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

abstract class IchEvent extends Equatable {
  const IchEvent();

  @override
  List<Object?> get props => [];
}

/// Initialize the Ich page with muscle data
class IchInitialize extends IchEvent {
  const IchInitialize();
}

/// Refresh muscle readiness data
class IchRefresh extends IchEvent {
  const IchRefresh();
}

/// Update manual soreness for a muscle group
class IchUpdateSoreness extends IchEvent {
  final String muscleGroupId;
  final int soreness;

  const IchUpdateSoreness({
    required this.muscleGroupId,
    required this.soreness,
  });

  @override
  List<Object?> get props => [muscleGroupId, soreness];
}

/// Start the recommended workout
class IchStartRecommendedWorkout extends IchEvent {
  final BuildContext? context;

  const IchStartRecommendedWorkout({this.context});

  @override
  List<Object?> get props => [context];
}

/// Start a random workout
class IchStartRandomWorkout extends IchEvent {
  final BuildContext? context;

  const IchStartRandomWorkout({this.context});

  @override
  List<Object?> get props => [context];
}

/// Update gender selection for avatar
class IchUpdateGender extends IchEvent {
  final bool isMale;

  const IchUpdateGender({required this.isMale});

  @override
  List<Object?> get props => [isMale];
}

/// Generate a custom intelligent workout
class IchGenerateCustomWorkout extends IchEvent {
  const IchGenerateCustomWorkout();
}
