import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

class LinearProgressBar extends StatefulWidget {
  final double progress; // 0.0 to 1.0
  final double height;
  final Color progressColor;
  final Color backgroundColor;
  final Duration animationDuration;
  final BorderRadius? borderRadius;

  const LinearProgressBar({
    Key? key,
    required this.progress,
    this.height = 4.0,
    this.progressColor = AppColors.primary,
    this.backgroundColor = AppColors.surfaceVariant,
    this.animationDuration = const Duration(milliseconds: 300),
    this.borderRadius,
  }) : super(key: key);

  @override
  State<LinearProgressBar> createState() => _LinearProgressBarState();
}

class _LinearProgressBarState extends State<LinearProgressBar>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: widget.animationDuration,
      vsync: this,
    );
    _animation = Tween<double>(
      begin: 0.0,
      end: widget.progress,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
    _animationController.forward();
  }

  @override
  void didUpdateWidget(LinearProgressBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.progress != widget.progress) {
      _animation = Tween<double>(
        begin: _animation.value,
        end: widget.progress,
      ).animate(CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeInOut,
      ));
      _animationController.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: widget.height,
      decoration: BoxDecoration(
        color: widget.backgroundColor,
        borderRadius:
            widget.borderRadius ?? BorderRadius.circular(widget.height / 2),
      ),
      child: AnimatedBuilder(
        animation: _animation,
        builder: (context, child) {
          return FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: _animation.value,
            child: Container(
              decoration: BoxDecoration(
                color: widget.progressColor,
                borderRadius: widget.borderRadius ??
                    BorderRadius.circular(widget.height / 2),
              ),
            ),
          );
        },
      ),
    );
  }
}
