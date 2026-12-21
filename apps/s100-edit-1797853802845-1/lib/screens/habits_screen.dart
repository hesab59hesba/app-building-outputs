import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../widgets/add_habit_sheet.dart';
import '../widgets/empty_state.dart';

enum _HabitAction { edit, delete }

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({super.key, required this.store});

  final HabitStore store;

  Future<void> _confirmDelete(BuildContext context, Habit habit) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        final ColorScheme scheme = Theme.of(dialogContext).colorScheme;
        return AlertDialog(
          title: const Text('Delete habit?'),
          content: Text(
            '"${habit.name}" and its history will be removed.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Keep'),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: TextButton.styleFrom(foregroundColor: scheme.error),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
    if (confirmed == true) {
      HapticFeedback.mediumImpact();
      store.deleteHabit(habit);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Habits')),
      body: AnimatedBuilder(
        animation: store,
        builder: (BuildContext context, Widget? child) {
          final List<Habit> habits = store.habits;

          if (habits.isEmpty) {
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: <Widget>[
                EmptyState(
                  icon: Icons.spa_outlined,
                  title: 'Your list is clear',
                  message:
                      'Add the habits you want to repeat and keep each day light.',
                  actionLabel: 'Add habit',
                  onAction: () => showHabitEditor(context, store),
                ),
              ],
            );
          }

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: <Widget>[
              Text(
                'Keep the list small and kind.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              for (int i = 0; i < habits.length; i++) ...<Widget>[
                if (i > 0) const SizedBox(height: 10),
                _HabitRow(
                  habit: habits[i],
                  onEdit: () => showHabitEditor(
                    context,
                    store,
                    habit: habits[i],
                  ),
                  onDelete: () => _confirmDelete(context, habits[i]),
                ),
              ],
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () => showHabitEditor(context, store),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('New habit'),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _HabitRow extends StatelessWidget {
  const _HabitRow({
    required this.habit,
    required this.onEdit,
    required this.onDelete,
  });

  final Habit habit;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final Color habitColor = Color(habit.colorValue);
    final int streak = habit.currentStreak;

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: scheme.surfaceContainerHigh,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        contentPadding: const EdgeInsets.fromLTRB(12, 4, 4, 4),
        onTap: onEdit,
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: habitColor.withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(14),
          ),
          alignment: Alignment.center,
          child: Text(habit.emoji, style: const TextStyle(fontSize: 24)),
        ),
        title: Text(
          habit.name,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(
          '$streak day streak · best ${habit.bestStreak}',
          style: theme.textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        trailing: PopupMenuButton<_HabitAction>(
          tooltip: 'Habit options',
          icon: const Icon(Icons.more_vert_rounded),
          onSelected: (_HabitAction action) {
            switch (action) {
              case _HabitAction.edit:
                onEdit();
              case _HabitAction.delete:
                onDelete();
            }
          },
          itemBuilder: (BuildContext context) => <PopupMenuEntry<_HabitAction>>[
            const PopupMenuItem<_HabitAction>(
              value: _HabitAction.edit,
              child: Row(
                children: <Widget>[
                  Icon(Icons.edit_outlined),
                  SizedBox(width: 12),
                  Text('Edit'),
                ],
              ),
            ),
            PopupMenuItem<_HabitAction>(
              value: _HabitAction.delete,
              child: Row(
                children: <Widget>[
                  Icon(Icons.delete_outline_rounded, color: scheme.error),
                  const SizedBox(width: 12),
                  Text(
                    'Delete',
                    style: TextStyle(color: scheme.error),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
