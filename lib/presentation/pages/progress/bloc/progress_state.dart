import 'package:equatable/equatable.dart';
import '../../../../domain/entities/user_progress.dart';

abstract class ProgressState extends Equatable {
  const ProgressState();

  @override
  List<Object?> get props => [];
}

class ProgressInitial extends ProgressState {}

class ProgressLoading extends ProgressState {}

class ProgressLoaded extends ProgressState {
  final UserProgress userProgress;

  const ProgressLoaded({required this.userProgress});

  @override
  List<Object?> get props => [userProgress];
}

class ProgressError extends ProgressState {
  final String message;

  const ProgressError(this.message);

  @override
  List<Object> get props => [message];
}
