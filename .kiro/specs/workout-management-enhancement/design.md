# Design Document

## Overview

This design enhances the existing workout app with comprehensive workout management capabilities, including a calendar-based statistics view, custom workout creation, enhanced homepage management, and improved sound effects. The solution builds upon the existing clean architecture with domain entities, repositories, and BLoC pattern while adding new features that integrate seamlessly with the current codebase.

## Architecture

### High-Level Architecture
The enhancement follows the existing clean architecture pattern:
- **Domain Layer**: New entities for custom workouts and calendar data
- **Data Layer**: Enhanced repositories for workout management and calendar data
- **Presentation Layer**: New UI components for calendar view, workout creation, and management
- **Core Layer**: Enhanced sound service and new calendar utilities

### Key Architectural Decisions
1. **Leverage Existing Entities**: Build upon existing `WorkoutSession` and `UserProgress` entities for calendar data
2. **Custom Workout Storage**: Extend current workout system to support user-created workouts
3. **Calendar Integration**: Use existing `workoutCalendar` in `UserProgress` for calendar visualization
4. **Sound Enhancement**: Extend existing `SoundService` with new audio capabilities
5. **Modular UI Components**: Create reusable components for calendar, workout cards, and management interfaces

## Components and Interfaces

### 1. Calendar Statistics Component

#### CalendarView Widget
```dart
class CalendarView extends StatefulWidget {
  final CalendarViewType viewType; // monthly, yearly
  final DateTime selectedDate;
  final Map<DateTime, bool> workoutData;
  final Function(DateTime) onDateSelected;
}
```

#### CalendarController
- Manages calendar state and navigation
- Handles date selection and workout data filtering
- Provides smooth transitions between views

#### Calendar Data Models
```dart
enum CalendarViewType { monthly, yearly }

class CalendarData {
  final DateTime date;
  final bool hasWorkout;
  final List<WorkoutSession> sessions;
}
```

### 2. Custom Workout Creation System

#### CustomWorkoutBuilder
```dart
class CustomWorkoutBuilder extends StatefulWidget {
  final Workout? existingWorkout; // null for new, populated for edit
  final Function(Workout) onSave;
}
```

#### Workout Creation Components
- **ExerciseSelector**: Interface for selecting/creating exercises
- **WorkoutMetadataForm**: Name, description, category input
- **ExerciseSequenceBuilder**: Drag-and-drop exercise ordering
- **DurationSettings**: Exercise and rest period configuration

#### Custom Workout Entity Extension
```dart
class CustomWorkout extends Workout {
  final bool isCustom;
  final DateTime createdAt;
  final DateTime? modifiedAt;
  
  // Additional custom workout specific properties
}
```

### 3. Enhanced Homepage Management

#### WorkoutCardManager
```dart
class WorkoutCardManager extends StatefulWidget {
  final List<Workout> workouts;
  final List<String> workoutOrder;
  final Function(List<String>) onReorder;
  final Function(String) onToggleVisibility;
}
```

#### Workout Management Components
- **DraggableWorkoutCard**: Reorderable workout cards
- **WorkoutOverview**: Grid/list view of all workouts
- **BatchOperations**: Multi-select and batch actions
- **VisibilityToggle**: Show/hide workout cards

#### Workout Order Management
```dart
class WorkoutOrderService {
  Future<List<String>> getWorkoutOrder();
  Future<void> saveWorkoutOrder(List<String> order);
  Future<void> toggleWorkoutVisibility(String workoutId, bool visible);
}
```

### 4. Enhanced Sound System

#### Extended SoundService
```dart
class SoundService {
  // Existing methods...
  
  // New countdown sounds
  Future<void> playCountdownTick(); // 5,4,3,2 seconds
  Future<void> playCountdownFinal(); // 1 second
  Future<void> playTransitionSound(); // Phase transitions
  Future<void> playCompletionFanfare(); // Workout complete
  Future<void> playCustomSound(SoundType type);
}

enum SoundType {
  countdownTick,
  countdownFinal, 
  exerciseTransition,
  restTransition,
  workoutComplete,
  workoutStart,
}
```

## Data Models

### Enhanced Entities

#### CustomWorkout Entity
```dart
class CustomWorkout extends Workout {
  final bool isCustom;
  final DateTime createdAt;
  final DateTime? modifiedAt;
  final String createdBy; // user identifier
  
  const CustomWorkout({
    required super.id,
    required super.name,
    required super.category,
    required super.exercises,
    required super.totalDurationMinutes,
    required super.estimatedCalories,
    required super.description,
    this.isCustom = true,
    required this.createdAt,
    this.modifiedAt,
    this.createdBy = 'user',
  });
}
```

#### WorkoutDisplaySettings
```dart
class WorkoutDisplaySettings {
  final String workoutId;
  final bool isVisible;
  final int displayOrder;
  final bool isFavorite;
  
  const WorkoutDisplaySettings({
    required this.workoutId,
    this.isVisible = true,
    required this.displayOrder,
    this.isFavorite = false,
  });
}
```

