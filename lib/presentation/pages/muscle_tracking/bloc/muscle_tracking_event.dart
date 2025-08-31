import 'package:equatable/equatable.dart';

abstract class MuscleTrackingEvent extends Equatable {
  const MuscleTrackingEvent();

  @override
  List<Object?> get props => [];
}

class LoadMuscleData extends MuscleTrackingEvent {}

class RefreshMuscleData extends MuscleTrackingEvent {}

class UpdateMusclesoreness extends MuscleTrackingEvent {
  final String muscleId;
  final int soreness;

  const UpdateMusclesoreness(this.muscleId, this.soreness);

  @override
  List<Object?> get props => [muscleId, soreness];
}
