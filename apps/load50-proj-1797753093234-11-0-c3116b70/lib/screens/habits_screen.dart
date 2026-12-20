import 'package:flutter/material.dart';

import '../date_labels.dart';
import '../habit_store.dart';
import '../widgets/add_habit_sheet.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_card.dart';

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({super.key, required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final List<Habit> habits = store.habits;

    if (habits.isEmpty) {
      return EmptyState(
        icon: Icons.playlist_add_check,
        title: 'No habits yet',
        message: 'Start with one small action you can repeat each day.',
        actionLabel: 'Add a habit',
        onAction: () => showAddHabitSheet(context, store),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
      children: [
        Text(
          'Build your routine',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Keep the list short and doable.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: () => showAddHabitSheet(context, store),
          icon: const Icon(Icons.add),
          label: const Text('New habit'),
        ),
        const SizedBox(height: 24),
        Text(
          '${habits.length} ${habits.length == 1 ? 'habit' : 'habits'}',
          style: theme.textTheme.labelLarge?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 12),
        for (final Habit habit in habits)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: HabitCard(
              habit: habit,
              done: habit.isDone(store.today),
              subtitle: _subtitle(habit),
              onDelete: () => _confirmDelete(context, habit),
            ),
          ),
      ],
    );
  }

  String _subtitle(Habit habit) {
    final int streak = habit.currentStreak(store.today);
    if (streak == 0) {
      return 'No streak yet. Check in today.';
    }
    return '${dayCount(streak)} in a row';
  }

  Future<void> _confirmDelete(BuildContext context, Habit habit) async {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text('Delete "${habit.name}"?'),
          content: const Text('Its past check-ins will be removed too.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Keep it'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: FilledButton.styleFrom(
                backgroundColor: scheme.error,
                foregroundColor: scheme.onError,
              ),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !context.mounted) {
      return;
    }

    final int index = store.removeHabit(habit);
    if (!context.mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${habit.name} removed'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () => store.restoreHabit(index, habit),
        ),
      ),
    );
  }
}
