import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../utils/date_labels.dart';
import '../widgets/add_habit_sheet.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_checklist_tile.dart';
import '../widgets/progress_ring.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key, required this.store});

  final HabitStore store;

  void _toggleHabit(Habit habit) {
    HapticFeedback.selectionClick();
    store.toggle(habit.id);
  }

  Future<void> _addHabit(BuildContext context) {
    HapticFeedback.selectionClick();
    return showAddHabitSheet(context, store);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final today = store.today;
    final habits = store.habits;
    final total = habits.length;
    final done = store.completedToday;
    final progress = store.todayProgress;

    return CustomScrollView(
      key: const PageStorageKey<String>('today-scroll'),
      slivers: <Widget>[
        const SliverAppBar.large(title: Text('Today')),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
          sliver: SliverList.list(
            children: <Widget>[
              Text(
                longDate(today),
                style: theme.textTheme.titleMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 16),
              _TodaySummary(
                done: done,
                total: total,
                progress: progress,
              ),
              const SizedBox(height: 24),
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      'Daily checklist',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (total > 0) ...<Widget>[
                    const SizedBox(width: 12),
                    _CountPill(label: '$done of $total'),
                  ],
                ],
              ),
              const SizedBox(height: 12),
              if (habits.isEmpty)
                EmptyState(
                  icon: Icons.checklist_rounded,
                  title: 'A calm place to begin',
                  message:
                      'Add one small habit and it will appear here as a daily checklist.',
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
                    child: HabitChecklistTile(
                      habit: habit,
                      today: today,
                      onToggle: () => _toggleHabit(habit),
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

class _TodaySummary extends StatelessWidget {
  const _TodaySummary({
    required this.done,
    required this.total,
    required this.progress,
  });

  final int done;
  final int total;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final foreground = scheme.onPrimaryContainer;

    final String headline;
    final String subtitle;
    final String note;
    if (total == 0) {
      headline = 'A fresh start';
      subtitle = 'Add one small habit to begin.';
      note = 'Pick one tiny routine. Consistency grows from there.';
    } else if (done == total) {
      headline = 'All done for today';
      subtitle = '$done of $total habits complete';
      note = 'Everything is checked off. Enjoy the rest of your day.';
    } else if (done == 0) {
      headline = 'A gentle beginning';
      subtitle = '0 of $total habits complete';
      note = 'Your checklist is ready when you are.';
    } else {
      headline = 'Building momentum';
      subtitle = '$done of $total habits complete';
      note = '${total - done} to go. Small steps add up.';
    }

    final percent = (progress * 100).round();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      headline,
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: foreground,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: foreground.withValues(alpha: 0.86),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              ProgressRing(
                value: progress,
                size: 88,
                color: foreground,
                trackColor: foreground.withValues(alpha: 0.18),
                center: Text(
                  '$percent%',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: foreground,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: total == 0 ? 0 : progress,
              minHeight: 10,
              color: foreground,
              backgroundColor: foreground.withValues(alpha: 0.16),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Icon(
                  Icons.auto_awesome_rounded,
                  size: 18,
                  color: foreground,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  note,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: foreground.withValues(alpha: 0.9),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CountPill extends StatelessWidget {
  const _CountPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: theme.textTheme.labelLarge?.copyWith(
          color: scheme.onSurfaceVariant,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
