import 'package:flutter/material.dart';

/// Brightens a stored habit accent in dark mode so iconography keeps contrast.
Color habitAccent(Color base, Brightness brightness) {
  if (brightness == Brightness.dark) {
    return Color.lerp(base, Colors.white, 0.34)!;
  }
  return base;
}

/// Soft tonal fill behind a habit icon.
Color habitTint(Color base, Brightness brightness) {
  return habitAccent(base, brightness).withValues(
    alpha: brightness == Brightness.dark ? 0.20 : 0.12,
  );
}

/// Warm accent used for streak indicators.
Color flameColor(Brightness brightness) {
  return brightness == Brightness.dark
      ? const Color(0xFFFFC46B)
      : const Color(0xFF9A5600);
}

Color flameTint(Brightness brightness) {
  return flameColor(brightness).withValues(
    alpha: brightness == Brightness.dark ? 0.18 : 0.12,
  );
}

/// Rounded tonal tile containing a habit's chosen icon.
class HabitIconBadge extends StatelessWidget {
  const HabitIconBadge({
    super.key,
    required this.icon,
    required this.color,
    this.size = 48,
    this.iconSize = 26,
  });

  final IconData icon;
  final Color color;
  final double size;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final Brightness brightness = Theme.of(context).brightness;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: habitTint(color, brightness),
        borderRadius: BorderRadius.circular(size * 0.32),
      ),
      child: Icon(
        icon,
        size: iconSize,
        color: habitAccent(color, brightness),
      ),
    );
  }
}
