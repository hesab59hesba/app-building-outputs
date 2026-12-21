import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../widgets/calm_empty_state.dart';
import '../widgets/habit_editor_sheet.dart';
import '../widgets/habit_glyph.dart';

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({super.key, required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      body: ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          final habits = store.habits;

          return CustomScrollView(
            slivers: [
              SliverAppBar.large(
                title: const Text('Habits'),
                actions: [
                  IconButton(
                    tooltip: 'New habit',
                    onPressed: () => showHabitEditor(context, store),
                    icon: const Icon(Icons.add_rounded),
                  ),
                  const SizedBox(width: 8),
                ],
              ),
              if (habits.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: CalmEmptyState(
                    icon: Icons.spa_outlined,
                    title: 'No habits yet',
                    message:
                        'Add a small routine you want to repeat each day. You can edit or remove it anytime.',
                    actionLabel: 'Create a habit',
                    onAction: () => showHabitEditor(context, store),
                  ),
                )
              else ...[
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Your routines',
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          habits.length == 1
                              ? '1 habit, kept gently.'
                              : '${habits.length} habits, kept gently.',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  sliver: SliverList.separated(
                    itemCount: habits.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 12),
                    itemBuilder: (context, index) => _HabitManageTile(
                      store: store,
                      habit: habits[index],
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
                  sliver: SliverToBoxAdapter(
                    child: FilledButton.icon(
                      onPressed: () => showHabitEditor(context, store),
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('New habit'),
                    ),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _HabitManageTile extends StatelessWidget {
  const _HabitManageTile({required this.store, required this.habit});

  final HabitStore store;
  final Habit habit;

  Future<void> _confirmDelete(BuildContext context) async {
    final scheme = Theme.of(context).colorScheme;
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete habit?'),
        content: Text(
          '"${habit.name}" and its check-in history will be removed.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: scheme.error),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      store.removeHabit(habit);
      HapticFeedback.mediumImpact();
      messenger.showSnackBar(
        const SnackBar(content: Text('Habit deleted')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final streak = store.currentStreak(habit);
    final total = habit.completions.length;
    final checkIns = total == 1 ? '1 check-in' : '$total check-ins';
    final subtitle =
        streak > 0 ? '$streak day streak · $checkIns' : checkIns;

    return Material(
      color: scheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => showHabitEditor(context, store, habit: habit),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 4, 12),
          child: Row(
            children: [
              HabitGlyph(habit: habit),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      habit.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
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
                      showHabitEditor(context, store, habit: habit);
                    case _HabitAction.delete:
                      _confirmDelete(context);
                  }
                },
                itemBuilder: (context) => const [
                  PopupMenuItem<_HabitAction>(
                    value: _HabitAction.edit,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.edit_outlined),
                        SizedBox(width: 12),
                        Text('Edit'),
                      ],
                    ),
                  ),
                  PopupMenuItem<_HabitAction>(
                    value: _HabitAction.delete,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.delete_outline_rounded),
                        SizedBox(width: 12),
                        Text('Delete'),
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

enum _HabitAction { edit, delete }
