import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../widgets/empty_state.dart';

enum _HabitAction { edit, delete }

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({
    super.key,
    required this.store,
    required this.onAddHabit,
    required this.onEditHabit,
    required this.onDeleteHabit,
  });

  final HabitStore store;
  final VoidCallback onAddHabit;
  final ValueChanged<Habit> onEditHabit;
  final ValueChanged<Habit> onDeleteHabit;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, child) {
        final scheme = Theme.of(context).colorScheme;
        final textTheme = Theme.of(context).textTheme;
        final habits = store.habits;
        final count = habits.length;

        final children = <Widget>[
          Text(
            count == 0
                ? 'Your daily routine'
                : '$count daily ${count == 1 ? 'habit' : 'habits'}',
            style: textTheme.titleLarge?.copyWith(color: scheme.onSurface),
          ),
          const SizedBox(height: 4),
          Text(
            count == 0
                ? 'Start with one small action you can repeat every day.'
                : 'Keep each one small enough to repeat. Use the menu to edit or remove a habit.',
            style: textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 20),
        ];

        if (count == 0) {
          children.add(
            EmptyState(
              icon: Icons.add_task_rounded,
              title: 'No habits yet',
              message:
                  'Add a small daily action. You can always edit it later.',
              actionLabel: 'New habit',
              onAction: onAddHabit,
            ),
          );
        } else {
          children.addAll([
            for (final habit in habits)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _HabitManageCard(
                  habit: habit,
                  streak: habit.currentStreak(store.today),
                  onEdit: () => onEditHabit(habit),
                  onDelete: () => onDeleteHabit(habit),
                ),
              ),
            const SizedBox(height: 4),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: onAddHabit,
                icon: const Icon(Icons.add_rounded),
                label: const Text('New habit'),
              ),
            ),
          ]);
        }

        children.add(const SizedBox(height: 16));

        return CustomScrollView(
          key: const PageStorageKey<String>('habits-scroll'),
          slivers: [
            const SliverAppBar.large(pinned: true, title: Text('Habits')),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
              sliver: SliverList(delegate: SliverChildListDelegate(children)),
            ),
          ],
        );
      },
    );
  }
}

class _HabitManageCard extends StatelessWidget {
  const _HabitManageCard({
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
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final streakLabel = streak == 0
        ? 'No streak yet'
        : streak == 1
            ? '1 day streak'
            : '$streak day streak';

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 6, 14),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.45),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: habit.color.withValues(alpha: 0.14),
            ),
            child: Text(habit.emoji, style: const TextStyle(fontSize: 24)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  habit.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleMedium?.copyWith(
                    color: scheme.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'Daily · $streakLabel',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          PopupMenuButton<_HabitAction>(
            tooltip: 'Options for ${habit.title}',
            icon: Icon(Icons.more_vert_rounded, color: scheme.onSurfaceVariant),
            onSelected: (action) {
              if (action == _HabitAction.edit) {
                onEdit();
              } else {
                onDelete();
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem<_HabitAction>(
                value: _HabitAction.edit,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.edit_outlined),
                    SizedBox(width: 12),
                    Text('Edit habit'),
                  ],
                ),
              ),
              PopupMenuItem<_HabitAction>(
                value: _HabitAction.delete,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.delete_outline_rounded, color: scheme.error),
                    const SizedBox(width: 12),
                    Text('Delete habit', style: TextStyle(color: scheme.error)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
