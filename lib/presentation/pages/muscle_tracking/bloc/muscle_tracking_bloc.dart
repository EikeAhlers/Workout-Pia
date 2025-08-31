import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/services/muscle_tracking_service.dart';

import '../../../../domain/entities/muscle_state.dart';
import 'muscle_tracking_event.dart';
import 'muscle_tracking_state.dart';

class MuscleTrackingBloc
    extends Bloc<MuscleTrackingEvent, MuscleTrackingState> {
  final MuscleTrackingService muscleTrackingService;

  MuscleTrackingBloc({
    required this.muscleTrackingService,
  }) : super(MuscleTrackingInitial()) {
    on<LoadMuscleData>(_onLoadMuscleData);
    on<RefreshMuscleData>(_onRefreshMuscleData);
    on<UpdateMusclesoreness>(_onUpdateMusclesoreness);
  }

  Future<void> _onLoadMuscleData(
    LoadMuscleData event,
    Emitter<MuscleTrackingState> emit,
  ) async {
    try {
      emit(MuscleTrackingLoading());

      // Get muscle groups and states
      final muscleGroups = muscleTrackingService.getAllMuscleGroups();
      final muscleStates = <String, MuscleState>{};

      // Get current muscle states
      for (final groupId in muscleGroups.keys) {
        final state = muscleTrackingService.getMuscleState(groupId);
        if (state != null) {
          muscleStates[groupId] = state;
        }
      }

      emit(MuscleTrackingLoaded(
        muscleGroups: muscleGroups,
        muscleStates: muscleStates,
      ));
    } catch (e) {
      emit(MuscleTrackingError('Fehler beim Laden der Muskeldaten: $e'));
    }
  }

  Future<void> _onRefreshMuscleData(
    RefreshMuscleData event,
    Emitter<MuscleTrackingState> emit,
  ) async {
    // Trigger a reload
    add(LoadMuscleData());
  }

  Future<void> _onUpdateMusclesoreness(
    UpdateMusclesoreness event,
    Emitter<MuscleTrackingState> emit,
  ) async {
    try {
      if (state is MuscleTrackingLoaded) {
        final currentState = state as MuscleTrackingLoaded;

        // Update muscle soreness
        await muscleTrackingService.updateMusclesoreness(
          event.muscleId,
          event.soreness,
        );

        // Get updated muscle state
        final updatedState =
            muscleTrackingService.getMuscleState(event.muscleId);
        if (updatedState != null) {
          final updatedMuscleStates =
              Map<String, MuscleState>.from(currentState.muscleStates);
          updatedMuscleStates[event.muscleId] = updatedState;

          emit(currentState.copyWith(muscleStates: updatedMuscleStates));
        }
      }
    } catch (e) {
      emit(MuscleTrackingError('Fehler beim Aktualisieren: $e'));
    }
  }
}
