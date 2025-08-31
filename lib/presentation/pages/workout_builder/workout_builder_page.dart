import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/di/injection_container.dart';

import '../../../domain/entities/workout.dart';
import '../../../domain/entities/workout_category.dart';
import '../../widgets/app_button.dart';

import 'bloc/workout_builder_bloc.dart';
import 'bloc/workout_builder_event.dart';
import 'bloc/workout_builder_state.dart';
import 'widgets/exercise_selection_widget.dart';
import 'widgets/workout_preview_widget.dart';
import 'widgets/muscle_impact_widget.dart';

class WorkoutBuilderPage extends StatelessWidget {
  final Workout? editingWorkout;

  const WorkoutBuilderPage({Key? key, this.editingWorkout}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => WorkoutBuilderBloc(
        workoutRepository: sl(),
        muscleTrackingService: sl(),
      )..add(editingWorkout != null
          ? LoadExistingWorkout(editingWorkout!)
          : LoadExerciseLibrary()),
      child: WorkoutBuilderView(editingWorkout: editingWorkout),
    );
  }
}

class WorkoutBuilderView extends StatefulWidget {
  final Workout? editingWorkout;

  const WorkoutBuilderView({Key? key, this.editingWorkout}) : super(key: key);

  @override
  State<WorkoutBuilderView> createState() => _WorkoutBuilderViewState();
}

class _WorkoutBuilderViewState extends State<WorkoutBuilderView>
    with TickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _workoutNameController = TextEditingController();
  WorkoutCategory _selectedCategory = WorkoutCategory.fullBody;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);

    // Initialize with existing workout data if editing
    if (widget.editingWorkout != null) {
      _workoutNameController.text = widget.editingWorkout!.name;
      _selectedCategory = widget.editingWorkout!.category;
    } else {
      _workoutNameController.text = 'Mein Workout';
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    _workoutNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          widget.editingWorkout != null
              ? 'Workout bearbeiten'
              : 'Workout erstellen',
          style: AppTextStyles.headline2.copyWith(color: AppColors.textPrimary),
        ),
        backgroundColor: AppColors.surface,
        elevation: 0,
        iconTheme: IconThemeData(color: AppColors.textPrimary),
        actions: [
          BlocBuilder<WorkoutBuilderBloc, WorkoutBuilderState>(
            builder: (context, state) {
              if (state is WorkoutBuilderLoaded &&
                  state.selectedExercises.isNotEmpty) {
                return TextButton(
                  onPressed: () => _saveWorkout(context, state),
                  child: Text(
                    'Speichern',
                    style:
                        AppTextStyles.button.copyWith(color: AppColors.primary),
                  ),
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textSecondary,
          indicatorColor: AppColors.primary,
          tabs: const [
            Tab(text: 'Übungen', icon: Icon(Icons.fitness_center)),
            Tab(text: 'Workout', icon: Icon(Icons.list)),
            Tab(text: 'Muskeln', icon: Icon(Icons.accessibility)),
          ],
        ),
      ),
      body: BlocConsumer<WorkoutBuilderBloc, WorkoutBuilderState>(
        listener: (context, state) {
          if (state is WorkoutSaved) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Workout "${state.workout.name}" gespeichert!'),
                backgroundColor: AppColors.success,
              ),
            );
            Navigator.of(context).pop(true); // Return true to indicate success
          } else if (state is WorkoutBuilderError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.error,
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is WorkoutBuilderLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is WorkoutBuilderError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error, size: 64, color: AppColors.error),
                  const SizedBox(height: 16),
                  Text(
                    'Fehler beim Laden',
                    style: AppTextStyles.headline3,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    state.message,
                    style: AppTextStyles.body2,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  AppButton(
                    text: 'Erneut versuchen',
                    onPressed: () => context
                        .read<WorkoutBuilderBloc>()
                        .add(LoadExerciseLibrary()),
                  ),
                ],
              ),
            );
          }

          if (state is WorkoutBuilderLoaded) {
            return Column(
              children: [
                // Workout Info Header
                Container(
                  padding: const EdgeInsets.all(16),
                  color: AppColors.surface,
                  child: Column(
                    children: [
                      TextField(
                        controller: _workoutNameController,
                        style: AppTextStyles.headline3,
                        decoration: InputDecoration(
                          labelText: 'Workout Name',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<WorkoutCategory>(
                        value: _selectedCategory,
                        decoration: InputDecoration(
                          labelText: 'Kategorie',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        items: WorkoutCategory.values.map((category) {
                          return DropdownMenuItem(
                            value: category,
                            child: Text(_getCategoryName(category)),
                          );
                        }).toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setState(() {
                              _selectedCategory = value;
                            });
                          }
                        },
                      ),
                    ],
                  ),
                ),
                // Tab Content
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      ExerciseSelectionWidget(
                        exercises: state.exercises,
                        selectedExercises: state.selectedExercises,
                        onExerciseToggle: (exercise) {
                          context
                              .read<WorkoutBuilderBloc>()
                              .add(ToggleExercise(exercise));
                        },
                      ),
                      WorkoutPreviewWidget(
                        selectedExercises: state.selectedExercises,
                        onRemoveExercise: (exercise) {
                          context
                              .read<WorkoutBuilderBloc>()
                              .add(RemoveExercise(exercise));
                        },
                        onReorderExercises: (oldIndex, newIndex) {
                          context
                              .read<WorkoutBuilderBloc>()
                              .add(ReorderExercises(oldIndex, newIndex));
                        },
                      ),
                      MuscleImpactWidget(
                        selectedExercises: state.selectedExercises,
                        exerciseMappings: state.exerciseMappings,
                        muscleGroups: state.muscleGroups,
                      ),
                    ],
                  ),
                ),
              ],
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  void _saveWorkout(BuildContext context, WorkoutBuilderLoaded state) {
    if (state.selectedExercises.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Bitte wähle mindestens eine Übung aus'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final totalDuration = state.selectedExercises.fold<int>(
      0,
      (sum, exercise) => sum + exercise.durationSeconds + exercise.restSeconds,
    );

    final workout = Workout(
      id: widget.editingWorkout?.id ??
          'custom_${DateTime.now().millisecondsSinceEpoch}',
      name: _workoutNameController.text.trim().isEmpty
          ? 'Mein Workout'
          : _workoutNameController.text.trim(),
      category: _selectedCategory,
      exercises: state.selectedExercises,
      totalDurationMinutes: (totalDuration / 60).ceil(),
      description:
          'Benutzerdefiniertes Workout mit ${state.selectedExercises.length} Übungen',
    );

    context.read<WorkoutBuilderBloc>().add(SaveWorkout(workout));
  }

  String _getCategoryName(WorkoutCategory category) {
    switch (category) {
      case WorkoutCategory.fullBody:
        return 'Ganzkörper';
      case WorkoutCategory.abs:
        return 'Bauch';
      case WorkoutCategory.legs:
        return 'Beine';
      case WorkoutCategory.random:
        return 'Zufällig';
    }
  }
}
