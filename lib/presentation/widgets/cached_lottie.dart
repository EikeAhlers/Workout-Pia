import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import '../../core/di/injection_container.dart';
import '../../core/services/animation_optimization_service.dart';

class CachedLottie extends StatefulWidget {
  final String asset;
  final BoxFit fit;
  final bool repeat;
  final double? width;
  final double? height;
  final bool isPaused;

  const CachedLottie({
    Key? key,
    required this.asset,
    this.fit = BoxFit.contain,
    this.repeat = true,
    this.width,
    this.height,
    this.isPaused = false,
  }) : super(key: key);

  @override
  State<CachedLottie> createState() => _CachedLottieState();
}

class _CachedLottieState extends State<CachedLottie>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  bool _isLoaded = false;
  bool _hasError = false;
  final AnimationOptimizationService _optimizationService =
      sl<AnimationOptimizationService>();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this);
  }

  @override
  void didUpdateWidget(CachedLottie oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isPaused != widget.isPaused) {
      if (widget.isPaused) {
        _controller.stop();
      } else if (_isLoaded && widget.repeat) {
        _controller.repeat();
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
    // In performance mode, show static fallback
    if (!_optimizationService.shouldUseComplexAnimations()) {
      return _buildStaticFallback();
    }

    return SizedBox(
      width: widget.width,
      height: widget.height,
      child: _hasError
          ? _buildErrorWidget()
          : Lottie.asset(
              widget.asset,
              controller: _controller,
              fit: widget.fit,
              repeat: widget.repeat,
              options: LottieOptions(
                enableMergePaths:
                    _optimizationService.shouldUseComplexAnimations(),
              ),
              onLoaded: (composition) {
                setState(() {
                  _isLoaded = true;
                });

                // Use optimized duration in performance mode
                final optimizedDuration =
                    _optimizationService.getAnimationDuration(
                  normal: composition.duration,
                  reduced: Duration(
                      milliseconds:
                          (composition.duration.inMilliseconds * 0.7).round()),
                );

                _controller
                  ..duration = optimizedDuration
                  ..forward();
                if (widget.repeat && !widget.isPaused) {
                  _controller.repeat();
                }
              },
              errorBuilder: (context, error, stackTrace) {
                setState(() {
                  _hasError = true;
                });
                return _buildErrorWidget();
              },
              frameBuilder: (context, child, composition) {
                if (!_isLoaded) {
                  return _buildLoadingWidget();
                }
                return child;
              },
            ),
    );
  }

  Widget _buildLoadingWidget() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Center(
        child: CircularProgressIndicator(
          strokeWidth: 2,
        ),
      ),
    );
  }

  Widget _buildErrorWidget() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Center(
        child: Icon(
          Icons.fitness_center,
          size: 40,
          color: Colors.grey,
        ),
      ),
    );
  }

  Widget _buildStaticFallback() {
    return SizedBox(
      width: widget.width,
      height: widget.height,
      child: Lottie.asset(
        widget.asset,
        fit: widget.fit,
        repeat: false,
        animate: false, // Show only first frame
        frameRate: FrameRate(1), // Minimal frame rate
      ),
    );
  }
}
