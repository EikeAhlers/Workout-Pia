import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/services/streak_service.dart';
import '../../../../domain/repositories/progress_repository.dart';

import '../../../widgets/app_button.dart';

class StreakAdjustmentDialog extends StatefulWidget {
  const StreakAdjustmentDialog({Key? key}) : super(key: key);

  @override
  State<StreakAdjustmentDialog> createState() => _StreakAdjustmentDialogState();
}

class _StreakAdjustmentDialogState extends State<StreakAdjustmentDialog> {
  DateTime _selectedDate = DateTime.now();
  int _previewStreakDays = 1;
  bool _isCalculating = false;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        'Streak anpassen',
        style: AppTextStyles.headline3,
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Lege das Startdatum deiner aktuellen Streak fest. Die Streak wird automatisch basierend auf deinen Workouts ab diesem Datum berechnet.',
            style: AppTextStyles.body2,
          ),

          const SizedBox(height: 16),

          // Date Picker
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.surfaceVariant),
              borderRadius: BorderRadius.circular(8),
            ),
            child: InkWell(
              onTap: _selectDate,
              child: Row(
                children: [
                  Icon(Icons.calendar_today, color: AppColors.primary),
                  const SizedBox(width: 12),
                  Text(
                    '${_selectedDate.day}.${_selectedDate.month}.${_selectedDate.year}',
                    style: AppTextStyles.body1,
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Streak Preview Info
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                if (_isCalculating)
                  SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor:
                          AlwaysStoppedAnimation<Color>(AppColors.primary),
                    ),
                  )
                else
                  Icon(Icons.trending_up, color: AppColors.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _isCalculating
                        ? 'Berechne Streak...'
                        : 'Berechnete Streak: $_previewStreakDays ${_previewStreakDays == 1 ? 'Tag' : 'Tage'}',
                    style: AppTextStyles.body1.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 8),

          Text(
            'Die Streak wird automatisch basierend auf deinen Workouts ab dem Startdatum berechnet.',
            style: AppTextStyles.caption,
          ),
        ],
      ),
      actions: [
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'Abbrechen',
                style: AppTextStyles.button.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ),
            const SizedBox(width: 8),
            AppButton(
              text: 'Speichern',
              onPressed: _saveStreak,
              type: AppButtonType.primary,
              height: 44, // Increased height for better text fit
            ),
          ],
        ),
      ],
    );
  }

  @override
  void initState() {
    super.initState();
    _calculatePreviewStreak();
  }

  void _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: AppColors.surface,
              surface: AppColors.surface,
              onSurface: AppColors.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
      _calculatePreviewStreak();
    }
  }

  void _calculatePreviewStreak() async {
    setState(() {
      _isCalculating = true;
    });

    try {
      final streakService = sl<StreakService>();
      final previewStreak =
          await streakService.previewStreakFromDate(_selectedDate);

      if (mounted) {
        setState(() {
          _previewStreakDays = previewStreak;
          _isCalculating = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _previewStreakDays = 0;
          _isCalculating = false;
        });
      }
    }
  }

  void _saveStreak() async {
    try {
      // Show loading
      Navigator.of(context).pop();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Streak wird angepasst...'),
          backgroundColor: AppColors.primary,
        ),
      );

      // Update streak start date using StreakService
      final streakService = sl<StreakService>();
      await streakService.adjustStreakStartDate(_selectedDate);

      // Update the progress repository to recalculate and save the new streak
      final progressRepository = sl<ProgressRepository>();
      await progressRepository.adjustStreak(_selectedDate, _previewStreakDays);

      // Show success
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              'Streak-Startdatum angepasst! Neue Streak: $_previewStreakDays ${_previewStreakDays == 1 ? 'Tag' : 'Tage'}'),
          backgroundColor: AppColors.success,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Fehler beim Anpassen der Streak: $e'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }
}
