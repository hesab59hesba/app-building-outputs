import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../theme/app_theme.dart';
import 'emoji_badge.dart';

class HabitTile extends StatelessWidget {
  const HabitTile({
    super.key,
    required this.habit,
    required this.done,
    required this.onChanged,
    this.enabled = true,
  });

  final Habit habit;
  final bool done;
  final VoidCallback onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final semantic = AppSemanticColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final streak = habit.currentStreak(DateTime.now());
    final streakLabel = streak == 0
        ? 'Start a streak today'
        : streak == 1
            ? '1 day streak'
            : '$streak day streak';

    final cardColor = done
        ? Color.alphaBlend(
            semantic.successContainer.withValues(alpha: 0.4),
            scheme.surfaceContainerLow,
          )
        : scheme.surfaceContainerLow;

    return Card(
      color: cardColor,
      child: InkWell(
        onTap: enabled ? onChanged : null,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              EmojiBadge(
                emoji: habit.emoji,
                color: habit.color,
                completed: done,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      habit.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        decoration: done ? TextDecoration.lineThrough : null,
                        decorationColor: scheme.onSurfaceVariant,
                        color:
                            done ? scheme.onSurfaceVariant : scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      streakLabel,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall?.copyWith(
                        color:
                            done ? semantic.success : scheme.onSurfaceVariant,
                        fontWeight: done ? FontWeight.w600 : null,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Checkbox(
                value: done,
                onChanged: enabled ? (_) => onChanged() : null,
                semanticLabel:
                    '${habit.name}, ${done ? 'completed' : 'not completed'}',
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(7),
                ),
                side: BorderSide(color: scheme.outline, width: 2),
                activeColor: scheme.primary,
                checkColor: scheme.onPrimary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
