import 'package:flutter/material.dart';
import 'settings_service.dart';

class AnimationOptimizationService {
  final SettingsService _settingsService;

  AnimationOptimizationService(this._settingsService);

  /// Get the appropriate animation duration based on performance mode
  Duration getAnimationDuration({
    Duration normal = const Duration(milliseconds: 300),
    Duration reduced = const Duration(milliseconds: 150),
  }) {
    return _settingsService.performanceModeEnabled ? reduced : normal;
  }

  /// Get the appropriate curve based on performance mode
  Curve getAnimationCurve({
    Curve normal = Curves.easeInOut,
    Curve reduced = Curves.linear,
  }) {
    return _settingsService.performanceModeEnabled ? reduced : normal;
  }

  /// Check if complex animations should be enabled
  bool shouldUseComplexAnimations() {
    return !_settingsService.performanceModeEnabled;
  }

  /// Check if particle effects should be enabled
  bool shouldUseParticleEffects() {
    return !_settingsService.performanceModeEnabled;
  }

  /// Check if gradient backgrounds should be used
  bool shouldUseGradients() {
    return !_settingsService.performanceModeEnabled;
  }

  /// Check if shadows should be rendered
  bool shouldUseShadows() {
    return !_settingsService.performanceModeEnabled;
  }

  /// Get the appropriate frame rate for animations
  int getTargetFrameRate() {
    return _settingsService.performanceModeEnabled ? 30 : 60;
  }

  /// Get optimized Lottie animation settings
  Map<String, dynamic> getLottieSettings() {
    if (_settingsService.performanceModeEnabled) {
      return {
        'frameRate': 15,
        'quality': 'low',
        'enableMergePathsAndroidForKitKatAndAbove': false,
        'enableApplyingOpacityToLayersWithEffects': false,
      };
    } else {
      return {
        'frameRate': 30,
        'quality': 'high',
        'enableMergePathsAndroidForKitKatAndAbove': true,
        'enableApplyingOpacityToLayersWithEffects': true,
      };
    }
  }

  /// Create an optimized AnimationController
  AnimationController createOptimizedController({
    required TickerProvider vsync,
    Duration? duration,
    Duration? reverseDuration,
    String? debugLabel,
  }) {
    final optimizedDuration = duration != null
        ? getAnimationDuration(
            normal: duration,
            reduced:
                Duration(milliseconds: (duration.inMilliseconds * 0.5).round()))
        : const Duration(milliseconds: 300);

    return AnimationController(
      duration: optimizedDuration,
      reverseDuration: reverseDuration != null
          ? getAnimationDuration(
              normal: reverseDuration,
              reduced: Duration(
                  milliseconds: (reverseDuration.inMilliseconds * 0.5).round()))
          : null,
      vsync: vsync,
      debugLabel: debugLabel,
    );
  }

  /// Create an optimized Tween animation
  Animation<T> createOptimizedTween<T>({
    required AnimationController controller,
    required T begin,
    required T end,
    Curve? curve,
  }) {
    final optimizedCurve = curve != null
        ? getAnimationCurve(normal: curve, reduced: Curves.linear)
        : getAnimationCurve();

    return Tween<T>(begin: begin, end: end).animate(
      CurvedAnimation(
        parent: controller,
        curve: optimizedCurve,
      ),
    );
  }

  /// Get optimized widget transition
  Widget buildOptimizedTransition({
    required Widget child,
    required Animation<double> animation,
    TransitionType type = TransitionType.fade,
  }) {
    if (!shouldUseComplexAnimations()) {
      // In performance mode, just return the child without animation
      return child;
    }

    switch (type) {
      case TransitionType.fade:
        return FadeTransition(
          opacity: animation,
          child: child,
        );
      case TransitionType.scale:
        return ScaleTransition(
          scale: animation,
          child: child,
        );
      case TransitionType.slide:
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(1.0, 0.0),
            end: Offset.zero,
          ).animate(animation),
          child: child,
        );
      case TransitionType.rotation:
        return RotationTransition(
          turns: animation,
          child: child,
        );
    }
  }

  /// Get optimized decoration for containers
  BoxDecoration getOptimizedDecoration({
    Color? color,
    Gradient? gradient,
    List<BoxShadow>? boxShadow,
    BorderRadius? borderRadius,
    Border? border,
  }) {
    return BoxDecoration(
      color: color,
      gradient: shouldUseGradients() ? gradient : null,
      boxShadow: shouldUseShadows() ? boxShadow : null,
      borderRadius: borderRadius,
      border: border,
    );
  }

  /// Get performance-optimized list view settings
  Map<String, dynamic> getListViewSettings() {
    if (_settingsService.performanceModeEnabled) {
      return {
        'cacheExtent': 100.0, // Reduced cache extent
        'addAutomaticKeepAlives': false,
        'addRepaintBoundaries': true,
        'addSemanticIndexes': false,
      };
    } else {
      return {
        'cacheExtent': 250.0, // Default cache extent
        'addAutomaticKeepAlives': true,
        'addRepaintBoundaries': true,
        'addSemanticIndexes': true,
      };
    }
  }
}

enum TransitionType {
  fade,
  scale,
  slide,
  rotation,
}
