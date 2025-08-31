import 'package:get_it/get_it.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../services/settings_service.dart';
import '../services/muscle_tracking_service.dart';
import '../services/streak_service.dart';
import '../services/workout_recommendation_service.dart';

import '../services/animation_optimization_service.dart';
import '../services/achievement_service.dart';
import '../../data/datasources/local_storage_datasource.dart';
import '../../data/repositories/workout_repository_impl.dart';
import '../../data/repositories/progress_repository_impl.dart';
import '../../domain/repositories/workout_repository.dart';
import '../../domain/repositories/progress_repository.dart';

import '../../domain/repositories/achievement_repository.dart';
import '../../data/repositories/achievement_repository_impl.dart';
import '../../domain/repositories/workout_session_repository.dart';
import '../../data/repositories/workout_session_repository_impl.dart';
import '../../domain/usecases/get_workouts_by_category.dart';
import '../../domain/usecases/start_workout_session.dart';
import '../../domain/usecases/complete_workout_session.dart';
import '../../domain/usecases/get_user_progress.dart';
import '../../domain/usecases/update_user_progress.dart';
import '../../domain/usecases/get_random_workout.dart';

// BLoCs
import '../../presentation/pages/home/bloc/home_bloc.dart';
import '../../presentation/pages/progress/bloc/progress_bloc.dart';
import '../../presentation/pages/muscle_tracking/bloc/muscle_tracking_bloc.dart';
import '../../presentation/pages/workout_builder/bloc/workout_builder_bloc.dart';
import '../../presentation/pages/my_workouts/bloc/my_workouts_bloc.dart';

final sl = GetIt.instance;

Future<void> init() async {
  // Initialize Hive
  await Hive.initFlutter();

  // Open Hive boxes
  await Hive.openBox('exercises');
  await Hive.openBox('workouts');
  await Hive.openBox('sessions');
  await Hive.openBox('progress');
  await Hive.openBox('settings');

  // Data sources (register first)
  sl.registerLazySingleton<LocalStorageDataSource>(
    () => LocalStorageDataSourceImpl(),
  );

  // Services
  sl.registerLazySingleton<SettingsService>(() => SettingsService());
  await sl<SettingsService>().initialize();

  sl.registerLazySingleton<StreakService>(() => StreakService(
        settingsService: sl(),
        localDataSource: sl(),
      ));

  sl.registerLazySingleton<AnimationOptimizationService>(
      () => AnimationOptimizationService(sl()));

  sl.registerLazySingleton<AchievementService>(() => AchievementService(
        achievementRepository: sl(),
        workoutSessionRepository: sl(),
        streakService: sl(),
      ));

  sl.registerLazySingleton<MuscleTrackingService>(
      () => MuscleTrackingService(sl()));
  await sl<MuscleTrackingService>().initialize();

  sl.registerLazySingleton<WorkoutRecommendationService>(
      () => WorkoutRecommendationService(sl(), sl()));

  // Repositories
  sl.registerLazySingleton<WorkoutRepository>(
    () => WorkoutRepositoryImpl(localDataSource: sl()),
  );

  sl.registerLazySingleton<ProgressRepository>(
    () => ProgressRepositoryImpl(
      localDataSource: sl(),
      settingsService: sl(),
      streakService: sl(),
    ),
  );

  sl.registerLazySingleton<AchievementRepository>(
    () => AchievementRepositoryImpl(sl()),
  );

  sl.registerLazySingleton<WorkoutSessionRepository>(
    () => WorkoutSessionRepositoryImpl(sl()),
  );

  // Use cases
  sl.registerLazySingleton(() => GetWorkoutsByCategory(sl()));
  sl.registerLazySingleton(() => StartWorkoutSession(sl()));
  sl.registerLazySingleton(() => CompleteWorkoutSession(sl(), sl(), sl()));
  sl.registerLazySingleton(() => GetUserProgress(sl()));
  sl.registerLazySingleton(() => UpdateUserProgress(sl()));
  sl.registerLazySingleton(() => GetRandomWorkout(sl()));

  // BLoCs
  sl.registerFactory(() => HomeBloc(
        getUserProgress: sl(),
        getWorkoutsByCategory: sl(),
        getRandomWorkout: sl(),
      ));
  sl.registerFactory(() => ProgressBloc(
        getUserProgress: sl(),
      ));
  sl.registerFactory(() => MuscleTrackingBloc(
        muscleTrackingService: sl(),
      ));
  sl.registerFactory(() => WorkoutBuilderBloc(
        workoutRepository: sl(),
        muscleTrackingService: sl(),
      ));
  sl.registerFactory(() => MyWorkoutsBloc(
        workoutRepository: sl(),
        muscleTrackingService: sl(),
      ));

  // Initialize default workouts
  await _initializeDefaultData();
}

Future<void> _initializeDefaultData() async {
  try {
    final workoutRepository = sl<WorkoutRepository>();
    // Check if workouts already exist
    final existingWorkouts = await workoutRepository.getAllWorkouts();

    // Only initialize if no workouts exist
    if (existingWorkouts.isEmpty) {
      print('Initializing default workouts...');
      await workoutRepository.initializeDefaultWorkouts();
      print('Default workouts initialized successfully');
    } else {
      print('Workouts already exist, skipping initialization');
    }
  } catch (e) {
    print('Error initializing default data: $e');
  }
}
