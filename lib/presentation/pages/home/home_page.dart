import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/di/injection_container.dart';
import '../../../domain/entities/workout_category.dart';
import '../../widgets/app_button.dart';
import '../../widgets/error_widget.dart';
import 'bloc/home_bloc.dart';
import 'bloc/home_event.dart';
import 'bloc/home_state.dart';

import 'widgets/modern_workout_card.dart';
import 'widgets/modern_progress_card.dart';
import 'widgets/custom_workout_card.dart';
import '../workout_session/workout_session_page.dart';
import '../workout_builder/workout_builder_page.dart';
import '../my_workouts/my_workouts_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => HomeBloc(
        getUserProgress: sl(),
        getWorkoutsByCategory: sl(),
        getRandomWorkout: sl(),
      )..add(LoadHomeData()),
      child: const HomeView(),
    );
  }
}

class HomeView extends StatelessWidget {
  const HomeView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: BlocConsumer<HomeBloc, HomeState>(
        listener: (context, state) {
          if (state is WorkoutSelected) {
            Navigator.of(context).push(
              PageRouteBuilder(
                pageBuilder: (context, animation, secondaryAnimation) =>
                    WorkoutSessionPage(workout: state.workout),
                transitionsBuilder:
                    (context, animation, secondaryAnimation, child) {
                  return SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(1.0, 0.0),
                      end: Offset.zero,
                    ).animate(CurvedAnimation(
                      parent: animation,
                      curve: Curves.easeInOut,
                    )),
                    child: child,
                  );
                },
                transitionDuration: const Duration(milliseconds: 300),
              ),
            );
          } else if (state is HomeError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.error,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is HomeLoading) {
            return const AppLoadingWidget(
              message: 'Lade Trainingsdaten...',
            );
          }

          if (state is HomeLoaded) {
            return SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final availableHeight = constraints.maxHeight;

                  return SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: availableHeight,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Progress Card
                            ModernProgressCard(
                                userProgress: state.userProgress),

                            const SizedBox(height: 32),

                            // Quick Start Button - moved above workout cards
                            SizedBox(
                              width: double.infinity,
                              child: AppButton(
                                text: 'Zufälliges Training starten',
                                onPressed: () {
                                  context
                                      .read<HomeBloc>()
                                      .add(StartRandomWorkout());
                                },
                                icon: Container(
                                  padding: const EdgeInsets.all(2),
                                  decoration: BoxDecoration(
                                    color: AppColors.surface
                                        .withValues(alpha: 0.2),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: const Icon(Icons.shuffle, size: 18),
                                ),
                                height: 56,
                                type: AppButtonType.primary,
                              ),
                            ),

                            const SizedBox(height: 32),

                            // Workout Categories
                            GridView.count(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              crossAxisCount: 2,
                              crossAxisSpacing: 16,
                              mainAxisSpacing: 16,
                              childAspectRatio: 0.85,
                              children: WorkoutCategory.values.map((category) {
                                return ModernWorkoutCard(
                                  category: category,
                                  onTap: () {
                                    context
                                        .read<HomeBloc>()
                                        .add(SelectWorkoutCategory(category));
                                  },
                                  exerciseMappings: state.exerciseMappings,
                                  allMuscleGroups: state.allMuscleGroups,
                                  sampleWorkout: state.sampleWorkouts[category],
                                );
                              }).toList(),
                            ),

                            // Custom Workouts Section
                            const SizedBox(height: 32),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Eigene Workouts',
                                  style: AppTextStyles.headline3,
                                ),
                                Row(
                                  children: [
                                    TextButton(
                                      onPressed: () {
                                        Navigator.of(context).push(
                                          MaterialPageRoute(
                                            builder: (context) =>
                                                const WorkoutBuilderPage(),
                                          ),
                                        );
                                      },
                                      child: Text(
                                        'Erstellen',
                                        style: AppTextStyles.button.copyWith(
                                          color: AppColors.primary,
                                        ),
                                      ),
                                    ),
                                    TextButton(
                                      onPressed: () {
                                        Navigator.of(context).push(
                                          MaterialPageRoute(
                                            builder: (context) =>
                                                const MyWorkoutsPage(),
                                          ),
                                        );
                                      },
                                      child: Text(
                                        'Alle anzeigen',
                                        style: AppTextStyles.button.copyWith(
                                          color: AppColors.primary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            if (state.customWorkouts.isNotEmpty) ...[
                              GridView.count(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                crossAxisCount: 2,
                                crossAxisSpacing: 16,
                                mainAxisSpacing: 16,
                                childAspectRatio: 0.85,
                                children:
                                    state.customWorkouts.take(4).map((workout) {
                                  return CustomWorkoutCard(
                                    workout: workout,
                                    onTap: () {
                                      context
                                          .read<HomeBloc>()
                                          .add(SelectCustomWorkout(workout));
                                    },
                                    onEdit: () {
                                      // Navigate to edit workout page
                                      Navigator.of(context)
                                          .push(
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              WorkoutBuilderPage(
                                                  editingWorkout: workout),
                                        ),
                                      )
                                          .then((result) {
                                        // Refresh home data if workout was edited
                                        if (result == true) {
                                          context
                                              .read<HomeBloc>()
                                              .add(LoadHomeData());
                                        }
                                      });
                                    },
                                    exerciseMappings: state.exerciseMappings,
                                    allMuscleGroups: state.allMuscleGroups,
                                  );
                                }).toList(),
                              ),
                            ] else ...[
                              Container(
                                padding: const EdgeInsets.all(24),
                                decoration: BoxDecoration(
                                  color: AppColors.surface,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: AppColors.surfaceVariant,
                                    style: BorderStyle.solid,
                                  ),
                                ),
                                child: Column(
                                  children: [
                                    Icon(
                                      Icons.fitness_center,
                                      size: 48,
                                      color: AppColors.textSecondary,
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      'Noch keine eigenen Workouts',
                                      style: AppTextStyles.headline4.copyWith(
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      'Erstelle dein erstes personalisiertes Workout',
                                      style: AppTextStyles.body2.copyWith(
                                        color: AppColors.textSecondary,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ],
                                ),
                              ),
                            ],

                            // Create Custom Workout Button
                            const SizedBox(height: 32),
                            SizedBox(
                              width: double.infinity,
                              child: AppButton(
                                text: 'Eigenes Workout erstellen',
                                onPressed: () {
                                  // Navigate to custom workout builder
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          const WorkoutBuilderPage(),
                                    ),
                                  );
                                },
                                icon: Container(
                                  padding: const EdgeInsets.all(2),
                                  decoration: BoxDecoration(
                                    color: AppColors.surface
                                        .withValues(alpha: 0.2),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: const Icon(Icons.add, size: 18),
                                ),
                                height: 56,
                                type: AppButtonType.outline,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            );
          }

          if (state is HomeError) {
            return AppErrorWidget(
              message: state.message,
              onRetry: () {
                context.read<HomeBloc>().add(LoadHomeData());
              },
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }
}
