import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class EmojiBadge extends StatelessWidget {
  const EmojiBadge({
    super.key,
    required this.emoji,
    required this.color,
    this.size = 46,
    this.completed = false,
  });

  final String emoji;
  final Color color;
  final double size;
  final bool completed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final semantic = AppSemanticColors.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final background = completed
        ? semantic.successContainer
        : color.withValues(alpha: dark ? 0.28 : 0.16);

    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(size * 0.32),
      ),
      child: Text(
        emoji,
        textScaler: TextScaler.noScaling,
        style: TextStyle(
          fontSize: size * 0.5,
          color: completed ? scheme.onSurface : null,
        ),
      ),
    );
  }
}
