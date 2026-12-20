import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../date_labels.dart';
import '../habit_store.dart';
import '../widgets/add_habit_sheet.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_card.dart';
import '../widgets/progress_ring.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key, required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final List<Habit> habits = store.habits;

    if (habits.isEmpty) {
      return EmptyState(
        icon: Icons.check_circle_outline,
        title: 'A fresh start',
        message: 'Add your first habit and check it off today.',
        actionLabel: 'Add a habit',
        onAction: () => showAddHabitSheet(context, store),
      );
    }

    final int total = habits.length;
    final int done = store.doneToday;
    final double progress = total == 0 ? 0 : done / total;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
      children: [
        Text(
          prettyDate(DateTime.now()),
          style: theme.textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 14),
        _ProgressCard(store: store, done: done, total: total, progress: progress),
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(
              child: Text(
                'Daily checklist',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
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
        const SizedBox(height: 12),
        for (final Habit habit in habits)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: HabitCard(
              habit: habit,
              done: habit.isDone(store.today),
              subtitle: _subtitle(habit),
              onToggle: () => _toggle(habit),
            ),
          ),
        if (store.allDoneToday) const _AllDoneCard(),
      ],
    );
  }

  String _subtitle(Habit habit) {
    if (habit.isDone(store.today)) {
      return 'Checked off today';
    }
    final int streak = habit.currentStreak(store.today);
    if (streak == 0) {
      return 'Tap the circle when done';
    }
    return '${dayCount(streak)} in a row. Keep it going.';
  }

  void _toggle(Habit habit) {
    final bool wasAllDone = store.allDoneToday;
    store.toggle(habit);
    if (!wasAllDone && store.allDoneToday) {
      HapticFeedback.mediumImpact();
    } else {
      HapticFeedback.lightImpact();
    }
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({
    required this.store,
    required this.done,
    required this.total,
    required this.progress,
  });

  final HabitStore store;
  final int done;
  final int total;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final int remaining = total - done;

    final String headline;
    final String detail;
    if (done == 0) {
      headline = 'Ready when you are';
      detail = 'Check off your first habit to get started.';
    } else if (done == total) {
      headline = 'All done for today';
      detail = 'Every habit is checked off. Enjoy the rest of your day.';
    } else {
      headline = 'Keep the momentum';
      detail = '$remaining ${remaining == 1 ? 'habit' : 'habits'} left to finish the day.';
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              ProgressRing(progress: progress, size: 96),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      headline,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      detail,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '$done of $total complete',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: scheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          FilledButton.icon(
            onPressed: () => showAddHabitSheet(context, store),
            icon: const Icon(Icons.add),
            label: const Text('Add habit'),
          ),
        ],
      ),
    );
  }
}

class _AllDoneCard extends StatelessWidget {
  const _AllDoneCard();

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(Icons.emoji_events_outlined, color: scheme.onPrimaryContainer),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'All habits checked off. Nice work today.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onPrimaryContainer,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
