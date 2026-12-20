import 'package:flutter/material.dart';

import '../theme/habit_palette.dart';

class HabitBadge extends StatelessWidget {
  final IconData icon;
  final int colorIndex;
  final double size;

  const HabitBadge({
    super.key,
    required this.icon,
    required this.colorIndex,
    this.size = 48,
  });

  @override
  Widget build(BuildContext context) {
    final accent = HabitPalette.accentFor(context, colorIndex);
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: accent.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(size * 0.32),
        ),
        child: Icon(icon, color: accent, size: size * 0.5),
      ),
    );
  }
}
