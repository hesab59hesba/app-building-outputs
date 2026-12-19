import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../widgets/add_habit_sheet.dart';
import '../widgets/empty_state.dart';

class HabitsPage extends StatelessWidget {
  const HabitsPage({super.key, required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final habits = store.habits;

    return CustomScrollView(
      slivers: <Widget>[
        SliverAppBar.large(
          title: const Text('Habits'),
          actions: <Widget>[
            IconButton(
              tooltip: 'Add habit',
              onPressed: () => showAddHabitSheet(context, store),
              icon: const Icon(Icons.add),
            ),
          ],
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
          sliver: SliverList(
            delegate: SliverChildListDelegate(<Widget>[
              Text(
                'Your routines',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Keep the list short and the actions easy to repeat.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              if (habits.isEmpty)
                EmptyState(
                  icon: Icons.checklist_rounded,
                  title: 'Build your first routine',
                  message:
                      'Add one small habit. You can always add more later.',
                  actionLabel: 'Add a habit',
                  onAction: () => showAddHabitSheet(context, store),
                )
              else
                for (final habit in habits) ...<Widget>[
                  _HabitManageCard(store: store, habit: habit),
                  const SizedBox(height: 12),
                ],
            ]),
          ),
        ),
      ],
    );
  }
}

class _HabitManageCard extends StatelessWidget {
  const _HabitManageCard({required this.store, required this.habit});

  final HabitStore store;
  final Habit habit;

  Future<void> _confirmDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete habit?'),
          content: Text(
            '${habit.name} will be removed from your checklist.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Keep'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !context.mounted) {
      return;
    }

    final removed = store.removeHabit(habit);
    if (removed == null) {
      return;
    }

    HapticFeedback.mediumImpact();
    final messenger = ScaffoldMessenger.of(context);
    messenger.showSnackBar(
      SnackBar(
        content: Text('Deleted ${habit.name}'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () => store.restoreHabit(removed.index, removed.habit),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final streak = habit.currentStreak;
    final best = habit.longestStreak;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 48,
            height: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              shape: BoxShape.circle,
            ),
            child: Text(habit.emoji, style: const TextStyle(fontSize: 24)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  habit.name,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  streak == 1 ? '1 day streak' : '$streak day streak',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                Text(
                  best == 1 ? 'Best: 1 day' : 'Best: $best days',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Delete ${habit.name}',
            onPressed: () => _confirmDelete(context),
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
    );
  }
}
