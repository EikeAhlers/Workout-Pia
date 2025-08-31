import 'package:flutter/material.dart';
import 'dart:math';

class WorkoutIcons {
  static final List<IconData> _customWorkoutIcons = [
    Icons.fitness_center,
    Icons.sports_gymnastics,
    Icons.directions_run,
    Icons.sports_martial_arts,
    Icons.self_improvement,
    Icons.sports_handball,
    Icons.sports_soccer,
    Icons.sports_basketball,
    Icons.sports_tennis,
    Icons.sports_volleyball,
    Icons.pool,
    Icons.hiking,
    Icons.downhill_skiing,
    Icons.snowboarding,
    Icons.surfing,
    Icons.kayaking,
    Icons.rowing,
    Icons.sports_baseball,
    Icons.sports_cricket,
    Icons.sports_golf,
    Icons.sports_hockey,
    Icons.sports_rugby,
    Icons.sports_football,
    Icons.sports_esports,
    Icons.sports_mma,
    Icons.sports_kabaddi,
    Icons.accessibility_new,
    Icons.airline_seat_legroom_extra,
    Icons.airline_seat_legroom_normal,
    Icons.airline_seat_legroom_reduced,
  ];

  /// Get a consistent random icon for a workout based on its ID
  static IconData getIconForWorkout(String workoutId) {
    final random = Random(workoutId.hashCode);
    return _customWorkoutIcons[random.nextInt(_customWorkoutIcons.length)];
  }

  /// Get a random color for the workout icon
  static Color getColorForWorkout(String workoutId) {
    final colors = [
      Colors.blue,
      Colors.green,
      Colors.orange,
      Colors.purple,
      Colors.red,
      Colors.teal,
      Colors.indigo,
      Colors.pink,
      Colors.amber,
      Colors.cyan,
    ];

    final random = Random(workoutId.hashCode + 1);
    return colors[random.nextInt(colors.length)];
  }
}