#### CalendarWorkoutData
```dart
class CalendarWorkoutData {
  final DateTime date;
  final List<WorkoutSession> completedSessions;
  final int totalCalories;
  final Duration totalDuration;
  
  bool get hasWorkout => completedSessions.isNotEmpty;
  
  const CalendarWorkoutData({
    required this.date,
    required this.completedSessions,
    required this.totalCalories,
    required this.totalDuration,
  });
}
```

### Repository Extensions

#### CustomWorkoutRepository
```dart
abstract class CustomWorkoutRepository {
  Future<List<CustomWorkout>> getCustomWorkouts();
  Future<void> saveCustomWorkout(CustomWorkout workout);
  Future<void> updateCustomWorkout(CustomWorkout workout);
  Future<void> deleteCustomWorkout(String workoutId);
  Future<List<Exercise>> getAvailableExercises();
  Future<void> saveCustomExercise(Exercise exercise);
}
```

#### WorkoutDisplayRepository
```dart
abstract class WorkoutDisplayRepository {
  Future<List<WorkoutDisplaySettings>> getDisplaySettings();
  Future<void> saveDisplaySettings(List<WorkoutDisplaySettings> settings);
  Future<void> updateWorkoutOrder(List<String> workoutIds);
  Future<void> toggleWorkoutVisibility(String workoutId, bool visible);
}
```

## Error Handling

### Custom Workout Creation Errors
- **ValidationError**: Invalid workout data (empty name, no exercises, etc.)
- **DuplicateNameError**: Workout name already exists
- **ExerciseNotFoundError**: Referenced exercise doesn't exist
- **StorageError**: Failed to save/load custom workout data

### Calendar Display Errors
- **DataLoadError**: Failed to load workout session data
- **DateRangeError**: Invalid date range for calendar display
- **CalendarRenderError**: UI rendering issues with large datasets

### Sound System Errors
- **AudioPermissionError**: Device audio permissions denied
- **SoundFileError**: Audio file not found or corrupted
- **AudioDeviceError**: Hardware audio issues

### Error Recovery Strategies
1. **Graceful Degradation**: Show basic functionality when advanced features fail
2. **Retry Mechanisms**: Automatic retry for transient failures
3. **User Feedback**: Clear error messages with actionable solutions
4. **Fallback Options**: Alternative UI/UX when primary features unavailable

## Testing Strategy

### Unit Tests
1. **Domain Logic Tests**
   - Custom workout validation
   - Calendar data processing
   - Sound service functionality
   - Workout ordering algorithms

2. **Repository Tests**
   - Custom workout CRUD operations
   - Display settings persistence
   - Calendar data retrieval
   - Error handling scenarios

### Integration Tests
1. **Workflow Tests**
   - Complete custom workout creation flow
   - Calendar navigation and data display
   - Workout reordering and management
   - Sound effects during workout sessions

2. **Data Persistence Tests**
   - Custom workout storage and retrieval
   - Display settings persistence
   - Calendar data consistency
   - Cross-session data integrity

### Widget Tests
1. **Calendar Components**
   - Monthly/yearly view rendering
   - Date selection interactions
   - Workout indicator display
   - Navigation controls

2. **Workout Management UI**
   - Custom workout creation forms
   - Drag-and-drop reordering
   - Batch operation interfaces
   - Workout card displays

### End-to-End Tests
1. **Complete User Journeys**
   - Create custom workout → Add to homepage → Complete workout → View in calendar
   - Reorder workouts → Verify persistence → Restart app → Verify order maintained
   - Enable/disable sounds → Complete workout → Verify audio behavior

## Implementation Considerations

### Performance Optimizations
1. **Calendar Rendering**: Lazy loading for large date ranges
2. **Workout Lists**: Virtual scrolling for extensive workout collections
3. **Sound Caching**: Pre-load frequently used sound effects
4. **Data Caching**: Cache workout and calendar data for offline access

### Accessibility Features
1. **Calendar Navigation**: Screen reader support for date selection
2. **Sound Alternatives**: Visual indicators for users with hearing impairments
3. **Workout Creation**: Voice input support for exercise descriptions
4. **Color Contrast**: High contrast mode for calendar indicators

### Platform Considerations
1. **iOS/Android Sound APIs**: Platform-specific audio implementations
2. **Calendar Widgets**: Native calendar integration where available
3. **File Storage**: Platform-appropriate storage locations for custom workouts
4. **Permissions**: Handle audio and storage permissions gracefully

### Scalability Considerations
1. **Custom Workout Limits**: Reasonable limits on workout and exercise counts
2. **Calendar Data**: Efficient storage and retrieval for multi-year data
3. **Sound Library**: Modular sound system for easy expansion
4. **UI Performance**: Optimized rendering for large workout collections