import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_tracker.dart';
import '../utils/dates.dart';
import '../widgets/app_widgets.dart';

enum _HabitAction { edit, delete }

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({
    super.key,
    required this.tracker,
    required this.onAddHabit,
    required this.onEditHabit,
    required this.onDeleteHabit,
  });

  final HabitTracker tracker;
  final VoidCallback onAddHabit;
  final ValueChanged<Habit> onEditHabit;
  final ValueChanged<Habit> onDeleteHabit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final habits = tracker.habits;
    final today = dateOnly(DateTime.now());
    final dueToday = tracker.scheduledCount(today);
    final bestStreak = tracker.bestCurrentStreak(asOf: today);

    return CustomScrollView(
      key: const PageStorageKey<String>('habits-scroll'),
      slivers: <Widget>[
        const SliverAppBar.large(title: Text('Habits')),
        SliverToBoxAdapter(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    if (habits.isEmpty)
                      CalmEmptyState(
                        icon: Icons.checklist_rounded,
                        title: 'No habits yet',
                        message:
                            'Add one small habit you can repeat. It will show up in your daily checklist.',
                        actionLabel: 'Create a habit',
                        actionIcon: Icons.add_rounded,
                        onAction: onAddHabit,
                      )
                    else ...<Widget>[
                      _HabitsOverview(
                        habitCount: habits.length,
                        dueToday: dueToday,
                        bestStreak: bestStreak,
                      ),
                      const SizedBox(height: 16),
                      FilledButton.icon(
                        onPressed: onAddHabit,
                        icon: const Icon(Icons.add_rounded),
                        label: const Text('New habit'),
                      ),
                      const SizedBox(height: 24),
                      SectionHeader(
                        title: 'All habits',
                        trailing: '${habits.length}',
                      ),
                      const SizedBox(height: 12),
                      for (var index = 0; index < habits.length; index++) ...<Widget>[
                        _HabitManagementCard(
                          key: ValueKey<String>(habits[index].id),
                          habit: habits[index],
                          streak: tracker.currentStreak(
                            habits[index],
                            asOf: today,
                          ),
                          onEdit: () => onEditHabit(habits[index]),
                          onDelete: () => onDeleteHabit(habits[index]),
                        ),
                        if (index != habits.length - 1) const SizedBox(height: 12),
                      ],
                      const SizedBox(height: 20),
                      Text(
                        'Tap a habit to edit it, or use the menu to remove it.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _HabitsOverview extends StatelessWidget {
  const _HabitsOverview({
    required this.habitCount,
    required this.dueToday,
    required this.bestStreak,
  });

  final int habitCount;
  final int dueToday;
  final int bestStreak;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Wrap(
        spacing: 24,
        runSpacing: 14,
        children: <Widget>[
          _OverviewStat(
            value: '$habitCount',
            label: habitCount == 1 ? 'habit' : 'habits',
          ),
          _OverviewStat(value: '$dueToday', label: 'due today'),
          _OverviewStat(
            value: '$bestStreak ${bestStreak == 1 ? 'day' : 'days'}',
            label: 'best streak',
          ),
        ],
      ),
    );
  }
}

class _OverviewStat extends StatelessWidget {
  const _OverviewStat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final onColor = theme.colorScheme.onPrimaryContainer;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          value,
          style: theme.textTheme.titleLarge?.copyWith(
            color: onColor,
            fontWeight: FontWeight.w800,
            height: 1.1,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            color: onColor,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _HabitManagementCard extends StatelessWidget {
  const _HabitManagementCard({
    super.key,
    required this.habit,
    required this.streak,
    required this.onEdit,
    required this.onDelete,
  });

  final Habit habit;
  final int streak;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final radius = BorderRadius.circular(20);

    return Material(
      color: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.6)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onEdit,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 4, 14),
          child: Row(
            children: <Widget>[
              HabitGlyph(habit: habit, size: 46),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      habit.title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (habit.note.isNotEmpty) ...<Widget>[
                      const SizedBox(height: 2),
                      Text(
                        habit.note,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 10,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: <Widget>[
                        HabitMetaLabel(
                          icon: habit.category.icon,
                          label: habit.category.label,
                        ),
                        HabitMetaLabel(
                          icon: Icons.repeat_rounded,
                          label: habit.repeatLabel,
                        ),
                        HabitMetaLabel(
                          icon: Icons.local_fire_department_outlined,
                          label: streakLabel(streak),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              PopupMenuButton<_HabitAction>(
                tooltip: 'Options for ${habit.title}',
                icon: Icon(
                  Icons.more_vert_rounded,
                  color: scheme.onSurfaceVariant,
                ),
                onSelected: (action) {
                  switch (action) {
                    case _HabitAction.edit:
                      onEdit();
                    case _HabitAction.delete:
                      onDelete();
                  }
                },
                itemBuilder: (context) => <PopupMenuEntry<_HabitAction>>[
                  PopupMenuItem<_HabitAction>(
                    value: _HabitAction.edit,
                    child: Row(
                      children: <Widget>[
                        Icon(
                          Icons.edit_outlined,
                          color: scheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 12),
                        const Text('Edit'),
                      ],
                    ),
                  ),
                  PopupMenuItem<_HabitAction>(
                    value: _HabitAction.delete,
                    child: Row(
                      children: <Widget>[
                        Icon(
                          Icons.delete_outline_rounded,
                          color: scheme.error,
                        ),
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
            ],
          ),
        ),
      ),
    );
  }
}
