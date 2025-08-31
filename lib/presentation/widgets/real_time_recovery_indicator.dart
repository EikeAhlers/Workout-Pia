import 'package:flutter/material.dart';
import 'dart:math' as math;

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

/// Real-time recovery indicator with animated progress and pulse effects
class RealTimeRecoveryIndicator extends StatefulWidget {
  final double recoveryPercentage;
  final String muscleGroupName;
  final Duration? estimatedRecoveryTime;
  final bool isRecovering;
  final Color? customColor;
  final double size;
  final bool showLabel;
  final bool showPulse;

  const RealTimeRecoveryIndicator({
    Key? key,
    required this.recoveryPercentage,
    required this.muscleGroupName,
    this.estimatedRecoveryTime,
    this.isRecovering = true,
    this.customColor,
    this.size = 80.0,
    this.showLabel = true,
    this.showPulse = true,
  }) : super(key: key);

  @override
  State<RealTimeRecoveryIndicator> createState() =>
      _RealTimeRecoveryIndicatorState();
}

class _RealTimeRecoveryIndicatorState extends State<RealTimeRecoveryIndicator>
    with TickerProviderStateMixin {
  late AnimationController _progressController;
  late AnimationController _pulseController;
  late AnimationController _colorController;

  late Animation<double> _progressAnimation;
  late Animation<double> _pulseAnimation;
  late Animation<Color?> _colorAnimation;

  Color _previousColor = AppColors.primary;

  @override
  void initState() {
    super.initState();

    _progressController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );

    _colorController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _progressAnimation = Tween<double>(
      begin: 0.0,
      end: widget.recoveryPercentage / 100.0,
    ).animate(CurvedAnimation(
      parent: _progressController,
      curve: Curves.easeOutCubic,
    ));

    _pulseAnimation = Tween<double>(
      begin: 1.0,
      end: 1.15,
    ).animate(CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    ));

    final currentColor =
        widget.customColor ?? _getRecoveryColor(widget.recoveryPercentage);
    _colorAnimation = ColorTween(
      begin: _previousColor,
      end: currentColor,
    ).animate(CurvedAnimation(
      parent: _colorController,
      curve: Curves.easeInOut,
    ));

    _startAnimations();
  }

  @override
  void didUpdateWidget(RealTimeRecoveryIndicator oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.recoveryPercentage != widget.recoveryPercentage) {
      _updateProgress();
    }
  }

  void _startAnimations() {
    _progressController.forward();
    _colorController.forward();

    if (widget.showPulse && widget.isRecovering) {
      _pulseController.repeat(reverse: true);
    }
  }

  void _updateProgress() {
    final newColor =
        widget.customColor ?? _getRecoveryColor(widget.recoveryPercentage);

    _colorAnimation = ColorTween(
      begin: _previousColor,
      end: newColor,
    ).animate(CurvedAnimation(
      parent: _colorController,
      curve: Curves.easeInOut,
    ));

    _progressAnimation = Tween<double>(
      begin: _progressAnimation.value,
      end: widget.recoveryPercentage / 100.0,
    ).animate(CurvedAnimation(
      parent: _progressController,
      curve: Curves.easeOutCubic,
    ));

    _previousColor = newColor;
    _progressController.reset();
    _colorController.reset();
    _progressController.forward();
    _colorController.forward();
  }

  @override
  void dispose() {
    _progressController.dispose();
    _pulseController.dispose();
    _colorController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([
        _progressAnimation,
        _pulseAnimation,
        _colorAnimation,
      ]),
      builder: (context, child) {
        final currentColor = _colorAnimation.value ?? AppColors.primary;

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Circular Progress Indicator
            Transform.scale(
              scale: widget.showPulse && widget.isRecovering
                  ? _pulseAnimation.value
                  : 1.0,
              child: Container(
                width: widget.size,
                height: widget.size,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: currentColor.withValues(alpha: 0.3),
                      blurRadius: 12,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Background circle
                    Container(
                      width: widget.size,
                      height: widget.size,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.surfaceVariant.withValues(alpha: 0.3),
                      ),
                    ),

                    // Progress circle
                    SizedBox(
                      width: widget.size,
                      height: widget.size,
                      child: CircularProgressIndicator(
                        value: _progressAnimation.value,
                        strokeWidth: 6,
                        backgroundColor:
                            AppColors.surfaceVariant.withValues(alpha: 0.3),
                        valueColor: AlwaysStoppedAnimation<Color>(currentColor),
                        strokeCap: StrokeCap.round,
                      ),
                    ),

                    // Center content
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Recovery percentage
                        Text(
                          '${(widget.recoveryPercentage).round()}%',
                          style: AppTextStyles.body1.copyWith(
                            fontWeight: FontWeight.bold,
                            color: currentColor,
                            fontSize: widget.size * 0.2,
                          ),
                        ),

                        // Recovery status icon
                        Icon(
                          _getRecoveryIcon(widget.recoveryPercentage),
                          color: currentColor,
                          size: widget.size * 0.15,
                        ),
                      ],
                    ),

                    // Animated recovery particles (for high recovery)
                    if (widget.recoveryPercentage >= 80 && widget.isRecovering)
                      ..._buildRecoveryParticles(currentColor),
                  ],
                ),
              ),
            ),

            if (widget.showLabel) ...[
              const SizedBox(height: 8),

              // Muscle group name
              Text(
                widget.muscleGroupName,
                style: AppTextStyles.caption.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),

              // Estimated recovery time
              if (widget.estimatedRecoveryTime != null) ...[
                const SizedBox(height: 4),
                Text(
                  _formatRecoveryTime(widget.estimatedRecoveryTime!),
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.textSecondary,
                    fontSize: 10,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],

              // Recovery status text
              Text(
                _getRecoveryStatusText(widget.recoveryPercentage),
                style: AppTextStyles.caption.copyWith(
                  color: currentColor,
                  fontWeight: FontWeight.w500,
                  fontSize: 10,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ],
        );
      },
    );
  }

  List<Widget> _buildRecoveryParticles(Color color) {
    return List.generate(6, (index) {
      final angle = (index * 60.0) * (math.pi / 180.0);
      final radius = widget.size * 0.4;

      return Positioned(
        left: widget.size / 2 + math.cos(angle) * radius - 3,
        top: widget.size / 2 + math.sin(angle) * radius - 3,
        child: AnimatedBuilder(
          animation: _pulseController,
          builder: (context, child) {
            return Transform.scale(
              scale: _pulseAnimation.value * 0.8,
              child: Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: color.withValues(alpha: 0.6),
                  boxShadow: [
                    BoxShadow(
                      color: color.withValues(alpha: 0.3),
                      blurRadius: 4,
                      spreadRadius: 1,
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      );
    });
  }

  Color _getRecoveryColor(double percentage) {
    if (percentage >= 90) {
      return const Color(0xFF4CAF50); // Bright Green - Fully recovered
    } else if (percentage >= 75) {
      return const Color(0xFF8BC34A); // Light Green - Well recovered
    } else if (percentage >= 60) {
      return const Color(0xFFCDDC39); // Lime - Good recovery
    } else if (percentage >= 45) {
      return const Color(0xFFFFC107); // Yellow - Moderate recovery
    } else if (percentage >= 30) {
      return const Color(0xFFFF9800); // Orange - Low recovery
    } else if (percentage >= 15) {
      return const Color(0xFFFF5722); // Deep Orange - Poor recovery
    } else {
      return const Color(0xFFF44336); // Red - Exhausted
    }
  }

  IconData _getRecoveryIcon(double percentage) {
    if (percentage >= 80) {
      return Icons.flash_on; // Ready for intense training
    } else if (percentage >= 60) {
      return Icons.trending_up; // Good for moderate training
    } else if (percentage >= 40) {
      return Icons.schedule; // Needs more time
    } else if (percentage >= 20) {
      return Icons.warning; // Caution needed
    } else {
      return Icons.block; // Should not train
    }
  }

  String _getRecoveryStatusText(double percentage) {
    if (percentage >= 90) {
      return 'Vollständig erholt';
    } else if (percentage >= 75) {
      return 'Gut erholt';
    } else if (percentage >= 60) {
      return 'Mäßig erholt';
    } else if (percentage >= 45) {
      return 'In Erholung';
    } else if (percentage >= 30) {
      return 'Ermüdet';
    } else if (percentage >= 15) {
      return 'Stark ermüdet';
    } else {
      return 'Erschöpft';
    }
  }

  String _formatRecoveryTime(Duration duration) {
    if (duration.inHours > 24) {
      final days = duration.inDays;
      return '${days}d ${duration.inHours % 24}h';
    } else if (duration.inHours > 0) {
      return '${duration.inHours}h ${duration.inMinutes % 60}m';
    } else {
      return '${duration.inMinutes}m';
    }
  }
}
