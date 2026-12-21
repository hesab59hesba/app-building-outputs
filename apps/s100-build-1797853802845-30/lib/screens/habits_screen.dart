import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../widgets/add_habit_sheet.dart';
import '../widgets/empty_state.dart';

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({super.key, required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, child) {
        final habits = store.habits;
        final today = store.today;

        return CustomScrollView(
          slivers: <Widget>[
            const SliverAppBar.large(title: Text('My habits')),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              sliver: SliverList(
                delegate: SliverChildListDelegate(<Widget>[
                  if (habits.isEmpty)
                    EmptyState(
                      icon: Icons.playlist_add_check_circle_outlined,
                      title: 'No habits yet',
                      message:
                          'Add one small action to start your daily checklist.',
                      actionLabel: 'Add a habit',
                      onAction: () => showAddHabitSheet(context, store),
                    )
                  else ...<Widget>[
                    Text(
                      'Your daily routine',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      habits.length == 1
                          ? '1 habit is part of your 30-day reset.'
                          : '${habits.length} habits are part of your 30-day reset.',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () => showAddHabitSheet(context, store),
                        icon: const Icon(Icons.add_rounded),
                        label: const Text('Add a habit'),
                      ),
                    ),
                    const SizedBox(height: 24),
                    for (var i = 0; i < habits.length; i += 1) ...<Widget>[
                      _HabitManageTile(
                        habit: habits[i],
                        today: today,
                        onRemove: () => _confirmRemove(
                          context,
                          store,
                          habits[i],
                        ),
                      ),
                      if (i != habits.length - 1) const SizedBox(height: 12),
                    ],
                  ],
                ]),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _HabitManageTile extends StatelessWidget {
  const _HabitManageTile({
    required this.habit,
    required this.today,
    required this.onRemove,
  });

  final Habit habit;
  final DateTime today;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final streak = habit.currentStreak(today);
    final monthCount = habit.completionsInLast(30, today);
    final subtitle = streak > 0
        ? (streak == 1 ? '1-day streak' : '$streak-day streak')
        : '$monthCount check-ins in the last 30 days';

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 4, 14),
        child: Row(
          children: <Widget>[
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: scheme.secondaryContainer,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(habit.icon, color: scheme.onSecondaryContainer),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    habit.name,
                    style: text.titleMedium?.copyWith(color: scheme.onSurface),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: text.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            PopupMenuButton<String>(
              tooltip: 'Options for ${habit.name}',
              icon: const Icon(Icons.more_vert_rounded),
              position: PopupMenuPosition.under,
              onSelected: (value) {
                if (value == 'remove') {
                  onRemove();
                }
              },
              itemBuilder: (context) => <PopupMenuEntry<String>>[
                PopupMenuItem<String>(
                  value: 'remove',
                  child: Row(
                    children: <Widget>[
                      Icon(Icons.delete_outline_rounded, color: scheme.error),
                      const SizedBox(width: 12),
                      const Text('Remove'),
                    ],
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

Future<void> _confirmRemove(
  BuildContext context,
  HabitStore store,
  Habit habit,
) async {
  final messenger = ScaffoldMessenger.of(context);
  final scheme = Theme.of(context).colorScheme;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        icon: Icon(Icons.delete_outline_rounded, color: scheme.error),
        title: Text('Remove ${habit.name}?'),
        content: const Text(
          'Its check-ins will be removed from your progress.',
        ),
        actions: <Widget>[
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
            child: const Text('Remove'),
          ),
        ],
      );
    },
  );

  if (confirmed != true) {
    return;
  }
  store.removeHabit(habit.id);
  HapticFeedback.mediumImpact();
  messenger.showSnackBar(
    SnackBar(content: Text('${habit.name} removed')),
  );
}
