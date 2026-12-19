import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models.dart';
import '../widgets/common.dart';
import '../widgets/habit_editor_sheet.dart';

enum _HabitMenuAction { edit, delete }

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({super.key, required this.store});

  final HabitStore store;

  void _removeHabit(BuildContext context, Habit habit) {
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final int index = store.indexOfHabit(habit);
    HapticFeedback.mediumImpact();
    store.removeHabit(habit);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text('Removed "${habit.name}"'),
        duration: const Duration(seconds: 4),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () => store.restoreHabit(habit, index),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (BuildContext context, Widget? _) {
        final ThemeData theme = Theme.of(context);
        final ColorScheme scheme = theme.colorScheme;
        final List<Habit> habits = store.habits;

        return CustomScrollView(
          slivers: <Widget>[
            const SliverAppBar.large(title: Text('Habits')),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
              sliver: SliverList.list(
                children: <Widget>[
                  if (habits.isEmpty)
                    EmptyState(
                      icon: Icons.track_changes_rounded,
                      title: 'No habits yet',
                      message: 'Add a habit you want to practice every day. It will show up on your daily checklist.',
                      actionLabel: 'New habit',
                      onAction: () => showHabitEditor(context, store),
                    )
                  else ...<Widget>[
                    Text(
                      'Shape the routine you want to keep. Tap a habit to edit it.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () => showHabitEditor(context, store),
                        icon: const Icon(Icons.add_rounded),
                        label: const Text('New habit'),
                      ),
                    ),
                    const SizedBox(height: 24),
                    SectionHeader(
                      title: 'Your habits',
                      trailing: habits.length == 1 ? '1 habit' : '${habits.length} habits',
                    ),
                    const SizedBox(height: 12),
                    for (final Habit habit in habits) ...<Widget>[
                      _HabitRow(
                        habit: habit,
                        onEdit: () => showHabitEditor(context, store, habit: habit),
                        onDelete: () => _removeHabit(context, habit),
                      ),
                      const SizedBox(height: 12),
                    ],
                  ],
                ],
              ),
            ),
          ],
        );
      },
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

    return Card(
      color: scheme.surfaceContainerLow,
      child: InkWell(
        onTap: onEdit,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 4, 12),
          child: Row(
            children: <Widget>[
              HabitGlyph(icon: habit.icon, color: habit.color, size: 48),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      habit.name,
                      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      habit.cue.isEmpty ? 'Every day' : habit.cue,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              PopupMenuButton<_HabitMenuAction>(
                tooltip: 'Habit options',
                icon: Icon(Icons.more_vert_rounded, color: scheme.onSurfaceVariant),
                onSelected: (_HabitMenuAction action) {
                  switch (action) {
                    case _HabitMenuAction.edit:
                      onEdit();
                    case _HabitMenuAction.delete:
                      onDelete();
                  }
                },
                itemBuilder: (BuildContext context) => <PopupMenuEntry<_HabitMenuAction>>[
                  const PopupMenuItem<_HabitMenuAction>(
                    value: _HabitMenuAction.edit,
                    child: Row(
                      children: <Widget>[
                        Icon(Icons.edit_outlined, size: 20),
                        SizedBox(width: 12),
                        Text('Edit'),
                      ],
                    ),
                  ),
                  PopupMenuItem<_HabitMenuAction>(
                    value: _HabitMenuAction.delete,
                    child: Row(
                      children: <Widget>[
                        Icon(Icons.delete_outline_rounded, size: 20, color: scheme.error),
                        const SizedBox(width: 12),
                        Text('Delete', style: TextStyle(color: scheme.error)),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
