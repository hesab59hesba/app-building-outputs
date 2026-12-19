import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Determinate progress ring with a round cap and a calm easing animation.
class ProgressRing extends StatelessWidget {
  const ProgressRing({
    super.key,
    required this.value,
    required this.semanticsLabel,
    this.size = 84,
    this.strokeWidth = 9,
    this.child,
  });

  final double value;
  final String semanticsLabel;
  final double size;
  final double strokeWidth;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final double clamped = value.clamp(0.0, 1.0);

    return Semantics(
      label: semanticsLabel,
      child: ExcludeSemantics(
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0, end: clamped),
          duration: const Duration(milliseconds: 480),
          curve: Curves.easeOutCubic,
          builder: (BuildContext context, double animated, Widget? inner) {
            return SizedBox.square(
              dimension: size,
              child: CustomPaint(
                painter: _RingPainter(
                  progress: animated,
                  strokeWidth: strokeWidth,
                  trackColor: scheme.surfaceContainerHighest,
                  valueColor: scheme.primary,
                ),
                child: Center(child: inner),
              ),
            );
          },
          child: child,
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.progress,
    required this.strokeWidth,
    required this.trackColor,
    required this.valueColor,
  });

  final double progress;
  final double strokeWidth;
  final Color trackColor;
  final Color valueColor;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = Offset(strokeWidth / 2, strokeWidth / 2) &
        Size(size.width - strokeWidth, size.height - strokeWidth);
    final Paint trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    final Paint valuePaint = Paint()
      ..color = valueColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, 0, math.pi * 2, false, trackPaint);
    if (progress > 0) {
      canvas.drawArc(
          rect, -math.pi / 2, math.pi * 2 * progress, false, valuePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.valueColor != valueColor;
  }
}
