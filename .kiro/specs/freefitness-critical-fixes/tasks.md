# Implementation Plan

- [x] 1. Fix pause screen visual bugs




  - Create clean full-screen overlay component without container boxes
  - Implement smooth fade transitions for pause screen entry/exit
  - Add sleepy emoji and next exercise preview to pause display
  - _Requirements: 1.1, 1.2, 1.3, 1.4, 1.5_

- [x] 1.1 Create CleanPauseOverlay widget


  - Write new pause overlay widget with full-screen grey background
  - Remove all container boxes and card elements from pause display
  - Add centered content with sleepy emoji and countdown timer
  - _Requirements: 1.1, 1.2_

- [x] 1.2 Implement pause screen transitions


  - Add AnimatedOpacity for smooth fade in/out effects
  - Create transition controller for pause screen state changes
  - Ensure smooth animation between exercise and pause states
  - _Requirements: 1.4_

- [x] 1.3 Add next exercise preview to pause screen


  - Display next exercise name during rest periods
  - Show small preview animation of upcoming exercise
  - Handle edge case when current exercise is the last one
  - _Requirements: 1.3_

- [x] 1.4 Integrate fixed pause screen into workout session


  - Replace existing pause display with CleanPauseOverlay
  - Maintain different behavior for manual vs automatic pause
  - Test pause screen in various workout scenarios
  - _Requirements: 1.5_



- [x] 2. Fix streak counter logic bug


  - Modify streak system to use start date instead of direct value manipulation
  - Implement date-based streak calculation from workout history
  - Ensure best streak only updates when current streak exceeds it
  - _Requirements: 2.1, 2.2, 2.3, 2.4, 2.5_

- [x] 2.1 Create StreakService with date-based logic


  - Write new StreakService class with start date storage
  - Implement calculateCurrentStreak method using workout history
  - Add adjustStreakStartDate method for streak adjustment
  - _Requirements: 2.1, 2.2_

- [x] 2.2 Implement streak calculation algorithm


  - Write algorithm to count consecutive workout days from start date
  - Handle 3am day boundary logic for workout day calculation
  - Account for gaps in workout history when calculating streaks
  - _Requirements: 2.2_

- [x] 2.3 Update streak adjustment dialog


  - Modify StreakAdjustmentDialog to set start date instead of streak value
  - Add date picker for selecting new streak start date
  - Show calculated current streak preview when date changes
  - _Requirements: 2.1, 2.3_

- [x] 2.4 Migrate existing streak data


  - Write migration function to convert old streak values to start dates
  - Preserve existing best streak values during migration
  - Ensure backward compatibility with existing user data
  - _Requirements: 2.5_

- [x] 3. Complete challenge integration with workout tracking


  - Create ChallengeEvaluationService to auto-update challenge progress
  - Hook challenge evaluation into workout completion flow
  - Implement different challenge type progress calculations
  - _Requirements: 3.1, 3.2, 3.3, 3.4, 3.5_

- [x] 3.1 Create ChallengeEvaluationService


  - Write service class to evaluate workout completion against active challenges
  - Implement progress calculation for different challenge types
  - Add batch update functionality for multiple challenges
  - _Requirements: 3.1_

- [x] 3.2 Implement workout-based challenge updates


  - Add logic to increment workout count challenges when workouts complete
  - Handle partial workout completion scenarios
  - Ensure challenge updates only occur for successfully completed workouts
  - _Requirements: 3.2_

- [x] 3.3 Implement exercise-based challenge updates

  - Count individual exercises completed during workout sessions
  - Update exercise count challenges with accurate exercise totals
  - Handle different exercise types and categories for targeted challenges
  - _Requirements: 3.4_

- [x] 3.4 Implement streak-based challenge updates

  - Calculate consecutive workout days for streak challenges
  - Update streak challenges based on current user streak status
  - Handle streak challenge completion when target days are reached
  - _Requirements: 3.3_

- [x] 3.5 Integrate challenge evaluation into workout flow


  - Hook ChallengeEvaluationService into workout completion process
  - Add error handling for challenge update failures



  - Ensure workout completion is not blocked by challenge update errors
  - _Requirements: 3.5_

- [x] 4. Build custom workout builder interface



  - Create exercise library with category-based organization
  - Implement drag-and-drop workout creation interface
  - Add custom exercise duration settings
  - _Requirements: 4.1, 4.2, 4.3, 4.4, 4.5_

