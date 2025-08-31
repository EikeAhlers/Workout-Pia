import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/di/injection_container.dart';
import '../../../core/services/settings_service.dart';
import '../../../domain/entities/workout.dart';
import '../../widgets/linear_progress_bar.dart';
import '../../widgets/app_button.dart';
import '../main/main_page.dart';
import 'bloc/workout_session_bloc.dart';
import 'bloc/workout_session_event.dart';
import 'bloc/workout_session_state.dart';
import 'widgets/exercise_display.dart';
import 'widgets/workout_controls.dart';
import 'widgets/workout_completion_dialog.dart';

class WorkoutSessionPage extends StatelessWidget {
  final Workout workout;

  const WorkoutSessionPage({
    Key? key,
    required this.workout,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => WorkoutSessionBloc(
        startWorkoutSession: sl(),
        completeWorkoutSession: sl(),
        settingsService: sl(),
      )..add(StartWorkoutSessionEvent(workout)),
      child: WorkoutSessionView(workout: workout),
    );
  }
}

class WorkoutSessionView extends StatelessWidget {
  final Workout workout;

  const WorkoutSessionView({
    Key? key,
    required this.workout,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Keep screen on during workout
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (!didPop) {
          final shouldExit = await _showExitDialog(context);
          if (shouldExit) {
            context.read<WorkoutSessionBloc>().add(ExitWorkout());
            SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
            Navigator.of(context).pop();
          }
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: BlocConsumer<WorkoutSessionBloc, WorkoutSessionState>(
          listener: (context, state) {
            if (state is WorkoutSessionCompleted) {
              SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
              // Show completion dialog
              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (context) => WorkoutCompletionDialog(
                  workout: state.workout,
                  session: state.session,
                  streakCount:
                      1, // Will be updated with actual streak from progress
                  duration: state.totalDuration,
                  onContinue: () {
                    Navigator.of(context).pop(); // Close dialog
                    Navigator.of(context).pop(); // Pop workout session
                    Navigator.of(context).pushReplacement(
                      PageRouteBuilder(
                        transitionDuration: const Duration(milliseconds: 600),
                        pageBuilder: (context, animation, secondaryAnimation) {
                          return FadeTransition(
                            opacity: animation,
                            child: const MainPage(initialIndex: 1),
                          );
                        },
                      ),
                    );
                  },
                ),
              );
            } else if (state is WorkoutSessionError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.message),
                  backgroundColor: AppColors.error,
                ),
              );
            }
          },
          builder: (context, state) {
            if (state is WorkoutSessionLoading) {
              return const Center(
                child: CircularProgressIndicator(
                  color: AppColors.primary,
                ),
              );
            }

            if (state is WorkoutSessionActive) {
              return Stack(
                children: [
                  // Exercise Display (Full Screen)
                  ExerciseDisplay(
                    exercise: state.currentExercise,
                    phase: state.phaseText,
                    remainingSeconds: state.remainingSeconds,
                    totalSeconds: state.phase == WorkoutPhase.exercise
                        ? sl<SettingsService>().exerciseDuration
                        : sl<SettingsService>().restDuration,
                    exercisePosition: state.exercisePosition,
                    totalProgress: state.progress,
                    isPaused: state.isPaused,
                    workoutName: workout.name,
                    nextExercise: state.currentExerciseIndex <
                            workout.exercises.length - 1
                        ? workout.exercises[state.currentExerciseIndex + 1]
                        : null,
                  ),

                  // Progress Bar (Top)
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: SafeArea(
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        child: LinearProgressBar(
                          progress: state.progress,
                          height: 6,
                          progressColor: AppColors.primary,
                        ),
                      ),
                    ),
                  ),

                  // Controls (Bottom)
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: SafeArea(
                      child: WorkoutControls(
                        isPaused: state.isPaused,
                        canGoBack: state.currentExerciseIndex > 0 ||
                            state.phase == WorkoutPhase.rest,
                        canGoForward: true,
                        isLastExercise:
                            false, // Not needed anymore since button is always visible
                        onPlayPause: () {
                          if (state.isPaused) {
                            context
                                .read<WorkoutSessionBloc>()
                                .add(ResumeWorkout());
                          } else {
                            context
                                .read<WorkoutSessionBloc>()
                                .add(PauseWorkout());
                          }
                        },
                        onPrevious: () {
                          context
                              .read<WorkoutSessionBloc>()
                              .add(PreviousExercise());
                        },
                        onNext: () {
                          context
                              .read<WorkoutSessionBloc>()
                              .add(NextExercise());
                        },
                        onComplete: () {
                          // Complete the entire workout
                          context
                              .read<WorkoutSessionBloc>()
                              .add(CompleteWorkout());
                        },
                        onExit: () {
                          // Direct exit without popup - go to homepage
                          context.read<WorkoutSessionBloc>().add(ExitWorkout());
                          SystemChrome.setEnabledSystemUIMode(
                              SystemUiMode.edgeToEdge);
                          Navigator.of(context).pushAndRemoveUntil(
                            MaterialPageRoute(
                                builder: (context) => const MainPage()),
                            (route) => false,
                          );
                        },
                      ),
                    ),
                  ),

                  // No pause indicator - clean interface
                ],
              );
            }

            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }

  Future<bool> _showExitDialog(BuildContext context) async {
    return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(
              'Training beenden?',
              style: AppTextStyles.headline3,
            ),
            content: Text(
              'Bist du sicher, dass du das Training beenden möchtest? Dein Fortschritt wird nicht gespeichert.',
              style: AppTextStyles.body1,
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(
                  'Abbrechen',
                  style: AppTextStyles.button.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              AppButton(
                text: 'Beenden',
                onPressed: () => Navigator.of(context).pop(true),
                type: AppButtonType.outline,
                width: 100,
                height: 36,
              ),
            ],
          ),
        ) ??
        false;
  }
}
