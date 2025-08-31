import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../domain/usecases/get_user_progress.dart';
import 'progress_event.dart';
import 'progress_state.dart';

class ProgressBloc extends Bloc<ProgressEvent, ProgressState> {
  final GetUserProgress getUserProgress;

  ProgressBloc({
    required this.getUserProgress,
  }) : super(ProgressInitial()) {
    on<LoadProgressData>(_onLoadProgressData);
  }

  Future<void> _onLoadProgressData(
    LoadProgressData event,
    Emitter<ProgressState> emit,
  ) async {
    try {
      emit(ProgressLoading());

      final userProgress = await getUserProgress();

      emit(ProgressLoaded(userProgress: userProgress));
    } catch (e) {
      print('Progress loading error: $e');
      emit(ProgressError(
          'Fehler beim Laden des Fortschritts. Bitte versuche es erneut.'));
    }
  }
}