- [x] 4.1 Create ExerciseLibrary widget


  - Build tabbed interface with exercise categories (Full Body, Abs, Legs, Arms, Cardio)
  - Display exercises in grid layout with animations and details
  - Add search and filter functionality for exercise discovery
  - _Requirements: 4.1_

- [x] 4.2 Implement exercise selection and preview

  - Add exercise cards with Lottie animation previews
  - Show exercise details including name, description, and calories
  - Implement tap-to-add functionality for workout building
  - _Requirements: 4.1, 4.2_

- [x] 4.3 Create CustomWorkoutBuilder widget


  - Build main workout builder interface with exercise library and current workout sections
  - Implement ReorderableListView for drag-and-drop exercise reordering
  - Add exercise removal and duration customization controls
  - _Requirements: 4.2, 4.3, 4.4_

- [x] 4.4 Implement custom exercise duration settings

  - Add duration slider/input for each exercise in workout builder
  - Allow per-exercise duration customization (15-60 seconds)
  - Show total workout duration calculation in real-time
  - _Requirements: 4.4_

- [x] 4.5 Add custom workout save and management


  - Implement workout naming and save functionality
  - Generate random icons for custom workouts using existing icon system
  - Integrate saved custom workouts into home page display
  - _Requirements: 4.5_

- [x] 5. Implement custom workout editing functionality


  - Add edit button to existing custom workout cards
  - Create workout editing interface based on workout builder
  - Enable modification of existing custom workouts
  - _Requirements: 5.1, 5.2, 5.3, 5.4, 5.5_

- [x] 5.1 Add edit button to CustomWorkoutCard


  - Modify existing CustomWorkoutCard to include functional edit button
  - Remove placeholder "Coming soon" message and implement actual navigation
  - Add edit icon and proper onEdit callback handling
  - _Requirements: 5.1_


- [x] 5.2 Create CustomWorkoutEditor widget


  - Build editing interface that pre-populates with existing workout data
  - Reuse CustomWorkoutBuilder components for consistent editing experience
  - Load existing exercises, durations, and workout metadata
  - _Requirements: 5.2, 5.3_

- [x] 5.3 Implement workout modification logic

  - Allow adding, removing, and reordering exercises in existing workouts
  - Enable modification of exercise durations and workout name
  - Preserve workout ID and creation date during edits
  - _Requirements: 5.2, 5.3, 5.4_



- [ ] 5.4 Add workout update and save functionality
  - Implement save changes functionality that updates existing workout
  - Add confirmation dialog for destructive changes

  - Update workout modified timestamp when changes are saved
  - _Requirements: 5.5_

- [-] 6. Create exercise library explorer page

  - Build dedicated page for browsing all available exercises
  - Implement category filtering and exercise search
  - Add exercise preview and detailed information display
  - _Requirements: 6.1, 6.2, 6.3, 6.4, 6.5_




- [ ] 6.1 Create ExerciseLibraryPage widget
  - Build full-page exercise library with navigation from settings
  - Implement tabbed interface for exercise categories

  - Add search bar for exercise name and description filtering
  - _Requirements: 6.1, 6.3_


- [ ] 6.2 Implement exercise detail view
  - Create detailed exercise information display with full-screen animation

  - Show exercise instructions, benefits, and difficulty level
  - Add calories per minute and exercise category information
  - _Requirements: 6.2, 6.4_


- [x] 6.3 Add exercise preview functionality

  - Implement exercise animation preview with play/pause controls
  - Show exercise instructions step-by-step during preview
  - Add timer simulation to show exercise duration
  - _Requirements: 6.2_


- [ ] 6.4 Integrate library with workout builder
  - Add "Add to Workout" functionality from exercise library
  - Enable direct navigation from library to workout builder
  - Maintain selected exercises when switching between library and builder
  - _Requirements: 6.5_

- [x] 7. Implement offline friend challenge sharing


  - Create challenge sharing system using QR codes and text codes
  - Enable challenge import functionality for received challenges
  - Build offline friend challenge management
  - _Requirements: 7.1, 7.2, 7.3, 7.4, 7.5_


- [x] 7.1 Create challenge sharing functionality

  - Generate shareable codes containing challenge data
  - Implement QR code generation for easy challenge sharing
  - Add text-based sharing option for manual code entry
  - _Requirements: 7.1, 7.2_


