# Requirements Document

## Introduction

FreeFitness has critical UX and logic bugs that need immediate fixing before adding new features. The priority is to fix the pause screen visual issues, correct the streak counter logic bug, and complete the existing challenge integration. After these core fixes, we'll implement essential missing features like the custom workout builder. This spec focuses on fixing what's broken first, then completing what's started.

## Requirements

### Requirement 1

**User Story:** As a FreeFitness user, I want a clean pause screen between exercises, so that I have a professional and distraction-free rest experience.

#### Acceptance Criteria

1. WHEN a regular pause occurs between exercises THEN the system SHALL display a full-screen grey overlay without any boxes or containers
2. WHEN in pause mode THEN the system SHALL show a sleepy emoji (😴) and the remaining time prominently
3. WHEN in pause mode THEN the system SHALL show a preview of the next exercise name
4. WHEN the pause ends THEN the system SHALL smoothly fade transition back to the exercise
5. WHEN user manually pauses during exercise THEN the system SHALL show "PAUSED" text at the top without full overlay

### Requirement 2

**User Story:** As a FreeFitness user, I want the streak adjustment to work correctly, so that my historical achievements remain accurate while allowing me to correct my current streak.

#### Acceptance Criteria

1. WHEN adjusting streak THEN the system SHALL modify only the current streak start date, not the streak value directly
2. WHEN streak start date is changed THEN the system SHALL recalculate current streak based on workout history from that date
3. WHEN the recalculated current streak exceeds best streak THEN best streak SHALL update automatically
4. WHEN the recalculated current streak is lower than best streak THEN best streak SHALL remain unchanged
5. WHEN streak adjustment is saved THEN the new start date SHALL persist and streak calculations SHALL be consistent across app restarts

### Requirement 3

**User Story:** As a FreeFitness user, I want my challenge progress to update automatically when I complete workouts, so that I don't have to manually track my achievements.

#### Acceptance Criteria

1. WHEN a workout session is completed THEN the system SHALL evaluate all active challenges for progress updates
2. WHEN a workout-count challenge exists THEN completing a workout SHALL increment the challenge progress by 1
3. WHEN a streak-based challenge exists THEN the system SHALL update progress based on consecutive workout days
4. WHEN an exercise-count challenge exists THEN the system SHALL add the number of exercises completed to the challenge progress
5. WHEN challenge progress reaches or exceeds the target THEN the challenge SHALL automatically mark as completed with timestamp

### Requirement 4

**User Story:** As a FreeFitness user, I want to build custom workouts from available exercises, so that I can create personalized training routines.

#### Acceptance Criteria

1. WHEN accessing custom workout builder THEN the user SHALL see a list of all available exercises organized by category
2. WHEN building a workout THEN the user SHALL be able to add exercises by tapping them
3. WHEN exercises are added THEN the user SHALL be able to reorder them by drag-and-drop
4. WHEN building a workout THEN the user SHALL be able to set custom duration for each exercise (15-60 seconds)
5. WHEN saving a custom workout THEN it SHALL appear in the home page custom workouts section with a random icon

### Requirement 5

**User Story:** As a FreeFitness user, I want to explore all available exercises in a dedicated library, so that I can learn about different exercises and their benefits.

#### Acceptance Criteria

1. WHEN accessing the exercise library THEN the user SHALL see all exercises organized by category tabs
2. WHEN viewing an exercise THEN the user SHALL see the name, description, instructions, and animation preview
3. WHEN browsing exercises THEN the user SHALL be able to filter by category (Full Body, Abs, Legs, Arms, Cardio)
4. WHEN viewing an exercise THEN the user SHALL see difficulty level and calories burned per minute
5. WHEN in the library THEN the user SHALL be able to add exercises directly to a new custom workout

### Requirement 6

**User Story:** As a FreeFitness user, I want to edit my existing custom workouts, so that I can refine and improve my training routines over time.

#### Acceptance Criteria

1. WHEN viewing a custom workout card THEN the user SHALL see an "Edit" button
2. WHEN editing a custom workout THEN the user SHALL be able to add, remove, and reorder exercises
3. WHEN editing a custom workout THEN the user SHALL be able to modify exercise durations
4. WHEN editing a custom workout THEN the user SHALL be able to rename the workout
5. WHEN saving workout edits THEN the changes SHALL be immediately reflected in the home page

### Requirement 7

**User Story:** As a FreeFitness user, I want to share challenges with friends offline, so that we can compete without requiring internet connectivity.

#### Acceptance Criteria

1. WHEN creating a friend challenge THEN the user SHALL have an option to generate a shareable code
2. WHEN sharing a challenge THEN the system SHALL create a QR code or text code that contains challenge details
3. WHEN receiving a challenge code THEN the user SHALL be able to import it by scanning QR or entering text
4. WHEN importing a challenge THEN it SHALL appear in the friend challenges section with the original creator's name
5. WHEN both users have the same challenge THEN progress SHALL be tracked independently on each device

### Requirement 8

**User Story:** As a FreeFitness user, I want the app to perform well on older devices, so that I can have a smooth experience regardless of my phone's capabilities.

#### Acceptance Criteria

1. WHEN the app detects a low-performance device THEN it SHALL offer a "Performance Mode" in settings
2. WHEN performance mode is enabled THEN complex animations SHALL be reduced or disabled
3. WHEN performance mode is enabled THEN Lottie animations SHALL use optimized frame-based playback
4. WHEN performance mode is enabled THEN gradient backgrounds SHALL be simplified to solid colors
5. WHEN performance mode is enabled THEN the app SHALL maintain full functionality while improving responsiveness

### Requirement 9

**User Story:** As a FreeFitness user, I want to see my workout history in a calendar view, so that I can visualize my training patterns and consistency.

#### Acceptance Criteria

1. WHEN accessing the calendar view in statistics THEN the user SHALL see a monthly calendar grid
2. WHEN viewing the calendar THEN workout days SHALL be highlighted in green, missed days in red, and partial days in yellow
3. WHEN tapping a calendar day THEN the user SHALL see details of workouts completed that day
4. WHEN viewing the calendar THEN the user SHALL be able to navigate between months
5. WHEN viewing the calendar THEN the current streak SHALL be visually highlighted as consecutive green days

### Requirement 10

**User Story:** As a FreeFitness user, I want to earn achievements and badges, so that I feel motivated and rewarded for my consistency and progress.

#### Acceptance Criteria

1. WHEN reaching milestone achievements THEN the user SHALL see a celebration animation and badge notification
2. WHEN earning achievements THEN they SHALL be stored locally and displayed in a dedicated achievements section
3. WHEN viewing achievements THEN the user SHALL see progress toward locked achievements
4. WHEN achievements are earned THEN they SHALL include categories like streaks, workout counts, and challenge completions
5. WHEN sharing achievements THEN the user SHALL be able to generate shareable images or text

### Requirement 11

**User Story:** As a FreeFitness user, I want the existing PayPal donation and app sharing features to work, so that I can support the app and share it with friends.

#### Acceptance Criteria

1. WHEN tapping "App unterstützen" in settings THEN the system SHALL open a functional PayPal donation interface
2. WHEN tapping "App teilen" in settings THEN the system SHALL open native sharing with app store links
3. WHEN donation is completed THEN the user SHALL see a thank you message
4. WHEN sharing the app THEN the message SHALL include app name, description, and store link
5. WHEN store links are not available THEN the system SHALL share app information and "coming soon" message