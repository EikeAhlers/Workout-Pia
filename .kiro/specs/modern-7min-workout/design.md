# Design Document

## Overview

This design document outlines the architecture and implementation approach for transforming the existing Flutter fitness app into a modern, offline-first 7-minute workout application. The design emphasizes clean architecture principles, local data persistence, smooth animations, and a premium user experience.

## Architecture

### High-Level Architecture

The application follows a layered architecture pattern with clear separation of concerns:

```
┌─────────────────────────────────────┐
│           Presentation Layer        │
│  (Screens, Widgets, BLoC/Cubit)    │
├─────────────────────────────────────┤
│            Domain Layer             │
│     (Models, Use Cases, Repos)     │
├─────────────────────────────────────┤
│             Data Layer              │
│   (Local Storage, Data Sources)    │
└─────────────────────────────────────┘
```

### Key Architectural Decisions

1. **State Management**: Continue using BLoC pattern for consistent state management
2. **Local Storage**: Use Hive for fast, offline-first data persistence
3. **Animation**: Leverage Lottie for high-quality exercise animations
4. **Navigation**: Implement bottom navigation with smooth transitions
5. **Dependency Injection**: Use get_it for clean dependency management

## Components and Interfaces

### Core Models

#### Exercise Model
```dart
class Exercise {
  final String id;
  final String name;
  final String description;
  final String lottieAsset;
  final int durationSeconds;
  final int restSeconds;
  final ExerciseCategory category;
  final List<String> instructions;
  final int caloriesPerMinute;
}
```

#### Workout Model
```dart
class Workout {
  final String id;
  final String name;
  final WorkoutCategory category;
  final List<Exercise> exercises;
  final int totalDurationMinutes;
  final int estimatedCalories;
  final String description;
}
```

#### WorkoutSession Model
```dart
class WorkoutSession {
  final String id;
  final String workoutId;
  final DateTime startTime;
  final DateTime? endTime;
  final bool completed;
  final int caloriesBurned;
  final List<ExerciseProgress> exerciseProgress;
}
```

#### UserProgress Model
```dart
class UserProgress {
  final int totalWorkouts;
  final int currentStreak;
  final int longestStreak;
  final DateTime lastWorkoutDate;
  final int totalCaloriesBurned;
  final Map<DateTime, bool> workoutCalendar;
  final List<WorkoutSession> recentSessions;
}
```

### Screen Components

#### 1. Home Screen
- **HomeBloc**: Manages dashboard state, user progress, and workout selection
- **HomeContent**: Main dashboard widget with stats cards and workout selector
- **ProgressRing**: Circular progress indicator for streaks
- **WorkoutCategoryCard**: Interactive cards for workout selection
- **StatsCard**: Displays user statistics with smooth animations

#### 2. Workout Session Screen
- **WorkoutSessionBloc**: Manages workout flow, timers, and exercise transitions
- **ExerciseDisplay**: Full-screen Lottie animation with overlay controls
- **WorkoutControls**: Floating action buttons for pause/play/skip
- **ProgressIndicator**: Linear progress bar showing workout completion
- **ExerciseInfo**: Overlay showing exercise name, position, and countdown

#### 3. Progress Screen
- **ProgressBloc**: Manages historical data and statistics
- **StatsOverview**: Large number displays for key metrics
- **CalendarView**: Interactive calendar showing workout history
- **TrendCharts**: Simple charts showing workout frequency trends
- **AchievementBadges**: Visual rewards for milestones

#### 4. Settings Screen
- **SettingsBloc**: Manages app preferences and data operations
- **SettingsCard**: Reusable card component for settings options
- **DataExportDialog**: Modal for backup and export functionality

### Service Layer

#### WorkoutService
```dart
abstract class WorkoutService {
  Future<List<Workout>> getWorkoutsByCategory(WorkoutCategory category);
  Future<Workout> getRandomWorkout();
  Future<WorkoutSession> startWorkout(String workoutId);
  Future<void> completeWorkout(WorkoutSession session);
  Future<void> pauseWorkout(String sessionId);
  Future<void> resumeWorkout(String sessionId);
}
```

#### ProgressService
```dart
abstract class ProgressService {
  Future<UserProgress> getUserProgress();
  Future<void> updateProgress(WorkoutSession session);
  Future<List<WorkoutSession>> getWorkoutHistory();
  Future<void> resetProgress();
  Future<String> exportProgressData();
}
```

#### StorageService
```dart
abstract class StorageService {
  Future<void> saveWorkoutSession(WorkoutSession session);
  Future<void> saveUserProgress(UserProgress progress);
  Future<UserProgress?> getUserProgress();
  Future<List<WorkoutSession>> getWorkoutSessions();
  Future<void> clearAllData();
}
```

## Data Models

### Exercise Categories
```dart
enum ExerciseCategory {
  fullBody,
  abs,
  legs,
  arms,
  cardio
}
```

### Workout Categories
```dart
enum WorkoutCategory {
  fullBody,
  abs,
  legs,
  random
}
```

### Exercise Data Structure
The app will use the existing Lottie animations:
- burpees.json (Full Body, Cardio)
- crunches.json (Abs)
- hip-rotation.json (Full Body)
- inchworm.json (Full Body)
- jumping-jacks.json (Cardio, Full Body)
- leg-raises.json (Abs)
- lunges.json (Legs)
- push_up.json (Arms, Full Body)
- split-jump.json (Legs, Cardio)
- step-up.json (Legs)
- t-plank.json (Abs, Full Body)
- toe-tap.json (Legs, Cardio)

