import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../utils/date_labels.dart';
import '../widgets/add_habit_sheet.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_emoji_badge.dart';
import '../widgets/surface_card.dart';
import '../widgets/week_dots.dart';

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({super.key, required this.store});

  final HabitStore store;

  Future<void> _addHabit(BuildContext context) {
    HapticFeedback.selectionClick();
    return showAddHabitSheet(context, store);
  }

  Future<void> _confirmRemove(BuildContext context, Habit habit) async {
    final scheme = Theme.of(context).colorScheme;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          icon: const Icon(Icons.delete_outline_rounded),
          title: Text('Remove ${habit.name}?'),
          content: const Text(
            'Its check-ins from this session will be cleared as well.',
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

    if (confirmed != true || !context.mounted) {
      return;
    }

    final index = store.habits.indexWhere((item) => item.id == habit.id);
    final removed = store.removeHabit(habit.id);
    if (removed == null) {
      return;
    }

    HapticFeedback.mediumImpact();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${removed.name} removed.'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () => store.restoreHabit(removed, index),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final habits = store.habits;
    final today = store.today;

    return CustomScrollView(
      key: const PageStorageKey<String>('habits-scroll'),
      slivers: <Widget>[
        const SliverAppBar.large(title: Text('Habits')),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
          sliver: SliverList.list(
            children: <Widget>[
              Text(
                'The routines you are building, one day at a time.',
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              if (habits.isEmpty)
                EmptyState(
                  icon: Icons.spa_outlined,
                  title: 'No habits yet',
                  message:
                      'Start with one small action you can repeat tomorrow.',
                  action: FilledButton.icon(
                    onPressed: () => _addHabit(context),
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Add a habit'),
                  ),
                )
              else ...<Widget>[
                for (final habit in habits)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _HabitOverviewCard(
                      habit: habit,
                      today: today,
                      onRemove: () => _confirmRemove(context, habit),
                    ),
                  ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => _addHabit(context),
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Add a habit'),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _HabitOverviewCard extends StatelessWidget {
  const _HabitOverviewCard({
    required this.habit,
    required this.today,
    required this.onRemove,
  });

  final Habit habit;
  final DateTime today;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final streak = habit.currentStreak(today);
    final weekCount = habit.completionsInLastDays(today, 7);
    final summary = streak > 0
        ? '${streakLabel(streak)}, $weekCount of 7 this week'
        : '$weekCount of 7 days this week';

    return SurfaceCard(
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: HabitEmojiBadge(
                  emoji: habit.emoji,
                  colorIndex: habit.colorIndex,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        habit.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        summary,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              PopupMenuButton<String>(
                tooltip: 'Options for ${habit.name}',
                icon: const Icon(Icons.more_vert_rounded),
                onSelected: (value) {
                  if (value == 'remove') {
                    onRemove();
                  }
                },
                itemBuilder: (context) {
                  return const <PopupMenuEntry<String>>[
                    PopupMenuItem<String>(
                      value: 'remove',
                      child: Row(
                        children: <Widget>[
                          Icon(Icons.delete_outline_rounded),
                          SizedBox(width: 12),
                          Flexible(
                            child: Text(
                              'Remove habit',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ];
                },
              ),
            ],
          ),
          const SizedBox(height: 14),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: WeekDots(
              isDone: habit.isDoneOn,
              today: today,
              dotSize: 26,
            ),
          ),
        ],
      ),
    );
  }
}
