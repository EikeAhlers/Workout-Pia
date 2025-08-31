# Implementation Plan

- [ ] 1. Enhance sound system with new audio capabilities
  - Extend SoundService class with new sound methods for countdown, transitions, and completion
  - Add SoundType enum to categorize different audio events
  - Implement platform-specific sound loading and caching mechanisms
  - _Requirements: 4.1, 4.2, 4.3, 4.4, 4.5, 4.6, 4.7_

- [ ] 2. Create custom workout data models and entities
  - [ ] 2.1 Create CustomWorkout entity extending base Workout class
    - Implement CustomWorkout class with additional fields for creation date, modification date, and custom flag
    - Add JSON serialization/deserialization methods for persistence
    - Create factory methods and copyWith functionality
    - _Requirements: 2.2, 2.5, 2.6_

  - [ ] 2.2 Create WorkoutDisplaySettings entity for homepage management
    - Implement WorkoutDisplaySettings class with visibility, order, and favorite properties
    - Add methods for managing display preferences and ordering
    - Create JSON persistence methods for settings storage
    - _Requirements: 3.1, 3.2, 3.5, 3.6, 3.7_

  - [ ] 2.3 Create CalendarWorkoutData entity for statistics display
    - Implement CalendarWorkoutData class to aggregate daily workout information
    - Add computed properties for workout indicators and summary data
    - Create methods for date-based workout data filtering and grouping
    - _Requirements: 1.1, 1.2, 1.5_

- [ ] 3. Implement custom workout repository layer
  - [ ] 3.1 Create CustomWorkoutRepository interface and implementation
    - Define abstract repository interface for custom workout CRUD operations
    - Implement concrete repository using local storage (SharedPreferences/Hive)
    - Add methods for workout validation and duplicate name checking
    - _Requirements: 2.2, 2.5, 2.6, 2.7_

  - [ ] 3.2 Create WorkoutDisplayRepository for homepage management
    - Implement repository for storing and retrieving workout display settings
    - Add methods for reordering workouts and managing visibility preferences
    - Create batch operations for multiple workout management
    - _Requirements: 3.3, 3.4, 3.5, 3.6, 3.7_

  - [ ] 3.3 Enhance existing repositories for calendar data
    - Extend UserProgressRepository to support calendar data queries
    - Add methods for retrieving workout sessions by date ranges
    - Implement efficient data aggregation for monthly/yearly views
    - _Requirements: 1.1, 1.3, 1.4, 1.6_

- [ ] 4. Create custom workout creation UI components
  - [ ] 4.1 Build CustomWorkoutBuilder main widget
    - Create stateful widget for custom workout creation and editing
    - Implement form validation and error handling
    - Add navigation and save/cancel functionality
    - _Requirements: 2.1, 2.2, 2.3, 2.7_

  - [ ] 4.2 Create ExerciseSelector component
    - Build widget for selecting exercises from available library
    - Implement search and filtering functionality for exercise selection
    - Add ability to create new custom exercises inline
    - _Requirements: 2.3, 2.4_

  - [ ] 4.3 Build ExerciseSequenceBuilder for workout ordering
    - Create drag-and-drop interface for exercise ordering
    - Implement duration and rest period configuration for each exercise
    - Add visual feedback for reordering operations
    - _Requirements: 2.3, 2.4_

  - [ ] 4.4 Create WorkoutMetadataForm for basic workout information
    - Build form fields for workout name, description, and category
    - Implement real-time validation and error display
    - Add estimated duration and calorie calculation
    - _Requirements: 2.2, 2.5_

- [ ] 5. Implement calendar statistics view
  - [ ] 5.1 Create CalendarView main widget with monthly/yearly modes
    - Build calendar widget supporting both monthly and yearly display modes
    - Implement date navigation controls and view switching
    - Add workout completion indicators (green dots) for successful workout days
    - _Requirements: 1.1, 1.2, 1.3, 1.4_

  - [ ] 5.2 Build CalendarController for state management
    - Create BLoC/Cubit for managing calendar state and data loading
    - Implement date selection handling and workout data filtering
    - Add smooth transitions between different calendar views
    - _Requirements: 1.6, 1.7_

  - [ ] 5.3 Create workout detail popup for calendar dates
    - Build modal/popup showing workout details when date is tapped
    - Display list of completed workouts, duration, and calories burned
    - Add navigation to detailed workout session information
    - _Requirements: 1.5_

