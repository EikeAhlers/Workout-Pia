import 'package:equatable/equatable.dart';
import '../../../../domain/entities/muscle_group.dart';
import '../../../../domain/entities/muscle_state.dart';

abstract class MuscleTrackingState extends Equatable {
  const MuscleTrackingState();

  @override
  List<Object?> get props => [];
}

class MuscleTrackingInitial extends MuscleTrackingState {}

class MuscleTrackingLoading extends MuscleTrackingState {}

class MuscleTrackingLoaded extends MuscleTrackingState {
  final Map<String, MuscleGroup> muscleGroups;
  final Map<String, MuscleState> muscleStates;

  const MuscleTrackingLoaded({
    required this.muscleGroups,
    required this.muscleStates,
  });

  @override
  List<Object?> get props => [muscleGroups, muscleStates];

  MuscleTrackingLoaded copyWith({
    Map<String, MuscleGroup>? muscleGroups,
    Map<String, MuscleState>? muscleStates,
  }) {
    return MuscleTrackingLoaded(
      muscleGroups: muscleGroups ?? this.muscleGroups,
      muscleStates: muscleStates ?? this.muscleStates,
    );
  }
}

class MuscleTrackingError extends MuscleTrackingState {
  final String message;

  const MuscleTrackingError(this.message);

  @override
  List<Object?> get props => [message];
}
