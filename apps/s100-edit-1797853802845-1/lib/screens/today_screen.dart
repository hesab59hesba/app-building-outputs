import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme/app_theme.dart';
import '../utils/dates.dart';
import '../widgets/add_habit_sheet.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_check_tile.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key, required this.store});

  final HabitStore store;

  void _openAdd(BuildContext context) {
    showHabitEditor(context, store);
  }

  void _toggle(Habit habit) {
    HapticFeedback.lightImpact();
    store.toggle(habit, DateTime.now());
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final DateTime now = DateTime.now();

    return Scaffold(
      appBar: AppBar(title: const Text('Today')),
      body: AnimatedBuilder(
        animation: store,
        builder: (BuildContext context, Widget? child) {
          final List<Habit> habits = store.habits;
          final int total = habits.length;
          final int done = store.doneToday;
          final double progress = store.todayProgress;

          final List<Widget> children = <Widget>[
            Text(
              fullDate(now),
              style: theme.textTheme.titleSmall?.copyWith(
                color: scheme.onSurfaceVariant,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 12),
          ];

          if (total == 0) {
            children.add(
              EmptyState(
                icon: Icons.checklist_rounded,
                title: 'No habits yet',
                message:
                    'Add a habit and start a small daily streak. One step is enough.',
                actionLabel: 'Add habit',
                onAction: () => _openAdd(context),
              ),
            );
          } else {
            children
              ..add(
                _ProgressCard(done: done, total: total, progress: progress),
              )
              ..add(const SizedBox(height: 24))
              ..add(
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        'Daily checklist',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '$done of $total',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              )
              ..add(const SizedBox(height: 12));

            for (int i = 0; i < habits.length; i++) {
              final Habit habit = habits[i];
              if (i > 0) {
                children.add(const SizedBox(height: 10));
              }
              children.add(
                HabitCheckTile(
                  habit: habit,
                  done: habit.isDone(now),
                  onTap: () => _toggle(habit),
                ),
              );
            }

            children
              ..add(const SizedBox(height: 24))
              ..add(
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => _openAdd(context),
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Add habit'),
                  ),
                ),
              );
          }

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: children,
          );
        },
      ),
    );
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({
    required this.done,
    required this.total,
    required this.progress,
  });

  final int done;
  final int total;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool allDone = total > 0 && done == total;
    final Color ringColor =
        allDone ? AppTheme.successOf(context) : scheme.primary;

    final String message;
    if (allDone) {
      message = 'All done for today. Lovely work.';
    } else if (done == 0) {
      message = 'A fresh day. Start with one habit.';
    } else {
      message = '${total - done} left to finish the day.';
    }

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: scheme.surfaceContainerHigh,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: <Widget>[
            SizedBox(
              width: 68,
              height: 68,
              child: Stack(
                alignment: Alignment.center,
                children: <Widget>[
                  SizedBox.expand(
                    child: CircularProgressIndicator(
                      value: progress,
                      strokeWidth: 7,
                      strokeCap: StrokeCap.round,
                      backgroundColor: scheme.surfaceContainerHighest,
                      color: ringColor,
                    ),
                  ),
                  Text(
                    '${(progress * 100).round()}%',
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 18),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    '$done of $total done',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    message,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
