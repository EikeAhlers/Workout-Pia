import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../domain/entities/workout_session.dart';
import '../../../widgets/app_card.dart';

class WorkoutCalendar extends StatefulWidget {
  final Map<DateTime, bool> workoutCalendar;
  final List<WorkoutSession> recentSessions;
  final Function(DateTime)? onDayTapped;

  const WorkoutCalendar({
    Key? key,
    required this.workoutCalendar,
    required this.recentSessions,
    this.onDayTapped,
  }) : super(key: key);

  @override
  State<WorkoutCalendar> createState() => _WorkoutCalendarState();
}

class _WorkoutCalendarState extends State<WorkoutCalendar> {
  late DateTime _currentMonth;
  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    _currentMonth = DateTime(DateTime.now().year, DateTime.now().month, 1);
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        children: [
          // Calendar Header
          _buildCalendarHeader(),

          const SizedBox(height: 16),

          // Calendar Grid
          _buildCalendarGrid(),

          const SizedBox(height: 16),

          // Legend
          _buildLegend(),
        ],
      ),
    );
  }

  Widget _buildCalendarHeader() {
    return Row(
      children: [
        Icon(
          Icons.calendar_month,
          color: AppColors.primary,
          size: 20,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            _getMonthYearString(_currentMonth),
            style: AppTextStyles.body1.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),

        // Navigation buttons
        IconButton(
          onPressed: _previousMonth,
          icon: Icon(
            Icons.chevron_left,
            color: AppColors.textSecondary,
          ),
          tooltip: 'Vorheriger Monat',
        ),
        IconButton(
          onPressed: _nextMonth,
          icon: Icon(
            Icons.chevron_right,
            color: AppColors.textSecondary,
          ),
          tooltip: 'Nächster Monat',
        ),
      ],
    );
  }

  Widget _buildCalendarGrid() {
    final daysInMonth =
        DateTime(_currentMonth.year, _currentMonth.month + 1, 0).day;
    final firstDayOfMonth =
        DateTime(_currentMonth.year, _currentMonth.month, 1);
    final firstWeekday = firstDayOfMonth.weekday; // 1 = Monday, 7 = Sunday

    // Calculate total cells needed (including leading empty cells)
    final totalCells = daysInMonth + (firstWeekday - 1);
    final rows = (totalCells / 7).ceil();

    return Column(
      children: [
        // Weekday headers
        _buildWeekdayHeaders(),

        const SizedBox(height: 8),

        // Calendar days
        ...List.generate(rows, (rowIndex) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(
              children: List.generate(7, (colIndex) {
                final cellIndex = rowIndex * 7 + colIndex;
                final dayNumber = cellIndex - (firstWeekday - 1) + 1;

                if (dayNumber < 1 || dayNumber > daysInMonth) {
                  // Empty cell
                  return Expanded(child: Container(height: 32));
                }

                final date = DateTime(
                    _currentMonth.year, _currentMonth.month, dayNumber);
                return Expanded(
                  child: _buildDayCell(date, dayNumber),
                );
              }),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildWeekdayHeaders() {
    const weekdays = ['Mo', 'Di', 'Mi', 'Do', 'Fr', 'Sa', 'So'];

    return Row(
      children: weekdays.map((weekday) {
        return Expanded(
          child: Center(
            child: Text(
              weekday,
              style: AppTextStyles.caption.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildDayCell(DateTime date, int dayNumber) {
    final isToday = _isSameDay(date, DateTime.now());
    final hasWorkout = widget.workoutCalendar[_getWorkoutDay(date)] == true;
    final isCurrentMonth = date.month == _currentMonth.month;
    final isFutureDate = date.isAfter(DateTime.now());

    Color backgroundColor;
    Color textColor;
    Color? borderColor;

    if (!isCurrentMonth || isFutureDate) {
      // Disabled/future dates
      backgroundColor = Colors.transparent;
      textColor = AppColors.textTertiary;
    } else if (hasWorkout) {
      // Workout completed
      backgroundColor = AppColors.success.withValues(alpha: 0.2);
      textColor = AppColors.success;
      borderColor = AppColors.success.withValues(alpha: 0.5);
    } else if (isToday) {
      // Today without workout
      backgroundColor = AppColors.primary.withValues(alpha: 0.1);
      textColor = AppColors.primary;
      borderColor = AppColors.primary.withValues(alpha: 0.5);
    } else {
      // Regular day without workout
      backgroundColor = Colors.transparent;
      textColor = AppColors.textPrimary;
    }

    return GestureDetector(
      onTap: isCurrentMonth && !isFutureDate
          ? () => widget.onDayTapped?.call(date)
          : null,
      child: Container(
        height: 32,
        margin: const EdgeInsets.all(1),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(6),
          border: borderColor != null
              ? Border.all(color: borderColor, width: 1)
              : null,
        ),
        child: Center(
          child: Text(
            dayNumber.toString(),
            style: AppTextStyles.caption.copyWith(
              color: textColor,
              fontWeight:
                  hasWorkout || isToday ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLegend() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildLegendItem(
          AppColors.success,
          'Workout absolviert',
        ),
        _buildLegendItem(
          AppColors.primary,
          'Heute',
        ),
        _buildLegendItem(
          AppColors.textTertiary,
          'Kein Workout',
        ),
      ],
    );
  }

  Widget _buildLegendItem(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(3),
            border: Border.all(
              color: color.withValues(alpha: 0.5),
              width: 1,
            ),
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: AppTextStyles.caption.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  void _previousMonth() {
    setState(() {
      _currentMonth = DateTime(_currentMonth.year, _currentMonth.month - 1, 1);
    });
  }

  void _nextMonth() {
    // Don't allow navigation to future months
    final nextMonth = DateTime(_currentMonth.year, _currentMonth.month + 1, 1);
    final now = DateTime.now();
    final currentMonthStart = DateTime(now.year, now.month, 1);

    if (nextMonth.isBefore(currentMonthStart) ||
        nextMonth.isAtSameMomentAs(currentMonthStart)) {
      setState(() {
        _currentMonth = nextMonth;
      });
    }
  }

  String _getMonthYearString(DateTime date) {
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

    return '${months[date.month - 1]} ${date.year}';
  }

  bool _isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
        date1.month == date2.month &&
        date1.day == date2.day;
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
