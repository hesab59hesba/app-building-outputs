import 'package:flutter/material.dart';

/// Rounded determinate progress bar that animates changes smoothly.
class AnimatedProgressBar extends StatelessWidget {
  const AnimatedProgressBar({
    super.key,
    required this.value,
    required this.color,
    required this.trackColor,
    this.height = 8,
    this.semanticsLabel,
  });

  final double value;
  final Color color;
  final Color trackColor;
  final double height;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final double clamped = value.clamp(0.0, 1.0);
    final Widget bar = TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: clamped),
      duration: const Duration(milliseconds: 480),
      curve: Curves.easeOutCubic,
      builder: (BuildContext context, double animated, Widget? child) {
        return LinearProgressIndicator(
          value: animated,
          minHeight: height,
          borderRadius: BorderRadius.circular(height / 2),
          color: color,
          backgroundColor: trackColor,
        );
      },
    );

    if (semanticsLabel == null) {
      return ExcludeSemantics(child: bar);
    }
    return Semantics(
      label: semanticsLabel,
      child: ExcludeSemantics(child: bar),
    );
  }
}
