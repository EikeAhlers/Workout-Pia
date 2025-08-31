# Design Document

## Overview

This design addresses the critical fixes and feature completions needed for FreeFitness. The approach prioritizes fixing existing broken functionality before adding new features. The design maintains the existing offline-first architecture while ensuring all components work seamlessly together.

## Architecture

### Core Design Principles

1. **Fix First, Build Second**: Address all existing bugs before implementing new features
2. **Offline-First**: All functionality must work without internet connectivity
3. **Performance-Conscious**: Optimize for older devices and slower hardware
4. **Consistent UX**: Maintain existing design patterns and user flows
5. **Incremental Enhancement**: Build upon existing code structure without major refactoring

### System Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                    Presentation Layer                       │
├─────────────────────────────────────────────────────────────┤
│  Workout Session  │  Challenge System  │  Custom Builder   │
│  - Fixed Pause    │  - Auto Progress   │  - Exercise Lib   │
│  - Clean UI       │  - Integration     │  - Drag & Drop    │
├─────────────────────────────────────────────────────────────┤
│                    Business Logic Layer                     │
├─────────────────────────────────────────────────────────────┤
│  Streak Service   │  Challenge Eval    │  Workout Builder  │
│  - Fixed Logic    │  - Auto Update     │  - Custom Logic   │
│  - Date Based     │  - Progress Track  │  - Validation     │
├─────────────────────────────────────────────────────────────┤
│                    Data Layer (Existing)                    │
├─────────────────────────────────────────────────────────────┤
│  Local Storage    │  Progress Repo     │  Challenge Repo   │
│  - Unchanged      │  - Enhanced        │  - Enhanced       │
└─────────────────────────────────────────────────────────────┘
```

## Components and Interfaces

### 1. Fixed Pause Screen Component

**Purpose**: Replace the current buggy pause screen with a clean, professional interface.

**Design**:
```dart
class CleanPauseOverlay extends StatelessWidget {
  final int remainingSeconds;
  final Exercise nextExercise;
  final bool isManualPause;
  
  // Full-screen grey overlay (Color: 0xFF2A2A2A with 0.95 opacity)
  // Center content: Sleepy emoji, countdown, next exercise preview
  // Smooth fade transitions in/out
}
```

**Key Features**:
- Full-screen overlay without container boxes
- Sleepy emoji (😴) for rest periods
- Next exercise preview with small animation
- Smooth fade transitions
- Different display for manual vs automatic pause

### 2. Fixed Streak Logic Service

**Purpose**: Correct the streak adjustment logic to work with start dates instead of direct values.

**Design**:
```dart
class StreakService {
  // Store streak start date instead of streak value
  DateTime? currentStreakStartDate;
  int bestStreak;
  
  // Calculate current streak from start date + workout history
  int calculateCurrentStreak() {
    if (currentStreakStartDate == null) return 0;
    return _countConsecutiveDaysFromDate(currentStreakStartDate!);
  }
  
  // Adjust streak by changing start date
  void adjustStreakStartDate(DateTime newStartDate) {
    currentStreakStartDate = newStartDate;
    final newCurrentStreak = calculateCurrentStreak();
    if (newCurrentStreak > bestStreak) {
      bestStreak = newCurrentStreak;
    }
  }
}
```

**Key Features**:
- Date-based streak calculation
- Automatic best streak updates
- Persistent start date storage
- Backward compatibility with existing data

### 3. Challenge Integration Service

**Purpose**: Automatically update challenge progress when workouts are completed.

**Design**:
```dart
class ChallengeEvaluationService {
  final ChallengeRepository challengeRepository;
  
  Future<void> evaluateWorkoutCompletion(WorkoutSession session) async {
    final activeChallenges = await challengeRepository.getActiveChallenges();
    
    for (final challenge in activeChallenges) {
      final progressUpdate = _calculateProgressUpdate(challenge, session);
      if (progressUpdate > 0) {
        await challengeRepository.updateChallengeProgress(
          challenge.id, 
          challenge.currentProgress + progressUpdate
        );
      }
    }
  }
  
