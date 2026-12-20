import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';

class HabitCard extends StatelessWidget {
  const HabitCard({
    super.key,
    required this.habit,
    required this.store,
    required this.today,
  });

  final Habit habit;
  final HabitStore store;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final done = habit.isDone(today);
    final streak = habit.currentStreak(today);

    final subtitle = streak == 0
        ? 'Start your streak today'
        : streak == 1
            ? '1 day streak'
            : '$streak day streak';

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      color: done ? scheme.secondaryContainer : scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: done
              ? scheme.secondary.withValues(alpha: 0.35)
              : scheme.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      child: CheckboxListTile(
        value: done,
        controlAffinity: ListTileControlAffinity.trailing,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        onChanged: (_) {
          if (done) {
            HapticFeedback.selectionClick();
          } else {
            HapticFeedback.lightImpact();
          }
          store.toggleHabit(habit, today);
        },
        secondary: Container(
          width: 48,
          height: 48,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: done
                ? scheme.surface.withValues(alpha: 0.55)
                : scheme.surfaceContainerHighest,
            shape: BoxShape.circle,
          ),
          child: Text(habit.emoji, style: const TextStyle(fontSize: 24)),
        ),
        title: Text(
          habit.name,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: done ? scheme.onSecondaryContainer : scheme.onSurface,
            decoration: done ? TextDecoration.lineThrough : null,
            decorationColor: scheme.onSecondaryContainer,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: theme.textTheme.bodySmall?.copyWith(
            color: done ? scheme.onSecondaryContainer : scheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
