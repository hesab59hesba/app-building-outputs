import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class HabitEmojiBadge extends StatelessWidget {
  const HabitEmojiBadge({
    super.key,
    required this.emoji,
    required this.colorIndex,
    this.size = 52,
    this.muted = false,
  });

  final String emoji;
  final int colorIndex;
  final double size;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final accent = AppPalette.habitAccent(context, colorIndex);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: accent.withValues(alpha: muted ? 0.1 : 0.16),
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: ExcludeSemantics(
        child: Text(
          emoji,
          textScaler: TextScaler.noScaling,
          style: TextStyle(fontSize: size * 0.46, height: 1),
        ),
      ),
    );
  }
}