### Local Storage Schema

#### Hive Boxes
1. **exercises_box**: Stores exercise definitions
2. **workouts_box**: Stores workout templates
3. **sessions_box**: Stores completed workout sessions
4. **progress_box**: Stores user progress data
5. **settings_box**: Stores app preferences

## Error Handling

### Error Types
```dart
abstract class AppError {
  final String message;
  final String code;
}

class StorageError extends AppError {
  // Handle local storage failures
}

class WorkoutError extends AppError {
  // Handle workout-related errors
}

class AnimationError extends AppError {
  // Handle Lottie animation loading errors
}
```

### Error Handling Strategy
1. **Graceful Degradation**: App continues to function even if some features fail
2. **User Feedback**: Clear error messages with actionable solutions
3. **Automatic Recovery**: Retry mechanisms for transient failures
4. **Fallback Content**: Default exercises if Lottie files fail to load
5. **Data Integrity**: Validation and backup mechanisms for user data

### Error Boundaries
- Workout session errors don't crash the entire app
- Animation loading errors show placeholder content
- Storage errors trigger data recovery procedures
- Network-related errors are handled gracefully (though app is offline-first)

## Testing Strategy

### Unit Testing
- **Models**: Test data validation and serialization
- **Services**: Test business logic and data operations
- **BLoCs**: Test state transitions and event handling
- **Utilities**: Test helper functions and calculations

### Widget Testing
- **Screen Components**: Test UI rendering and user interactions
- **Custom Widgets**: Test reusable components in isolation
- **Navigation**: Test screen transitions and routing
- **Animations**: Test Lottie integration and performance

### Integration Testing
- **Workout Flow**: End-to-end workout session testing
- **Data Persistence**: Test data saving and retrieval
- **Progress Tracking**: Test streak calculations and statistics
- **Settings**: Test preference changes and data export

### Performance Testing
- **Animation Performance**: Ensure 60fps during workouts
- **Memory Usage**: Monitor memory consumption during long sessions
- **Storage Performance**: Test large dataset operations
- **App Launch Time**: Ensure sub-2-second startup

## Design System

### Color Palette
```dart
class AppColors {
  // Primary colors
  static const primary = Color(0xFF6B9FE8);      // Calm soft blue
  static const primaryLight = Color(0xFF9BC5F0);  // Light blue accent
  static const secondary = Color(0xFF7FDBDA);     // Light cyan
  static const accent = Color(0xFF98E4D6);        // Mint green
  
  // Neutral colors
  static const background = Color(0xFFFCFCFC);    // Soft white
  static const surface = Color(0xFFFFFFFF);       // Pure white
  static const surfaceVariant = Color(0xFFF5F5F5); // Light grey
  
  // Text colors
  static const textPrimary = Color(0xFF1F2022);   // Dark text
  static const textSecondary = Color(0xFF8F98A3); // Grey text
  static const textTertiary = Color(0xFFB6BDC6);  // Light grey text
  
  // Status colors
  static const success = Color(0xFF4CAF50);       // Success green
  static const warning = Color(0xFFFCB74F);       // Warning orange
  static const error = Color(0xFFF25252);         // Error red
}
```

### Typography
```dart
class AppTextStyles {
  static const headline1 = TextStyle(
    fontSize: 32,
    fontWeight: FontWeight.bold,
    color: AppColors.textPrimary,
  );
  
  static const headline2 = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );
  
  static const body1 = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.normal,
    color: AppColors.textPrimary,
  );
  
  static const caption = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.normal,
    color: AppColors.textSecondary,
  );
}
```

### Component Specifications

#### Cards
- Border radius: 16px
- Elevation: 2-4dp
- Padding: 16-24px
- Background: AppColors.surface
- Shadow: Soft, subtle shadows

#### Buttons
- Primary: Rounded corners (12px), AppColors.primary background
- Secondary: Outlined style with AppColors.primary border
- Floating: Circular, 56dp diameter, soft shadow

#### Progress Indicators
- Circular: 4px stroke width, AppColors.accent color
- Linear: 4px height, rounded ends, AppColors.primary color

## Implementation Phases

### Phase 1: Core Infrastructure
1. Set up new project structure with clean architecture
2. Implement local storage with Hive
3. Create base models and services
4. Set up dependency injection

### Phase 2: UI Foundation
1. Implement design system (colors, typography, components)
2. Create reusable widgets and components
3. Set up navigation structure
4. Implement basic screen layouts

### Phase 3: Workout Engine
1. Create workout service and exercise management
2. Implement Lottie animation integration
3. Build workout session flow
4. Add timer and progress tracking

### Phase 4: Progress & Analytics
1. Implement progress tracking service
2. Create statistics and streak calculations
3. Build progress visualization components
4. Add calendar and history views

### Phase 5: Polish & Optimization
1. Add micro-animations and transitions
2. Optimize performance and memory usage
3. Implement data export functionality
4. Add comprehensive error handling

This design provides a solid foundation for building a modern, offline-first 7-minute workout app that meets all the specified requirements while maintaining high code quality and user experience standards.