import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'add_habit_sheet.dart';
import 'habit.dart';
import 'theme.dart';
import 'widgets.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key, required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final DateTime now = DateTime.now();
    final DateTime today = dayOnly(now);
    final int total = store.totalHabits;
    final int done = store.completedToday;

    return Scaffold(
      appBar: AppBar(title: const Text('Today')),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
          children: <Widget>[
            Text(
              formatLongDate(now),
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 16),
            _ProgressCard(done: done, total: total),
            const SizedBox(height: 24),
            SectionHeader(
              title: 'Daily checklist',
              trailing: total == 0 ? null : '$done of $total',
            ),
            const SizedBox(height: 12),
            if (store.isEmpty)
              EmptyState(
                icon: Icons.playlist_add_check_rounded,
                title: 'No habits yet',
                message:
                    'Add one small habit and it will show up here every day.',
                actionLabel: 'Add habit',
                onAction: () {
                  showAddHabitSheet(context, store);
                },
              )
            else ...<Widget>[
              for (final Habit habit in store.habits)
                HabitTile(
                  habit: habit,
                  day: today,
                  onToggle: () {
                    HapticFeedback.selectionClick();
                    store.toggleHabit(habit.id, today);
                  },
                ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () {
                    showAddHabitSheet(context, store);
                  },
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Add habit'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({required this.done, required this.total});

  final int done;
  final int total;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final AppSemanticColors semantic = context.appColors;
    final double progress = total == 0 ? 0 : done / total;
    final bool complete = total > 0 && done == total;
    final Color accent = complete ? semantic.success : scheme.primary;
    final int percent = (progress * 100).round();

    String message;
    if (total == 0) {
      message = 'Add a habit to start your daily checklist.';
    } else if (complete) {
      message = 'All done for today. Enjoy the momentum.';
    } else if (done == 0) {
      message = 'A fresh day. Check off the first one.';
    } else {
      final int left = total - done;
      message = left == 1
          ? 'One left to finish the day. Keep it steady.'
          : '$left left to finish the day. Keep it steady.';
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: <Widget>[
            SizedBox(
              width: 76,
              height: 76,
              child: Stack(
                alignment: Alignment.center,
                children: <Widget>[
                  SizedBox.expand(
                    child: TweenAnimationBuilder<double>(
                      tween: Tween<double>(begin: 0, end: progress),
                      duration: const Duration(milliseconds: 450),
                      curve: Curves.easeOutCubic,
                      builder: (
                        BuildContext context,
                        double value,
                        Widget? child,
                      ) {
                        return CircularProgressIndicator(
                          value: value,
                          strokeWidth: 8,
                          strokeCap: StrokeCap.round,
                          backgroundColor: scheme.surfaceContainerHighest,
                          color: accent,
                        );
                      },
                    ),
                  ),
                  Text(
                    '$percent%',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    total == 0 ? 'Ready when you are' : '$done of $total done',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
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
