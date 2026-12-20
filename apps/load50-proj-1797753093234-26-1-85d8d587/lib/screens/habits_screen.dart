import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../utils/formatters.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_editor_sheet.dart';
import '../widgets/habit_tile.dart';

enum _HabitAction { edit, delete }

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({super.key, required this.store});

  final HabitStore store;

  Future<void> _deleteHabit(BuildContext context, Habit habit) async {
    final confirmed = await showConfirmDialog(
      context,
      icon: Icons.delete_outline_rounded,
      title: 'Delete "${habit.name}"?',
      message: 'Its check-in history will be removed too. This cannot be undone.',
      confirmLabel: 'Delete',
      cancelLabel: 'Keep it',
      destructive: true,
    );
    if (!confirmed) return;

    HapticFeedback.mediumImpact();
    store.removeHabit(habit);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${habit.name} removed.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final habits = store.habits;
        final theme = Theme.of(context);
        final scheme = theme.colorScheme;

        return CustomScrollView(
          primary: false,
          slivers: [
            const SliverAppBar.large(title: Text('Habits')),
            if (habits.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: EmptyState(
                  icon: Icons.playlist_add_check_circle_outlined,
                  title: 'No habits yet',
                  message:
                      'Add the first thing you want to practice each day. You can always edit it later.',
                  actionLabel: 'Add a habit',
                  onAction: () => showHabitEditor(context, store: store),
                ),
              )
            else ...[
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      FilledButton.icon(
                        onPressed: () =>
                            showHabitEditor(context, store: store),
                        icon: const Icon(Icons.add_rounded),
                        label: const Text('Add a habit'),
                      ),
                      const SizedBox(height: 14),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Text(
                          '${habits.length} habit${habits.length == 1 ? '' : 's'} in your routine. Tap one to edit.',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 32),
                sliver: SliverList.separated(
                  itemCount: habits.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final habit = habits[index];
                    return _ManageHabitTile(
                      store: store,
                      habit: habit,
                      onEdit: () => showHabitEditor(
                        context,
                        store: store,
                        habit: habit,
                      ),
                      onDelete: () => _deleteHabit(context, habit),
                    );
                  },
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _ManageHabitTile extends StatelessWidget {
  const _ManageHabitTile({
    required this.store,
    required this.habit,
    required this.onEdit,
    required this.onDelete,
  });

  final HabitStore store;
  final Habit habit;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final radius = BorderRadius.circular(18);
    final streak = store.currentStreak(habit);
    final doneToday = habit.isDone(store.today);
    final details = [
      streakLabel(streak, short: true),
      checkInLabel(habit.totalCheckIns),
      if (doneToday) 'Done today',
    ].join(' · ');

    return Material(
      color: scheme.surfaceContainerHigh,
      borderRadius: radius,
      clipBehavior: Clip.antiAlias,
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              onTap: onEdit,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
                child: Row(
                  children: [
                    HabitEmoji(
                      emoji: habit.emoji,
                      colorIndex: habit.colorIndex,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            habit.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            details,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                              height: 1.3,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          PopupMenuButton<_HabitAction>(
            tooltip: 'Options for ${habit.name}',
            icon: const Icon(Icons.more_vert_rounded),
            position: PopupMenuPosition.under,
            onSelected: (action) {
              if (action == _HabitAction.edit) {
                onEdit();
              } else {
                onDelete();
              }
            },
            itemBuilder: (menuContext) => const [
              PopupMenuItem(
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
              PopupMenuItem(
                value: _HabitAction.delete,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.delete_outline_rounded),
                    SizedBox(width: 12),
                    Text('Delete habit'),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(width: 2),
        ],
      ),
    );
  }
}
