import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../domain/entities/workout_session.dart';
import '../../../widgets/app_button.dart';
import '../../../widgets/app_card.dart';

class DayDetailDialog extends StatelessWidget {
  final DateTime date;
  final List<WorkoutSession> sessions;

  const DayDetailDialog({
    Key? key,
    required this.date,
    required this.sessions,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final dayWorkouts = _getWorkoutsForDay();

    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        width: MediaQuery.of(context).size.width * 0.85,
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.7,
        ),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.2),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: dayWorkouts.isNotEmpty
                    ? AppColors.success.withValues(alpha: 0.05)
                    : AppColors.primary.withValues(alpha: 0.05),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    dayWorkouts.isNotEmpty
                        ? Icons.check_circle
                        : Icons.calendar_today,
                    color: dayWorkouts.isNotEmpty
                        ? AppColors.success
                        : AppColors.primary,
                    size: 24,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _formatDate(date),
                          style: AppTextStyles.headline2.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          dayWorkouts.isNotEmpty
                              ? '${dayWorkouts.length} ${dayWorkouts.length == 1 ? 'Workout' : 'Workouts'} absolviert'
                              : 'Kein Workout an diesem Tag',
                          style: AppTextStyles.body2.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(
                      Icons.close,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),

            // Content
            Flexible(
              child: dayWorkouts.isEmpty
                  ? _buildEmptyState()
                  : _buildWorkoutsList(dayWorkouts),
            ),

            // Actions
            Container(
              padding: const EdgeInsets.all(20),
              child: AppButton(
                text: 'Schließen',
                onPressed: () => Navigator.of(context).pop(),
                type: AppButtonType.primary,
                width: double.infinity,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.fitness_center_outlined,
            size: 64,
            color: AppColors.textTertiary,
          ),
          const SizedBox(height: 16),
          Text(
            'Kein Training',
            style: AppTextStyles.body1.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'An diesem Tag wurde kein Workout absolviert.',
            style: AppTextStyles.body2.copyWith(
              color: AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildWorkoutsList(List<WorkoutSession> workouts) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          const SizedBox(height: 16),

          // Daily Stats
          AppCard(
            child: Row(
              children: [
                Expanded(
                  child: _buildStatItem(
                    'Workouts',
                    '${workouts.length}',
                    Icons.fitness_center,
                    AppColors.primary,
                  ),
                ),
                Expanded(
                  child: _buildStatItem(
                    'Dauer',
                    '${_getTotalDuration(workouts)} Min',
                    Icons.timer,
                    AppColors.accent,
                  ),
                ),
                Expanded(
                  child: _buildStatItem(
                    'Übungen',
                    '${_getTotalExercises(workouts)}',
                    Icons.list,
                    AppColors.success,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Workouts List
          Expanded(
            child: ListView.builder(
              itemCount: workouts.length,
              itemBuilder: (context, index) {
                final workout = workouts[index];
                return _buildWorkoutItem(workout, index + 1);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(
      String label, String value, IconData icon, Color color) {
    return Column(
      children: [
        Icon(
          icon,
          color: color,
          size: 20,
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: AppTextStyles.body1.copyWith(
            color: color,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: AppTextStyles.caption,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildWorkoutItem(WorkoutSession session, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: AppCard(
        child: Row(
          children: [
            // Workout Number
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: session.completed
                    ? AppColors.success.withValues(alpha: 0.1)
                    : AppColors.warning.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Center(
                child: Text(
                  index.toString(),
                  style: AppTextStyles.caption.copyWith(
                    color: session.completed
                        ? AppColors.success
                        : AppColors.warning,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

            const SizedBox(width: 12),

            // Workout Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _formatTime(session.startTime),
                    style: AppTextStyles.body1.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${session.duration.inMinutes} Min • ${session.exerciseProgress.length} Übungen',
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),

            // Status Icon
            Icon(
              session.completed ? Icons.check_circle : Icons.pause_circle,
              color: session.completed ? AppColors.success : AppColors.warning,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  List<WorkoutSession> _getWorkoutsForDay() {
    final targetDay = _getWorkoutDay(date);

    return sessions.where((session) {
      final sessionDay = _getWorkoutDay(session.startTime);
      return sessionDay.isAtSameMomentAs(targetDay);
    }).toList()
      ..sort((a, b) => a.startTime.compareTo(b.startTime));
  }

  int _getTotalDuration(List<WorkoutSession> workouts) {
    return workouts.fold(
        0, (total, workout) => total + workout.duration.inMinutes);
  }

  int _getTotalExercises(List<WorkoutSession> workouts) {
    return workouts.fold<int>(
        0, (total, workout) => total + workout.exerciseProgress.length);
  }

  String _formatDate(DateTime date) {
    const weekdays = [
      'Montag',
      'Dienstag',
      'Mittwoch',
      'Donnerstag',
      'Freitag',
      'Samstag',
      'Sonntag'
    ];
    const months = [
      'Januar',
      'Februar',
      'März',
      'April',
      'Mai',
      'Juni',
      'Juli',
      'August',
      'September',
      'Oktober',
      'November',
      'Dezember'
    ];

    final weekday = weekdays[date.weekday - 1];
    final day = date.day;
    final month = months[date.month - 1];
    final year = date.year;

    return '$weekday, $day. $month $year';
  }

  String _formatTime(DateTime time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  /// Get the workout day for a given DateTime (day resets at 3am)
  DateTime _getWorkoutDay(DateTime dateTime) {
    // If it's before 3am, consider it part of the previous day
    if (dateTime.hour < 3) {
      final previousDay = dateTime.subtract(const Duration(days: 1));
      return DateTime(previousDay.year, previousDay.month, previousDay.day);
    } else {
      return DateTime(dateTime.year, dateTime.month, dateTime.day);
    }
  }
}