- [x] 7.2 Implement challenge import system

  - Create QR code scanner for importing shared challenges
  - Add manual text input option for challenge codes
  - Validate imported challenge data and handle errors gracefully
  - _Requirements: 7.3_


- [x] 7.3 Build challenge code generation logic

  - Create compact challenge data encoding for sharing
  - Include challenge details, creator name, and validation data
  - Implement challenge code decoding and validation
  - _Requirements: 7.2, 7.4_



- [x] 7.4 Integrate shared challenges into challenge system


  - Add imported challenges to friend challenges section
  - Maintain original creator information for shared challenges
  - Track progress independently for each user with same challenge
  - _Requirements: 7.4, 7.5_

- [-] 8. Optimize app performance for older devices

  - Implement performance mode settings option
  - Reduce animation complexity and optimize rendering
  - Add Lottie animation optimization for low-end devices
  - _Requirements: 8.1, 8.2, 8.3, 8.4, 8.5_


- [x] 8.1 Create performance mode settings

  - Add "Performance Mode" toggle in settings page
  - Detect device performance capabilities automatically


  - Store performance mode preference in user settings
  - _Requirements: 8.1_


- [x] 8.2 Implement animation optimization




  - Reduce complex animations when performance mode is enabled
  - Use simplified transitions and effects for low-end devices
  - Maintain functionality while improving responsiveness
  - _Requirements: 8.2_




- [ ] 8.3 Optimize Lottie animation playback



  - Implement frame-based animation playback for performance mode
  - Cache animation frames to reduce CPU usage
  - Add fallback static images when animations fail
  - _Requirements: 8.3_


- [ ] 8.4 Simplify visual effects for performance
  - Replace gradient backgrounds with solid colors in performance mode
  - Reduce shadow effects and complex visual elements
  - Optimize widget rebuilds and rendering performance
  - _Requirements: 8.4_


- [ ] 9. Add calendar view to statistics page
  - Create monthly calendar widget showing workout history
  - Implement day highlighting based on workout completion
  - Add detailed day view with workout information
  - _Requirements: 9.1, 9.2, 9.3, 9.4, 9.5_


- [x] 9.1 Create WorkoutCalendar widget



  - Build monthly calendar grid with workout day highlighting
  - Use green for workout days, red for missed days, yellow for partial
  - Implement month navigation with previous/next controls
  - _Requirements: 9.1, 9.2_

- [x] 9.2 Implement day detail functionality

  - Add tap handling for calendar days to show workout details
  - Display completed workouts, duration, and exercises for selected day
  - Show streak information and daily statistics


  - _Requirements: 9.3_


- [ ] 9.3 Add calendar data integration
  - Connect calendar to existing workout history data
  - Calculate daily workout status from workout sessions
  - Handle timezone and day boundary logic consistently
  - _Requirements: 9.2_



- [x] 9.4 Integrate calendar into statistics page

  - Add calendar view as new section in progress/statistics page
  - Implement smooth navigation between calendar and other statistics


  - Maintain existing statistics functionality alongside calendar
  - _Requirements: 9.4, 9.5_

- [x] 10. Create achievements and badges system



  - Design achievement categories and milestone definitions
  - Implement achievement tracking and notification system
  - Build achievements display interface


  - _Requirements: 10.1, 10.2, 10.3, 10.4, 10.5_


- [x] 10.1 Define achievement system architecture



  - Create Achievement entity with categories and progress tracking
  - Define milestone achievements for streaks, workouts, and challenges
  - Implement achievement evaluation logic for different trigger events
  - _Requirements: 10.4_

- [ ] 10.2 Create achievement tracking service
  - Build AchievementService to monitor user progress against achievements
  - Hook achievement evaluation into workout completion and streak updates
  - Implement achievement unlock detection and notification triggering
  - _Requirements: 10.1_

- [ ] 10.3 Implement achievement notification system
  - Create celebration animations for achievement unlocks
  - Design achievement badge display with visual feedback
  - Add achievement notification queue for multiple simultaneous unlocks
  - _Requirements: 10.1_

- [ ] 10.4 Build achievements display interface
  - Create achievements page showing earned and locked achievements
  - Display progress toward locked achievements with progress bars
  - Organize achievements by category (streaks, workouts, challenges)
  - _Requirements: 10.2, 10.3_

- [ ] 10.5 Add achievement sharing functionality
  - Generate shareable achievement images or text
  - Implement social sharing options for achievement celebrations
  - Create achievement summary for sharing milestones
  - _Requirements: 10.5_

