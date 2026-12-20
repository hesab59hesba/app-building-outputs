import 'package:flutter/material.dart';

import '../habit_store.dart';
import '../tone_colors.dart';

class HabitCard extends StatelessWidget {
  const HabitCard({
    super.key,
    required this.habit,
    required this.done,
    this.subtitle,
    this.onToggle,
    this.onDelete,
  });

  final Habit habit;
  final bool done;
  final String? subtitle;
  final VoidCallback? onToggle;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final (Color container, Color onContainer) = toneColors(scheme, habit.tone);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: done
            ? scheme.surfaceContainerHighest.withValues(alpha: 0.65)
            : scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.6)),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: container,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(habit.icon, color: onContainer, size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  habit.name,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: scheme.onSurface,
                    decoration: done ? TextDecoration.lineThrough : null,
                    decorationColor: scheme.onSurfaceVariant,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
          if (onDelete != null)
            IconButton(
              tooltip: 'Delete ${habit.name}',
              onPressed: onDelete,
              icon: Icon(Icons.delete_outline, color: scheme.onSurfaceVariant),
            ),
          if (onToggle != null)
            _DoneButton(
              done: done,
              onTap: onToggle!,
              label: done
                  ? 'Mark ${habit.name} as not done'
                  : 'Mark ${habit.name} as done',
            ),
        ],
      ),
    );
  }
}

class _DoneButton extends StatelessWidget {
  const _DoneButton({
    required this.done,
    required this.onTap,
    required this.label,
  });

  final bool done;
  final VoidCallback onTap;
  final String label;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return Semantics(
      button: true,
      toggled: done,
      label: label,
      child: Material(
        color: Colors.transparent,
        child: InkResponse(
          onTap: onTap,
          radius: 28,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: done ? scheme.primary : Colors.transparent,
              shape: BoxShape.circle,
              border: Border.all(
                color: done ? scheme.primary : scheme.outline,
                width: 2,
              ),
            ),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 180),
              child: Icon(
                Icons.check_rounded,
                key: ValueKey<bool>(done),
                color: done
                    ? scheme.onPrimary
                    : scheme.outline.withValues(alpha: 0.7),
                size: 26,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
