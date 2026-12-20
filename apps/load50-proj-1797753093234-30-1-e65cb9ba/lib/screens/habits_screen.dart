import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_editor_sheet.dart';

enum _HabitAction { edit, delete }

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({
    super.key,
    required this.store,
    required this.onAddHabit,
  });

  final HabitStore store;
  final VoidCallback onAddHabit;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final theme = Theme.of(context);
        final scheme = theme.colorScheme;
        final habits = store.habits;
        final today = DateTime.now();

        return CustomScrollView(
          key: const PageStorageKey<String>('habits-scroll'),
          slivers: <Widget>[
            const SliverAppBar.large(title: Text('Habits')),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
              sliver: SliverList(
                delegate: SliverChildListDelegate(<Widget>[
                  Text(
                    'Shape the routines that make up your day.',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _HabitSummary(
                    total: habits.length,
                    bestStreak: store.bestStreak,
                    totalCompletions: store.totalCompletions,
                  ),
                  const SizedBox(height: 20),
                  if (habits.isEmpty)
                    EmptyState(
                      icon: Icons.checklist_rounded,
                      title: 'No habits yet',
                      message:
                          'Create a simple daily action. You can rename it whenever you like.',
                      actionLabel: 'Add your first habit',
                      onAction: onAddHabit,
                    )
                  else
                    FilledButton.icon(
                      onPressed: onAddHabit,
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('New habit'),
                    ),
                  if (habits.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 24),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            'Your routines',
                            style: theme.textTheme.titleLarge,
                          ),
                        ),
                        Text(
                          'Tap to edit',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    for (final habit in habits)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _HabitManageTile(
                          habit: habit,
                          streak: store.streakFor(habit, now: today),
                          completedThisWeek: store.completionsInLastDays(
                            habit,
                            7,
                            now: today,
                          ),
                          onEdit: () => showHabitEditorSheet(
                            context,
                            store,
                            habit: habit,
                          ),
                          onDelete: () => _confirmDelete(context, habit),
                        ),
                      ),
                  ],
                ]),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _confirmDelete(BuildContext context, Habit habit) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final scheme = Theme.of(dialogContext).colorScheme;
        return AlertDialog(
          title: Text('Delete ${habit.name}?'),
          content: const Text(
            'This removes the habit and its check-in history. This cannot be undone.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Keep it'),
            ),
            TextButton(
              style: TextButton.styleFrom(foregroundColor: scheme.error),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      store.deleteHabit(habit.id);
      HapticFeedback.mediumImpact();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${habit.name} deleted')),
        );
      }
    }
  }
}

class _HabitSummary extends StatelessWidget {
  const _HabitSummary({
    required this.total,
    required this.bestStreak,
    required this.totalCompletions,
  });

  final int total;
  final int bestStreak;
  final int totalCompletions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Card(
      color: scheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'At a glance',
              style: theme.textTheme.labelLarge?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: <Widget>[
                Expanded(
                  child: _SummaryStat(
                    icon: Icons.checklist_rounded,
                    value: '$total',
                    label: total == 1 ? 'daily habit' : 'daily habits',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _SummaryStat(
                    icon: Icons.local_fire_department_outlined,
                    value: '$bestStreak',
                    label: bestStreak == 1 ? 'day best streak' : 'day best streak',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _SummaryStat(
                    icon: Icons.done_all_rounded,
                    value: '$totalCompletions',
                    label: 'total check-ins',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryStat extends StatelessWidget {
  const _SummaryStat({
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
        const SizedBox(height: 6),
        Text(
          value,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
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

class _HabitManageTile extends StatelessWidget {
  const _HabitManageTile({
    required this.habit,
    required this.streak,
    required this.completedThisWeek,
    required this.onEdit,
    required this.onDelete,
  });

  final Habit habit;
  final int streak;
  final int completedThisWeek;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final today = DateTime.now();
    final localizations = MaterialLocalizations.of(context);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onEdit,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: scheme.secondaryContainer,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      habit.icon,
                      color: scheme.onSecondaryContainer,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(habit.name, style: theme.textTheme.titleMedium),
                        const SizedBox(height: 2),
                        Text(
                          '$completedThisWeek of 7 this week  |  $streak day streak',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  PopupMenuButton<_HabitAction>(
                    tooltip: 'Habit options',
                    icon: const Icon(Icons.more_vert_rounded),
                    onSelected: (action) {
                      switch (action) {
                        case _HabitAction.edit:
                          onEdit();
                        case _HabitAction.delete:
                          onDelete();
                      }
                    },
                    itemBuilder: (context) => const <PopupMenuEntry<_HabitAction>>[
                      PopupMenuItem<_HabitAction>(
                        value: _HabitAction.edit,
                        child: ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: Icon(Icons.edit_outlined),
                          title: Text('Edit habit'),
                        ),
                      ),
                      PopupMenuItem<_HabitAction>(
                        value: _HabitAction.delete,
                        child: ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: Icon(Icons.delete_outline_rounded),
                          title: Text('Delete habit'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Semantics(
                label: 'Last seven days, $completedThisWeek of 7 completed',
                child: Row(
                  children: <Widget>[
                    for (var offset = 6; offset >= 0; offset--)
                      Expanded(
                        child: _WeekDot(
                          label: localizations.narrowWeekdays[
                              today.subtract(Duration(days: offset)).weekday %
                                  7],
                          completed: habit.completedDays.contains(
                            dayKey(today.subtract(Duration(days: offset))),
                          ),
                          isToday: offset == 0,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WeekDot extends StatelessWidget {
  const _WeekDot({
    required this.label,
    required this.completed,
    required this.isToday,
  });

  final String label;
  final bool completed;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Column(
        children: <Widget>[
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: isToday ? scheme.primary : scheme.onSurfaceVariant,
              fontWeight: isToday ? FontWeight.w700 : null,
            ),
          ),
          const SizedBox(height: 5),
          AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            height: 7,
            decoration: BoxDecoration(
              color: completed
                  ? scheme.primary
                  : scheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(99),
            ),
          ),
        ],
      ),
    );
  }
}