- [ ] 6. Enhance homepage with workout management features
  - [ ] 6.1 Create DraggableWorkoutCard component
    - Build workout card widget with drag-and-drop reordering capability
    - Implement visual feedback during drag operations
    - Add long-press context menu for additional actions
    - _Requirements: 3.1, 3.3, 3.4_

  - [ ] 6.2 Build WorkoutCardManager for homepage layout
    - Create container widget managing all workout cards display
    - Implement reordering logic and persistence of new order
    - Add batch selection and operations functionality
    - _Requirements: 3.2, 3.3, 3.5, 3.8_

  - [ ] 6.3 Create WorkoutOverview management interface
    - Build comprehensive workout management screen accessible from settings
    - Implement grid/list view toggle for workout display
    - Add search and filtering capabilities for large workout collections
    - _Requirements: 3.7, 3.6_

- [ ] 7. Integrate custom workouts into settings page
  - [ ] 7.1 Add custom workout creation entry point in settings
    - Create "Create Custom Workout" button/menu item in settings page
    - Implement navigation to custom workout creation flow
    - Add management options for existing custom workouts
    - _Requirements: 2.1, 2.7_

  - [ ] 7.2 Build custom workout management list in settings
    - Create list view showing all user-created custom workouts
    - Add edit, duplicate, and delete actions for each custom workout
    - Implement confirmation dialogs for destructive operations
    - _Requirements: 2.7, 3.8_

- [ ] 8. Update statistics page with calendar integration
  - [ ] 8.1 Replace existing statistics with calendar view
    - Integrate CalendarView as primary statistics display
    - Maintain existing progress metrics alongside calendar
    - Add view toggle between calendar and traditional statistics
    - _Requirements: 1.1, 1.2_

  - [ ] 8.2 Add calendar navigation and controls
    - Implement month/year navigation controls
    - Add today button for quick navigation to current date
    - Create view mode toggle (monthly/yearly) with smooth transitions
    - _Requirements: 1.3, 1.4, 1.6_

- [ ] 9. Enhance workout session with improved sound effects
  - [ ] 9.1 Update WorkoutSessionBloc with new sound integration
    - Integrate enhanced SoundService into workout session management
    - Add sound effect triggers for different workout phases and events
    - Implement countdown sound sequence for final 5 seconds
    - _Requirements: 4.1, 4.2, 4.3_

  - [ ] 9.2 Update exercise display with sound-synchronized visual effects
    - Enhance countdown visual indicators to sync with audio cues
    - Add visual feedback for sound events (for accessibility)
    - Implement smooth animations coordinated with sound timing
    - _Requirements: 4.4, 4.7_

- [ ] 10. Create comprehensive testing suite
  - [ ] 10.1 Write unit tests for new domain entities and repositories
    - Test CustomWorkout entity validation and serialization
    - Test repository CRUD operations and error handling
    - Test calendar data processing and aggregation logic
    - _Requirements: All requirements - validation_

  - [ ] 10.2 Write widget tests for new UI components
    - Test calendar view rendering and interaction
    - Test custom workout creation form validation and submission
    - Test drag-and-drop reordering functionality
    - _Requirements: All requirements - UI validation_

  - [ ] 10.3 Create integration tests for complete workflows
    - Test end-to-end custom workout creation and usage
    - Test calendar data consistency across app sessions
    - Test sound effects integration during workout sessions
    - _Requirements: All requirements - workflow validation_

- [ ] 11. Update dependency injection and app initialization
  - [ ] 11.1 Register new services and repositories in DI container
    - Add CustomWorkoutRepository to dependency injection setup
    - Register WorkoutDisplayRepository and enhanced SoundService
    - Update existing service registrations with new dependencies
    - _Requirements: All requirements - infrastructure_

  - [ ] 11.2 Update app initialization with new data migration
    - Add migration logic for existing workout data to new format
    - Initialize default display settings for existing workouts
    - Ensure backward compatibility with existing user data
    - _Requirements: 3.1, 3.2, 3.5_

- [ ] 12. Polish and optimize performance
  - [ ] 12.1 Implement performance optimizations for large datasets
    - Add lazy loading for calendar views with extensive date ranges
    - Implement virtual scrolling for large workout collections
    - Optimize sound effect loading and caching
    - _Requirements: 1.6, 3.7_

  - [ ] 12.2 Add accessibility features and improvements
    - Implement screen reader support for calendar navigation
    - Add high contrast mode for calendar workout indicators
    - Create alternative visual cues for sound effects
    - _Requirements: All requirements - accessibility_