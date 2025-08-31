import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../domain/entities/exercise.dart';

class CleanPauseOverlay extends StatefulWidget {
  final int remainingSeconds;
  final Exercise nextExercise;
  final bool isManualPause;
  final String? workoutName;
  final bool isVisible;

  const CleanPauseOverlay({
    Key? key,
    required this.remainingSeconds,
    required this.nextExercise,
    this.isManualPause = false,
    this.workoutName,
    this.isVisible = true,
  }) : super(key: key);

  @override
  State<CleanPauseOverlay> createState() => _CleanPauseOverlayState();
}

class _CleanPauseOverlayState extends State<CleanPauseOverlay>
    with SingleTickerProviderStateMixin {
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeInOut,
    ));

    _scaleAnimation = Tween<double>(
      begin: 0.95,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOutBack,
    ));

    if (widget.isVisible) {
      _fadeController.forward();
    }
  }

  @override
  void didUpdateWidget(CleanPauseOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isVisible != oldWidget.isVisible) {
      if (widget.isVisible) {
        _fadeController.forward();
      } else {
        _fadeController.reverse();
      }
    }
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  Future<void> fadeOut() async {
    await _fadeController.reverse();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isManualPause) {
      return _buildManualPauseDisplay();
    } else {
      return _buildRestPauseDisplay();
    }
  }

  Widget _buildManualPauseDisplay() {
    // Simple "PAUSED" text at top without full overlay
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: SafeArea(
        child: AnimatedBuilder(
          animation: _fadeAnimation,
          builder: (context, child) {
            return Opacity(
              opacity: _fadeAnimation.value,
              child: Transform.scale(
                scale: _scaleAnimation.value,
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Center(
                    child: Text(
                      'PAUSED',
                      style: AppTextStyles.headline2.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2,
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildRestPauseDisplay() {
    // Simple full-screen grey overlay - no animation needed since background shows next exercise
    return AnimatedBuilder(
      animation: _fadeAnimation,
      builder: (context, child) {
        return Opacity(
          opacity: _fadeAnimation.value,
          child: Material(
            color: const Color(0xFF2A2A2A).withValues(alpha: 0.5),
            child: const SizedBox.expand(),
          ),
        );
      },
    );
  }
}
