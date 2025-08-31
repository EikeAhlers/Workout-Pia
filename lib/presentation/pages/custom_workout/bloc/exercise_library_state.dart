import 'package:equatable/equatable.dart';
import '../../../../domain/entities/exercise.dart';

abstract class ExerciseLibraryState extends Equatable {
  const ExerciseLibraryState();

  @override
  List<Object?> get props => [];
}

class ExerciseLibraryInitial extends ExerciseLibraryState {}

class ExerciseLibraryLoading extends ExerciseLibraryState {}

class ExerciseLibraryLoaded extends ExerciseLibraryState {
  final List<Exercise> exercises;

  const ExerciseLibraryLoaded({required this.exercises});

  @override
  List<Object?> get props => [exercises];
}

class ExerciseLibraryError extends ExerciseLibraryState {
  final String message;

  const ExerciseLibraryError(this.message);

  @override
  List<Object?> get props => [message];
}
