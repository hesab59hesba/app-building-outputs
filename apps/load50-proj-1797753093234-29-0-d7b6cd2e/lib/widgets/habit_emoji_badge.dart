import 'package:flutter/material.dart';

/// Keeps each habit's accent legible against the current surface.
Color displayAccent(BuildContext context, int colorValue) {
  final base = Color(colorValue);
  if (Theme.of(context).brightness == Brightness.dark) {
    return Color.lerp(base, Colors.white, 0.28)!;
  }
  return base;
}

class HabitEmojiBadge extends StatelessWidget {
  const HabitEmojiBadge({
    super.key,
    required this.emoji,
    required this.colorValue,
    this.size = 48,
    this.radius = 16,
  });

  final String emoji;
  final int colorValue;
  final double size;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = displayAccent(context, colorValue);
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: accent.withValues(alpha: isDark ? 0.26 : 0.14),
          borderRadius: BorderRadius.circular(radius),
        ),
        child: Text(
          emoji,
          textScaler: TextScaler.noScaling,
          style: TextStyle(fontSize: size * 0.46, height: 1),
        ),
      ),
    );
  }
}