  int _calculateProgressUpdate(Challenge challenge, WorkoutSession session) {
    switch (challenge.type) {
      case ChallengeType.workoutCount:
        return session.completed ? 1 : 0;
      case ChallengeType.exerciseCount:
        return session.exercisesCompleted.length;
      case ChallengeType.streakDays:
        return _calculateStreakProgress(challenge, session);
    }
  }
}
```

**Integration Points**:
- Hook into workout completion flow
- Update multiple challenges simultaneously
- Handle different challenge types
- Maintain challenge state consistency

### 4. Custom Workout Builder

**Purpose**: Complete the existing custom workout creation functionality.

**Design**:
```dart
class CustomWorkoutBuilder extends StatefulWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column([
        // Exercise Library Section (filterable by category)
        ExerciseLibraryGrid(
          exercises: availableExercises,
          onExerciseSelected: _addToWorkout,
        ),
        
        // Current Workout Section (drag & drop reordering)
        WorkoutBuilderList(
          selectedExercises: currentWorkout,
          onReorder: _reorderExercises,
          onRemove: _removeExercise,
          onDurationChange: _updateExerciseDuration,
        ),
        
        // Save Workout Section
        WorkoutSavePanel(
          onSave: _saveCustomWorkout,
        ),
      ]),
    );
  }
}
```

**Key Features**:
- Exercise library with category filtering
- Drag-and-drop reordering
- Custom exercise durations
- Real-time workout preview
- Random icon assignment

### 5. Exercise Library Component

**Purpose**: Provide a comprehensive view of all available exercises.

**Design**:
```dart
class ExerciseLibrary extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: ExerciseCategory.values.length,
      child: Column([
        // Category Tabs
        TabBar(tabs: _buildCategoryTabs()),
        
        // Exercise Grid per Category
        TabBarView(children: _buildCategoryViews()),
      ]),
    );
  }
  
  Widget _buildExerciseCard(Exercise exercise) {
    return Card(
      child: Column([
        // Lottie Animation Preview
        CachedLottie(asset: exercise.lottieAsset, height: 120),
        
        // Exercise Details
        Text(exercise.name, style: headline),
        Text(exercise.description, style: body),
        Text('${exercise.caloriesPerMinute} cal/min', style: caption),
        
        // Action Buttons
        Row([
          IconButton(icon: Icons.play, onPressed: _previewExercise),
          IconButton(icon: Icons.add, onPressed: _addToWorkout),
        ]),
      ]),
    );
  }
}
```

**Key Features**:
- Category-based organization
- Exercise preview with animations
- Detailed exercise information
- Quick add to workout functionality
- Search and filter capabilities

## Data Models

### Enhanced Challenge Model

```dart
enum ChallengeType {
  workoutCount,    // Count completed workouts
  exerciseCount,   // Count individual exercises
  streakDays,      // Consecutive workout days
  categoryFocus,   // Focus on specific workout category
}

class Challenge {
  final String id;
  final String title;
  final String description;
  final ChallengeType type;
  final int targetValue;
  final int currentProgress;
  final DateTime startDate;
  final DateTime endDate;
  final Map<String, dynamic> metadata; // For challenge-specific data
  
  // Auto-completion logic
  bool get isCompleted => currentProgress >= targetValue;
  double get progressPercentage => currentProgress / targetValue;
}
```

### Custom Workout Model

```dart
class CustomWorkout extends Workout {
  final List<CustomExercise> customExercises;
  final DateTime createdAt;
  final DateTime? lastModified;
  
  // Override exercises to use custom durations
  @override
  List<Exercise> get exercises => customExercises.map((ce) => 
    ce.exercise.copyWith(durationSeconds: ce.customDuration)
  ).toList();
}

