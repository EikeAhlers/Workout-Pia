import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/di/injection_container.dart';
import '../../../domain/entities/workout.dart';
import '../../../domain/entities/workout_category.dart';
import '../../widgets/app_button.dart';
import '../../widgets/error_widget.dart';
import '../workout_builder/workout_builder_page.dart';
import '../workout_session/workout_session_page.dart';
import 'bloc/my_workouts_bloc.dart';
import 'bloc/my_workouts_event.dart';
import 'bloc/my_workouts_state.dart';
import 'widgets/custom_workout_card.dart';
import 'widgets/workout_filter_widget.dart';
import 'widgets/muscle_group_filter.dart';

class MyWorkoutsPage extends StatelessWidget {
  const MyWorkoutsPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => MyWorkoutsBloc(
        workoutRepository: sl(),
        muscleTrackingService: sl(),
      )..add(LoadMyWorkouts()),
      child: const MyWorkoutsView(),
    );
  }
}

class MyWorkoutsView extends StatefulWidget {
  const MyWorkoutsView({Key? key}) : super(key: key);

  @override
  State<MyWorkoutsView> createState() => _MyWorkoutsViewState();
}

class _MyWorkoutsViewState extends State<MyWorkoutsView> {
  WorkoutCategory? _selectedCategory;
  String? _selectedMuscleGroup;
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          'Meine Workouts',
          style: AppTextStyles.headline2.copyWith(color: AppColors.textPrimary),
        ),
        backgroundColor: AppColors.surface,
        elevation: 0,
        iconTheme: IconThemeData(color: AppColors.textPrimary),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _navigateToWorkoutBuilder(context),
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.filter_list),
            onSelected: (value) {
              if (value == 'clear_filters') {
                setState(() {
                  _selectedCategory = null;
                  _selectedMuscleGroup = null;
                  _searchQuery = '';
                });
                context.read<MyWorkoutsBloc>().add(FilterWorkouts(
                      category: null,
                      muscleGroup: null,
                      searchQuery: '',
                    ));
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'clear_filters',
                child: Row(
                  children: [
                    Icon(Icons.clear),
                    SizedBox(width: 8),
                    Text('Filter zurücksetzen'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: BlocConsumer<MyWorkoutsBloc, MyWorkoutsState>(
        listener: (context, state) {
          if (state is WorkoutDeleted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Workout "${state.workoutName}" gelöscht'),
                backgroundColor: AppColors.success,
                action: SnackBarAction(
                  label: 'Rückgängig',
                  onPressed: () {
                    // TODO: Implement undo functionality
                  },
                ),
              ),
            );
          } else if (state is MyWorkoutsError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.error,
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is MyWorkoutsLoading) {
            return const AppLoadingWidget();
          }

          if (state is MyWorkoutsError) {
            return AppErrorWidget(
              message: state.message,
              onRetry: () =>
                  context.read<MyWorkoutsBloc>().add(LoadMyWorkouts()),
            );
          }

          if (state is MyWorkoutsLoaded) {
            return Column(
              children: [
                // Search and Filter Section
                Container(
                  padding: const EdgeInsets.all(16),
                  color: AppColors.surface,
                  child: Column(
                    children: [
                      // Search Bar
                      TextField(
                        decoration: InputDecoration(
                          hintText: 'Workouts durchsuchen...',
                          prefixIcon: const Icon(Icons.search),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          filled: true,
                          fillColor: AppColors.background,
                        ),
                        onChanged: (value) {
                          setState(() {
                            _searchQuery = value;
                          });
                          context.read<MyWorkoutsBloc>().add(FilterWorkouts(
                                category: _selectedCategory,
                                muscleGroup: _selectedMuscleGroup,
                                searchQuery: value,
                              ));
                        },
                      ),
                      const SizedBox(height: 12),
                      // Filter Row
                      Row(
                        children: [
                          Expanded(
                            child: WorkoutFilterWidget(
                              selectedCategory: _selectedCategory,
                              onCategoryChanged: (category) {
                                setState(() {
                                  _selectedCategory = category;
                                });
                                context
                                    .read<MyWorkoutsBloc>()
                                    .add(FilterWorkouts(
                                      category: category,
                                      muscleGroup: _selectedMuscleGroup,
                                      searchQuery: _searchQuery,
                                    ));
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: MuscleGroupFilter(
                              selectedMuscleGroup: _selectedMuscleGroup,
                              muscleGroups: state.muscleGroups,
                              onMuscleGroupChanged: (muscleGroup) {
                                setState(() {
                                  _selectedMuscleGroup = muscleGroup;
                                });
                                context
                                    .read<MyWorkoutsBloc>()
                                    .add(FilterWorkouts(
                                      category: _selectedCategory,
                                      muscleGroup: muscleGroup,
                                      searchQuery: _searchQuery,
                                    ));
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                // Workouts List
                Expanded(
                  child: state.filteredWorkouts.isEmpty
                      ? _buildEmptyState(context)
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: state.filteredWorkouts.length,
                          itemBuilder: (context, index) {
                            final workout = state.filteredWorkouts[index];
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: CustomWorkoutCard(
                                workout: workout,
                                muscleGroups: state.muscleGroups,
                                exerciseMappings: state.exerciseMappings,
                                onStart: () => _startWorkout(context, workout),
                                onEdit: () => _editWorkout(context, workout),
                                onDelete: () =>
                                    _deleteWorkout(context, workout),
                                onDuplicate: () =>
                                    _duplicateWorkout(context, workout),
                              ),
                            );
                          },
                        ),
                ),
              ],
            );
          }

          return const SizedBox.shrink();
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _navigateToWorkoutBuilder(context),
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.fitness_center,
            size: 80,
            color: AppColors.textSecondary,
          ),
          const SizedBox(height: 16),
          Text(
            _searchQuery.isNotEmpty ||
                    _selectedCategory != null ||
                    _selectedMuscleGroup != null
                ? 'Keine Workouts gefunden'
                : 'Noch keine eigenen Workouts',
            style: AppTextStyles.headline3.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _searchQuery.isNotEmpty ||
                    _selectedCategory != null ||
                    _selectedMuscleGroup != null
                ? 'Versuche andere Filter oder Suchbegriffe'
                : 'Erstelle dein erstes eigenes Workout',
            style: AppTextStyles.body2.copyWith(
              color: AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          AppButton(
            text: _searchQuery.isNotEmpty ||
                    _selectedCategory != null ||
                    _selectedMuscleGroup != null
                ? 'Filter zurücksetzen'
                : 'Workout erstellen',
            onPressed: () {
              if (_searchQuery.isNotEmpty ||
                  _selectedCategory != null ||
                  _selectedMuscleGroup != null) {
                setState(() {
                  _selectedCategory = null;
                  _selectedMuscleGroup = null;
                  _searchQuery = '';
                });
                context.read<MyWorkoutsBloc>().add(FilterWorkouts(
                      category: null,
                      muscleGroup: null,
                      searchQuery: '',
                    ));
              } else {
                _navigateToWorkoutBuilder(context);
              }
            },
          ),
        ],
      ),
    );
  }

  void _navigateToWorkoutBuilder(BuildContext context) async {
    final result = await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const WorkoutBuilderPage(),
      ),
    );

    if (result == true) {
      // Refresh workouts if a new one was created
      context.read<MyWorkoutsBloc>().add(LoadMyWorkouts());
    }
  }

  void _startWorkout(BuildContext context, Workout workout) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => WorkoutSessionPage(workout: workout),
      ),
    );
  }

  void _editWorkout(BuildContext context, Workout workout) async {
    final result = await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => WorkoutBuilderPage(editingWorkout: workout),
      ),
    );

    if (result == true) {
      // Refresh workouts if the workout was edited
      context.read<MyWorkoutsBloc>().add(LoadMyWorkouts());
    }
  }

  void _deleteWorkout(BuildContext context, Workout workout) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Workout löschen'),
        content: Text('Möchtest du "${workout.name}" wirklich löschen?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Abbrechen'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              context.read<MyWorkoutsBloc>().add(DeleteWorkout(workout.id));
            },
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Löschen'),
          ),
        ],
      ),
    );
  }

  void _duplicateWorkout(BuildContext context, Workout workout) {
    final duplicatedWorkout = workout.copyWith(
      id: 'custom_${DateTime.now().millisecondsSinceEpoch}',
      name: '${workout.name} (Kopie)',
    );

    context.read<MyWorkoutsBloc>().add(DuplicateWorkout(duplicatedWorkout));
  }
}
