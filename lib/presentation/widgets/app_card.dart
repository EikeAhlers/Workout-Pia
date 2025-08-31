import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/di/injection_container.dart';
import '../../core/services/animation_optimization_service.dart';

class AppCard extends StatefulWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double? width;
  final double? height;
  final VoidCallback? onTap;
  final Color? backgroundColor;
  final double borderRadius;
  final bool elevated;

  const AppCard({
    Key? key,
    required this.child,
    this.padding,
    this.margin,
    this.width,
    this.height,
    this.onTap,
    this.backgroundColor,
    this.borderRadius = 20.0, // Larger radius for modern look
    this.elevated = true,
  }) : super(key: key);

  @override
  State<AppCard> createState() => _AppCardState();
}

class _AppCardState extends State<AppCard> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _elevationAnimation;
  final AnimationOptimizationService _optimizationService =
      sl<AnimationOptimizationService>();

  @override
  void initState() {
    super.initState();
    _animationController = _optimizationService.createOptimizedController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );

    _scaleAnimation = _optimizationService.createOptimizedTween<double>(
      controller: _animationController,
      begin: 1.0,
      end: 0.98,
      curve: Curves.easeInOut,
    );

    _elevationAnimation = _optimizationService.createOptimizedTween<double>(
      controller: _animationController,
      begin: 1.0,
      end: 0.5,
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final useComplexAnimations =
        _optimizationService.shouldUseComplexAnimations();
    final useShadows = _optimizationService.shouldUseShadows();

    return Container(
      width: widget.width,
      height: widget.height,
      margin: widget.margin,
      child: useComplexAnimations
          ? AnimatedBuilder(
              animation: _animationController,
              builder: (context, child) {
                return Transform.scale(
                  scale: _scaleAnimation.value,
                  child: _buildCardContent(useShadows),
                );
              },
            )
          : _buildCardContent(useShadows),
    );
  }

  Widget _buildCardContent(bool useShadows) {
    return Container(
      decoration: _optimizationService.getOptimizedDecoration(
        color: widget.backgroundColor ?? AppColors.surface,
        borderRadius: BorderRadius.circular(widget.borderRadius),
        boxShadow: widget.elevated && useShadows
            ? [
                BoxShadow(
                  color: AppColors.shadowMedium,
                  blurRadius: 12 *
                      (_optimizationService.shouldUseComplexAnimations()
                          ? _elevationAnimation.value
                          : 1.0),
                  offset: Offset(
                      0,
                      4 *
                          (_optimizationService.shouldUseComplexAnimations()
                              ? _elevationAnimation.value
                              : 1.0)),
                  spreadRadius: 0,
                ),
                BoxShadow(
                  color: AppColors.shadowLight,
                  blurRadius: 6 *
                      (_optimizationService.shouldUseComplexAnimations()
                          ? _elevationAnimation.value
                          : 1.0),
                  offset: Offset(
                      0,
                      2 *
                          (_optimizationService.shouldUseComplexAnimations()
                              ? _elevationAnimation.value
                              : 1.0)),
                  spreadRadius: 0,
                ),
              ]
            : null,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: widget.onTap,
          onTapDown: widget.onTap != null &&
                  _optimizationService.shouldUseComplexAnimations()
              ? (_) => _animationController.forward()
              : null,
          onTapUp: widget.onTap != null &&
                  _optimizationService.shouldUseComplexAnimations()
              ? (_) => _animationController.reverse()
              : null,
          onTapCancel: widget.onTap != null &&
                  _optimizationService.shouldUseComplexAnimations()
              ? () => _animationController.reverse()
              : null,
          borderRadius: BorderRadius.circular(widget.borderRadius),
          child: Container(
            padding: widget.padding ?? const EdgeInsets.all(24.0),
            child: widget.child,
          ),
        ),
      ),
    );
  }
}
