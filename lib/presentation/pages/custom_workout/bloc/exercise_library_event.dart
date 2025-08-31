import 'package:equatable/equatable.dart';

abstract class ExerciseLibraryEvent extends Equatable {
  const ExerciseLibraryEvent();

  @override
  List<Object?> get props => [];
}

class LoadExercises extends ExerciseLibraryEvent {}
