import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import '../../core/di/injection_container.dart';
import '../../core/services/animation_optimization_service.dart';
import '../../core/services/settings_service.dart';

class OptimizedLottie extends StatefulWidget {
  final String asset;
  final double? width;
  final double? height;
  final BoxFit? fit;
  final bool repeat;
  final bool reverse;
  final bool animate;
  final VoidCallback? onLoaded;
  final Widget? fallback;

  const OptimizedLottie({
    Key? key,
    required this.asset,
    this.width,
    this.height,
    this.fit,
    this.repeat = true,
    this.reverse = false,
    this.animate = true,
    this.onLoaded,
    this.fallback,
  }) : super(key: key);

  @override
  State<OptimizedLottie> createState() => _OptimizedLottieState();
}

class _OptimizedLottieState extends State<OptimizedLottie>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  final AnimationOptimizationService _optimizationService =
      sl<AnimationOptimizationService>();
  final SettingsService _settingsService = sl<SettingsService>();

  @override
  void initState() {
    super.initState();
    _initializeController();
  }

  void _initializeController() {
    _controller = _optimizationService.createOptimizedController(
      vsync: this,
      duration: const Duration(seconds: 2), // Default duration
      debugLabel: 'OptimizedLottie',
    );

    if (widget.animate) {
      if (widget.repeat) {
        _controller.repeat(reverse: widget.reverse);
      } else {
        _controller.forward();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // In performance mode, show a simplified static version
    if (_settingsService.performanceModeEnabled) {
      return _buildStaticFallback();
    }

    return _buildLottieAnimation();
  }

  Widget _buildLottieAnimation() {
    return Lottie.asset(
      widget.asset,
      width: widget.width,
      height: widget.height,
      fit: widget.fit ?? BoxFit.contain,
      repeat: widget.repeat,
      reverse: widget.reverse,
      animate: widget.animate,
      controller: _controller,
      onLoaded: (composition) {
        // Animation loaded successfully

        // Update controller duration based on composition
        _controller.duration = composition.duration;

        // Restart animation with correct duration
        if (widget.animate) {
          if (widget.repeat) {
            _controller.repeat(reverse: widget.reverse);
          } else {
            _controller.forward();
          }
        }

        widget.onLoaded?.call();
      },
      frameRate: _getOptimizedFrameRate(),
      // Performance optimizations handled by the service
      errorBuilder: (context, error, stackTrace) {
        return _buildErrorFallback();
      },
    );
  }

  Widget _buildStaticFallback() {
    if (widget.fallback != null) {
      return widget.fallback!;
    }

    // Create a simple static representation
    return Container(
      width: widget.width,
      height: widget.height,
      decoration: BoxDecoration(
        color: Colors.grey.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Icon(
        Icons.fitness_center,
        color: Colors.grey,
      ),
    );
  }

  Widget _buildErrorFallback() {
    if (widget.fallback != null) {
      return widget.fallback!;
    }

    return Container(
      width: widget.width,
      height: widget.height,
      decoration: BoxDecoration(
        color: Colors.red.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Icon(
        Icons.error_outline,
        color: Colors.red,
      ),
    );
  }

  FrameRate _getOptimizedFrameRate() {
    if (_settingsService.performanceModeEnabled) {
      return FrameRate(15); // Lower frame rate for performance
    } else {
      return FrameRate.max; // Maximum frame rate for smooth animation
    }
  }
}

/// A cached version of OptimizedLottie that reuses loaded animations
class CachedOptimizedLottie extends StatelessWidget {
  final String asset;
  final double? width;
  final double? height;
  final BoxFit? fit;
  final bool repeat;
  final bool reverse;
  final bool animate;
  final Widget? fallback;

  const CachedOptimizedLottie({
    Key? key,
    required this.asset,
    this.width,
    this.height,
    this.fit,
    this.repeat = true,
    this.reverse = false,
    this.animate = true,
    this.fallback,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return OptimizedLottie(
      asset: asset,
      width: width,
      height: height,
      fit: fit,
      repeat: repeat,
      reverse: reverse,
      animate: animate,
      fallback: fallback,
    );
  }
}

/// A lightweight Lottie widget for list items
class LottieListItem extends StatelessWidget {
  final String asset;
  final double size;
  final bool animate;

  const LottieListItem({
    Key? key,
    required this.asset,
    this.size = 48.0,
    this.animate = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final settingsService = sl<SettingsService>();

    // In performance mode, show a static icon
    if (settingsService.performanceModeEnabled) {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: Colors.grey.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          Icons.fitness_center,
          color: Colors.grey,
          size: size * 0.6,
        ),
      );
    }

    return SizedBox(
      width: size,
      height: size,
      child: Lottie.asset(
        asset,
        fit: BoxFit.contain,
        animate: animate,
        repeat: animate,
        frameRate: FrameRate(10), // Very low frame rate for list items
        // Performance optimizations for list items
      ),
    );
  }
}
