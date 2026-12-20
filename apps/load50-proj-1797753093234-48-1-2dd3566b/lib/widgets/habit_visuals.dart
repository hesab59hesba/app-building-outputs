import 'package:flutter/material.dart';

Color habitAccent(BuildContext context, Color color) {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  return isDark ? Color.lerp(color, Colors.white, 0.38)! : color;
}

Color habitAccentContainer(BuildContext context, Color color) {
  final scheme = Theme.of(context).colorScheme;
  final accent = habitAccent(context, color);
  final isDark = Theme.of(context).brightness == Brightness.dark;
  return Color.alphaBlend(
    accent.withValues(alpha: isDark ? 0.22 : 0.13),
    scheme.surfaceContainerHighest,
  );
}

String streakLabel(int days) {
  if (days <= 0) return 'Start a streak';
  if (days == 1) return '1 day streak';
  return '$days day streak';
}

String weeklyLabel(int completed, int total) =>
    '$completed of $total this week';

class HabitGlyph extends StatelessWidget {
  const HabitGlyph({
    super.key,
    required this.icon,
    required this.color,
    this.size = 48,
  });

  final IconData icon;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: habitAccentContainer(context, color),
        borderRadius: BorderRadius.circular(size * 0.32),
      ),
      alignment: Alignment.center,
      child: Icon(
        icon,
        size: size * 0.52,
        color: habitAccent(context, color),
      ),
    );
  }
}
