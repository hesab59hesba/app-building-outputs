import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_form_sheet.dart';
import '../widgets/habit_manage_tile.dart';

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({super.key, required this.store});

  final HabitStore store;

  Future<void> _addHabit(BuildContext context) {
    return showHabitFormSheet(context, store);
  }

  Future<void> _editHabit(BuildContext context, Habit habit) {
    return showHabitFormSheet(context, store, habit: habit);
  }

  Future<void> _confirmDelete(BuildContext context, Habit habit) async {
    final scheme = Theme.of(context).colorScheme;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          icon: Icon(Icons.delete_outline_rounded, color: scheme.error),
          title: Text('Delete "${habit.name}"?'),
          content: const Text(
            'Its check-in history will be removed too. You can undo right after.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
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
        );
      },
    );
    if (confirmed != true || !context.mounted) return;

    final index = store.deleteHabit(habit);
    HapticFeedback.mediumImpact();
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${habit.name} deleted'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => store.restoreHabit(habit, index),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final habits = store.habits;
    final bestStreak = store.longestActiveStreak();

    return CustomScrollView(
      slivers: <Widget>[
        const SliverAppBar.large(title: Text('Habits')),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
          sliver: SliverList(
            delegate: SliverChildListDelegate(<Widget>[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: _Stat(
                          icon: Icons.checklist_rounded,
                          value: '${store.habitCount}',
                          label: 'Active habits',
                        ),
                      ),
                      Container(
                        width: 1,
                        height: 52,
                        color: scheme.outlineVariant,
                      ),
                      const SizedBox(width: 20),
                      Expanded(
                        child: _Stat(
                          icon: Icons.local_fire_department_rounded,
                          value: bestStreak == 1 ? '1 day' : '$bestStreak days',
                          label: 'Longest current streak',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              if (habits.isEmpty)
                EmptyState(
                  icon: Icons.playlist_add_check_circle_outlined,
                  title: 'No habits to manage yet',
                  message:
                      'Create your first daily habit and it will appear on your checklist.',
                  actionLabel: 'Create a habit',
                  onAction: () => _addHabit(context),
                )
              else ...<Widget>[
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => _addHabit(context),
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('New habit'),
                  ),
                ),
                const SizedBox(height: 24),
                Text('All habits', style: theme.textTheme.titleLarge),
                const SizedBox(height: 4),
                Text(
                  'Tap a habit to edit it. Use the menu to delete it.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 12),
                for (final habit in habits) ...<Widget>[
                  HabitManageTile(
                    habit: habit,
                    streak: store.currentStreak(habit),
                    weekly: store.weeklyCountFor(habit),
                    onEdit: () => _editHabit(context, habit),
                    onDelete: () => _confirmDelete(context, habit),
                  ),
                  const SizedBox(height: 12),
                ],
              ],
            ]),
          ),
        ),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({
    required this.icon,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Icon(icon, size: 20, color: scheme.primary),
        const SizedBox(height: 8),
        Text(value, style: theme.textTheme.headlineSmall),
        const SizedBox(height: 2),
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
