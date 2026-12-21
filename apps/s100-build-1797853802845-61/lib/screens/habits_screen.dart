import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/app_state_scope.dart';
import '../widgets/habit_editor_sheet.dart';
import '../widgets/habit_tiles.dart';

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({super.key});

  Future<void> _confirmDelete(BuildContext context, Habit habit) async {
    final state = AppStateScope.of(context);
    final scheme = Theme.of(context).colorScheme;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete habit?'),
        content: Text(
          '"${habit.name}" and its check-off history will be removed from your checklist.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Keep'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: scheme.error,
              foregroundColor: scheme.onError,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      state.removeHabit(habit);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final habits = state.habits;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
      children: [
        Text(
          'Small routines you check off each day. Tap one to edit it.',
          style: theme.textTheme.bodyLarge?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 16),
        if (habits.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              child: Column(
                children: [
                  const Text(
                    '📝',
                    textScaler: TextScaler.noScaling,
                    style: TextStyle(fontSize: 56),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No habits yet',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Add a routine you want to repeat, then check it off on your daily checklist.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 20),
                  FilledButton.icon(
                    onPressed: () => openHabitEditor(context),
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Add your first habit'),
                  ),
                ],
              ),
            ),
          )
        else ...[
          Align(
            alignment: Alignment.centerLeft,
            child: FilledButton.icon(
              onPressed: () => openHabitEditor(context),
              icon: const Icon(Icons.add_rounded),
              label: const Text('New habit'),
            ),
          ),
          const SizedBox(height: 16),
          for (final habit in habits)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: HabitManageTile(
                habit: habit,
                onEdit: () => openHabitEditor(context, habit: habit),
                onDelete: () => _confirmDelete(context, habit),
              ),
            ),
        ],
      ],
    );
  }
}
