import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';

class HabitTile extends StatelessWidget {
  const HabitTile({super.key, required this.habit, required this.store});

  final Habit habit;
  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final done = habit.isDoneToday;
    final streak = habit.currentStreak;
    final accent = Color(habit.colorValue);

    return Dismissible(
      key: ValueKey<String>(habit.id),
      direction: DismissDirection.endToStart,
      background: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        padding: const EdgeInsets.only(right: 24),
        alignment: Alignment.centerRight,
        decoration: BoxDecoration(
          color: scheme.errorContainer,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(
          Icons.delete_outline_rounded,
          color: scheme.onErrorContainer,
        ),
      ),
      onDismissed: (_) {
        final index = store.habits.indexOf(habit);
        final removed = store.removeHabit(habit.id);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('"${habit.name}" deleted'),
            action: SnackBarAction(
              label: 'Undo',
              onPressed: () {
                if (removed != null) {
                  store.restoreHabit(removed, index);
                }
              },
            ),
          ),
        );
      },
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        elevation: 0,
        color: done
            ? scheme.surfaceContainerHighest
            : scheme.surfaceContainerLow,
        child: CheckboxListTile(
          value: done,
          onChanged: (_) => store.toggleToday(habit.id),
          controlAffinity: ListTileControlAffinity.trailing,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 4,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          secondary: Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.18),
              shape: BoxShape.circle,
            ),
            child: Text(habit.emoji, style: const TextStyle(fontSize: 22)),
          ),
          title: Text(
            habit.name,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: done ? scheme.onSurfaceVariant : scheme.onSurface,
              decoration: done ? TextDecoration.lineThrough : null,
            ),
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text(
              streak > 0
                  ? '🔥 $streak day${streak == 1 ? '' : 's'} streak'
                  : 'Start your streak today',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
