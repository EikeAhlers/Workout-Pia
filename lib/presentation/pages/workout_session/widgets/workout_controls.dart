import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class WorkoutControls extends StatelessWidget {
  final bool isPaused;
  final bool canGoBack;
  final bool canGoForward;
  final bool isLastExercise;
  final VoidCallback onPlayPause;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onExit;
  final VoidCallback? onComplete;

  const WorkoutControls({
    Key? key,
    required this.isPaused,
    required this.canGoBack,
    required this.canGoForward,
    this.isLastExercise = false,
    required this.onPlayPause,
    required this.onPrevious,
    required this.onNext,
    required this.onExit,
    this.onComplete,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Calculate available width for buttons
          final availableWidth =
              constraints.maxWidth - 32; // Account for padding
          final buttonSpacing = 8.0;
          final totalSpacing = buttonSpacing * 4; // 4 spaces between 5 buttons
          final availableForButtons = availableWidth - totalSpacing;

          // Adjust button sizes based on available space
          double buttonSize = 48;
          double playButtonSize = 64;

          if (availableForButtons < (48 * 4 + 64)) {
            // Scale down if not enough space
            final scaleFactor = availableForButtons / (48 * 4 + 64);
            buttonSize = (48 * scaleFactor).clamp(32, 48);
            playButtonSize = (64 * scaleFactor).clamp(40, 64);
          }

          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              // Exit Button
              Flexible(
                child: _buildControlButton(
                  icon: Icons.close,
                  onPressed: onExit,
                  backgroundColor: AppColors.error,
                  size: buttonSize,
                ),
              ),

              // Previous Button
              Flexible(
                child: _buildControlButton(
                  icon: Icons.skip_previous,
                  onPressed: canGoBack ? onPrevious : null,
                  backgroundColor: canGoBack
                      ? AppColors.secondary
                      : AppColors.surfaceVariant,
                  foregroundColor:
                      canGoBack ? AppColors.surface : AppColors.textTertiary,
                  size: buttonSize,
                ),
              ),

              // Play/Pause Button
              Flexible(
                child: _buildControlButton(
                  icon: isPaused ? Icons.play_arrow : Icons.pause,
                  onPressed: onPlayPause,
                  backgroundColor: AppColors.primary,
                  size: playButtonSize,
                  iconSize: playButtonSize * 0.5,
                ),
              ),

              // Next Button
              Flexible(
                child: _buildControlButton(
                  icon: Icons.skip_next,
                  onPressed: canGoForward ? onNext : null,
                  backgroundColor: canGoForward
                      ? AppColors.secondary
                      : AppColors.surfaceVariant,
                  foregroundColor:
                      canGoForward ? AppColors.surface : AppColors.textTertiary,
                  size: buttonSize,
                ),
              ),

              // Complete Button (always visible - completes full workout)
              Flexible(
                child: _buildControlButton(
                  icon: Icons.check,
                  onPressed: onComplete,
                  backgroundColor: AppColors.success,
                  size: buttonSize,
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required VoidCallback? onPressed,
    required Color backgroundColor,
    Color? foregroundColor,
    double size = 48,
    double? iconSize,
  }) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: backgroundColor,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: backgroundColor.withValues(alpha: 0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(size / 2),
          child: Center(
            child: Icon(
              icon,
              color: foregroundColor ?? AppColors.surface,
              size: iconSize ?? (size * 0.4),
            ),
          ),
        ),
      ),
    );
  }
}
