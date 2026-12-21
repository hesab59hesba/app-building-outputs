import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../utils/date_labels.dart';
import '../widgets/add_habit_sheet.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_tile.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key, required this.store});

  final HabitStore store;

  Future<void> _openAddHabit(BuildContext context) =>
      addHabitFromSheet(context, store);

  void _toggleHabit(Habit habit, DateTime today) {
    store.toggleHabit(habit.id, today);
    if (store.hapticsEnabled) {
      HapticFeedback.lightImpact();
    }
  }

  void _deleteHabit(BuildContext context, Habit habit) {
    final index = store.habits.indexWhere((item) => item.id == habit.id);
    final removed = store.removeHabit(habit.id);
    if (removed == null) return;

    if (store.hapticsEnabled) {
      HapticFeedback.mediumImpact();
    }
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text('${removed.name} removed'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => store.restoreHabit(removed, index: index),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final today = dateOnly(DateTime.now());
        final habits = store.habits;
        final total = habits.length;
        final done = store.doneCount(today);

        return CustomScrollView(
          slivers: <Widget>[
            const SliverAppBar.large(title: Text('Stress 51')),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
              sliver: SliverList.list(
                children: <Widget>[
                  Text(
                    'Today',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    formatFullDate(today),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _DailyProgressCard(done: done, total: total),
                  const SizedBox(height: 24),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          'Daily checklist',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Text(
                        '$done of $total done',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (habits.isEmpty)
                    EmptyState(
                      icon: Icons.checklist_rounded,
                      title: 'No habits yet',
                      message:
                          'Pick one small thing to repeat today. You can add more later.',
                      actionLabel: 'Add your first habit',
                      onAction: () => _openAddHabit(context),
                    )
                  else ...<Widget>[
                    for (final habit in habits)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: HabitTile(
                          habit: habit,
                          done: habit.isDone(today),
                          streak: habit.currentStreak(today),
                          onToggle: () => _toggleHabit(habit, today),
                          onDelete: () => _deleteHabit(context, habit),
                        ),
                      ),
                    const SizedBox(height: 8),
                    FilledButton.icon(
                      onPressed: () => _openAddHabit(context),
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Add habit'),
                    ),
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

class _DailyProgressCard extends StatelessWidget {
  const _DailyProgressCard({required this.done, required this.total});

  final int done;
  final int total;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final allDone = total > 0 && done == total;
    final fraction = total == 0 ? 0.0 : done / total;

    final String message;
    if (total == 0) {
      message = 'Add a habit to start your first checklist.';
    } else if (allDone) {
      message = 'Every habit checked off. Enjoy the rest of your day.';
    } else {
      message = '$done of $total complete. ${total - done} to go.';
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(
                allDone ? Icons.check_circle_rounded : Icons.today_rounded,
                color: allDone ? scheme.primary : scheme.secondary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Daily progress',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                '${(fraction * 100).round()}%',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: scheme.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: fraction,
              minHeight: 10,
              backgroundColor: scheme.surfaceContainerHighest,
              color: allDone ? scheme.primary : scheme.tertiary,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            message,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
