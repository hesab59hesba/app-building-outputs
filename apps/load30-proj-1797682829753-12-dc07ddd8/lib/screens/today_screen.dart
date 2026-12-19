import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../utils/formatters.dart';
import '../widgets/animated_progress_bar.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_checklist_tile.dart';
import '../widgets/habit_editor_sheet.dart';
import '../widgets/progress_ring.dart';

/// The daily checklist: a greeting, today's progress, and the habits due today.
class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key, required this.store});

  final HabitStore store;

  Future<void> _openEditor(BuildContext context) {
    return showHabitEditor(context, store: store);
  }

  void _toggleHabit(Habit habit) {
    final bool nowCompleted = store.toggleCompletion(habit.id);
    if (nowCompleted) {
      HapticFeedback.lightImpact();
    } else {
      HapticFeedback.selectionClick();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (BuildContext context, Widget? child) {
        final ThemeData theme = Theme.of(context);
        final ColorScheme scheme = theme.colorScheme;
        final DateTime today = store.today;
        final DateTime now = store.currentTime;
        final List<Habit> scheduled = store.habitsScheduledOn(today);
        final int total = scheduled.length;
        final int completed =
            scheduled.where((Habit habit) => habit.isCompletedOn(today)).length;
        final double progress = total == 0 ? 0 : completed / total;
        final String dateLabel =
            MaterialLocalizations.of(context).formatFullDate(today);
        final bool hasAnyHabits = store.habits.isNotEmpty;

        return CustomScrollView(
          key: const PageStorageKey<String>('today-scroll'),
          primary: false,
          slivers: <Widget>[
            const SliverAppBar.large(
              pinned: true,
              title: Text('Today'),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              sliver: SliverList.list(
                children: <Widget>[
                  _DateGreeting(
                    dateLabel: dateLabel,
                    greeting: greetingForHour(now.hour),
                  ),
                  const SizedBox(height: 24),
                  if (total == 0)
                    EmptyState(
                      icon: hasAnyHabits
                          ? Icons.wb_sunny_outlined
                          : Icons.playlist_add_check_circle_rounded,
                      title: hasAnyHabits
                          ? 'A clear day'
                          : 'Start with one small habit',
                      message: hasAnyHabits
                          ? 'Nothing is scheduled for today. Add a habit or simply enjoy the pause.'
                          : 'Your daily checklist lives here. Add a habit you can repeat tomorrow, too.',
                      actionLabel: hasAnyHabits
                          ? 'Plan a habit'
                          : 'Add your first habit',
                      onAction: () => _openEditor(context),
                    )
                  else ...<Widget>[
                    _DailyProgressCard(
                      completed: completed,
                      total: total,
                      progress: progress,
                    ),
                    const SizedBox(height: 24),
                    _ChecklistHeading(completed: completed, total: total),
                    const SizedBox(height: 16),
                    for (var index = 0;
                        index < scheduled.length;
                        index++) ...<Widget>[
                      if (index > 0) const SizedBox(height: 16),
                      HabitChecklistTile(
                        key: ValueKey<String>('today-${scheduled[index].id}'),
                        habit: scheduled[index],
                        completed: scheduled[index].isCompletedOn(today),
                        streak: store.currentStreak(scheduled[index]),
                        onToggle: () => _toggleHabit(scheduled[index]),
                      ),
                    ],
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        key: const Key('today-new-habit-button'),
                        onPressed: () => _openEditor(context),
                        icon: const Icon(Icons.add_rounded),
                        label: const Text('New habit'),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Small steps, repeated daily, become routines.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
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

class _DateGreeting extends StatelessWidget {
  const _DateGreeting({required this.dateLabel, required this.greeting});

  final String dateLabel;
  final String greeting;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          dateLabel,
          style: theme.textTheme.labelLarge?.copyWith(
            color: scheme.primary,
          ),
        ),
        const SizedBox(height: 8),
        Text(greeting, style: theme.textTheme.headlineMedium),
        const SizedBox(height: 8),
        Text(
          'A calm place to check in with yourself and keep the routines that matter.',
          style: theme.textTheme.bodyLarge?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _DailyProgressCard extends StatelessWidget {
  const _DailyProgressCard({
    required this.completed,
    required this.total,
    required this.progress,
  });

  final int completed;
  final int total;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final int remaining = total - completed;

    final String message;
    if (completed >= total) {
      message = 'All done for today. Enjoy the rest of your day.';
    } else if (completed == 0) {
      message = 'A fresh start. One small step is enough.';
    } else if (completed * 2 >= total) {
      message = '$remaining to go. You are past the halfway mark.';
    } else {
      message = '$remaining to go. Take them one at a time.';
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Daily progress',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: scheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '$completed of $total',
                        style: theme.textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        total == 1 ? 'habit complete' : 'habits complete',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                ProgressRing(
                  value: progress,
                  semanticsLabel:
                      'Daily progress: $completed of $total habits complete, ${percentLabel(progress)}',
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        percentLabel(progress),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              message,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            AnimatedProgressBar(
              value: progress,
              color: scheme.primary,
              trackColor: scheme.surfaceContainerHighest,
            ),
          ],
        ),
      ),
    );
  }
}

class _ChecklistHeading extends StatelessWidget {
  const _ChecklistHeading({required this.completed, required this.total});

  final int completed;
  final int total;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool allDone = completed >= total;
    final int remaining = total - completed;

    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 12,
      runSpacing: 8,
      children: <Widget>[
        Text('Daily checklist', style: theme.textTheme.titleLarge),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color:
                allDone ? scheme.primaryContainer : scheme.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(99),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                allDone
                    ? Icons.check_circle_rounded
                    : Icons.pending_actions_rounded,
                size: 16,
                color: allDone
                    ? scheme.onPrimaryContainer
                    : scheme.onSurfaceVariant,
              ),
              const SizedBox(width: 6),
              Text(
                allDone ? 'All done' : '$remaining left',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: allDone
                      ? scheme.onPrimaryContainer
                      : scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