class CustomExercise {
  final Exercise exercise;
  final int customDuration; // Override default duration
  final int order;          // Position in workout
}
```

## Error Handling

### Pause Screen Error Recovery

```dart
class PauseScreenErrorHandler {
  static Widget buildFallbackPause() {
    // Simple fallback if overlay fails
    return Container(
      color: Colors.grey[800],
      child: Center(
        child: Column([
          Text('PAUSE', style: largeText),
          CircularProgressIndicator(),
        ]),
      ),
    );
  }
}
```

### Streak Calculation Error Handling

```dart
class StreakCalculationErrorHandler {
  static int safeCalculateStreak(DateTime? startDate, List<WorkoutSession> sessions) {
    try {
      if (startDate == null) return 0;
      return _calculateStreakFromDate(startDate, sessions);
    } catch (e) {
      // Log error and return safe default
      debugPrint('Streak calculation error: $e');
      return 0;
    }
  }
}
```

### Challenge Update Error Handling

```dart
class ChallengeUpdateErrorHandler {
  static Future<void> safeUpdateChallenges(WorkoutSession session) async {
    try {
      await ChallengeEvaluationService.evaluateWorkoutCompletion(session);
    } catch (e) {
      // Log error but don't block workout completion
      debugPrint('Challenge update error: $e');
      // Store failed update for retry later
      await _storeFailedUpdate(session);
    }
  }
}
```

## Testing Strategy

### Unit Tests

1. **Streak Logic Tests**
   - Test streak calculation from various start dates
   - Test best streak update logic
   - Test edge cases (no workouts, future dates)

2. **Challenge Evaluation Tests**
   - Test different challenge type updates
   - Test multiple challenge updates
   - Test challenge completion detection

3. **Custom Workout Tests**
   - Test workout creation and validation
   - Test exercise reordering logic
   - Test custom duration handling

### Integration Tests

1. **Workout Session Integration**
   - Test pause screen display during workouts
   - Test challenge updates after workout completion
   - Test streak updates after workout completion

2. **Custom Workout Integration**
   - Test custom workout creation flow
   - Test custom workout execution
   - Test custom workout editing

### UI Tests

1. **Pause Screen Tests**
   - Test overlay display without boxes
   - Test smooth transitions
   - Test next exercise preview

2. **Builder Interface Tests**
   - Test drag-and-drop functionality
   - Test exercise library filtering
   - Test workout save flow

## Performance Considerations

### Pause Screen Optimization

- Use `AnimatedOpacity` for smooth transitions
- Minimize widget rebuilds during countdown
- Cache next exercise data to avoid lookups

### Challenge Evaluation Optimization

- Batch challenge updates to reduce storage writes
- Use background processing for non-critical updates
- Cache active challenges to avoid repeated queries

### Custom Workout Optimization

- Lazy load exercise animations in library
- Use `ReorderableListView` for efficient drag-and-drop
- Implement pagination for large exercise lists

## Migration Strategy

### Existing Data Compatibility

1. **Streak Data Migration**
   ```dart
   Future<void> migrateStreakData() async {
     final oldStreak = await storage.getInt('current_streak');
     if (oldStreak != null && oldStreak > 0) {
       // Calculate approximate start date from old streak
       final startDate = DateTime.now().subtract(Duration(days: oldStreak - 1));
       await storage.saveString('streak_start_date', startDate.toIso8601String());
     }
   }
   ```

2. **Challenge Data Migration**
   ```dart
   Future<void> migrateChallengeData() async {
     final existingChallenges = await challengeRepository.getAllChallenges();
     for (final challenge in existingChallenges) {
       if (challenge.metadata.isEmpty) {
         // Add default metadata for existing challenges
         final updatedChallenge = challenge.copyWith(
           metadata: {'version': '1.0', 'auto_update': true}
         );
         await challengeRepository.updateChallenge(updatedChallenge);
       }
     }
   }
   ```

### Rollback Strategy

- Maintain backup of critical data before migrations
- Implement feature flags for new functionality
- Provide manual override options for automatic features