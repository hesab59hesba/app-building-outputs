import 'package:flutter/material.dart';

import '../models/habit.dart';

class HabitGlyph extends StatelessWidget {
  const HabitGlyph({
    super.key,
    required this.habit,
    this.size = 48,
  });

  final Habit habit;
  final double size;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    var color = habit.color;
    if (theme.brightness == Brightness.dark) {
      color = HSLColor.fromColor(color)
          .withLightness(0.72)
          .withSaturation(0.45)
          .toColor();
    }

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(size * 0.32),
      ),
      child: Icon(habit.icon, color: color, size: size * 0.5),
    );
  }
}
