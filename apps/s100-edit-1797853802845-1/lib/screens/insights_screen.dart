import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme/app_theme.dart';
import '../utils/dates.dart';
import '../widgets/add_habit_sheet.dart';
import '../widgets/empty_state.dart';

class InsightsScreen extends StatelessWidget {
  const InsightsScreen({super.key, required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Insights')),
      body: AnimatedBuilder(
        animation: store,
        builder: (BuildContext context, Widget? child) {
          final List<Habit> habits = store.habits;
          final DateTime today = dayOnly(DateTime.now());

          if (habits.isEmpty) {
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: <Widget>[
                EmptyState(
                  icon: Icons.insights_outlined,
                  title: 'Nothing to measure yet',
                  message:
                      'Track a habit for a few days and your progress will show up here.',
                  actionLabel: 'Add habit',
                  onAction: () => showHabitEditor(context, store),
                ),
              ],
            );
          }

          final int total = habits.length;
          int checkIns = 0;
          for (int i = 0; i < 7; i++) {
            checkIns += store.doneOn(addDays(today, -i));
          }
          final double week = store.weekProgress(today);

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: <Widget>[
              _WeekCard(
                store: store,
                today: today,
                weekProgress: week,
                checkIns: checkIns,
                possible: total * 7,
              ),
              const SizedBox(height: 24),
              Text(
                'Habit streaks',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              for (int i = 0; i < habits.length; i++) ...<Widget>[
                if (i > 0) const SizedBox(height: 10),
                _HabitInsightCard(habit: habits[i], today: today),
              ],
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () => showHabitEditor(context, store),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Add habit'),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Progress is based on the last seven days.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _WeekCard extends StatelessWidget {
  const _WeekCard({
    required this.store,
    required this.today,
    required this.weekProgress,
    required this.checkIns,
    required this.possible,
  });

  final HabitStore store;
  final DateTime today;
  final double weekProgress;
  final int checkIns;
  final int possible;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final int percent = (weekProgress * 100).round();

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: scheme.surfaceContainerHigh,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'This week',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '$checkIns of $possible check-ins',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  '$percent%',
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: percent >= 100
                        ? AppTheme.successOf(context)
                        : scheme.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: weekProgress,
                minHeight: 10,
                backgroundColor: scheme.surfaceContainerHighest,
                color: scheme.primary,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: <Widget>[
                for (int i = 6; i >= 0; i--)
                  Expanded(
                    child: _DayCell(
                      day: addDays(today, -i),
                      fraction: store.progressOn(addDays(today, -i)),
                      done: store.doneOn(addDays(today, -i)),
                      total: store.total,
                      isToday: i == 0,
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

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.fraction,
    required this.done,
    required this.total,
    required this.isToday,
  });

  final DateTime day;
  final double fraction;
  final int done;
  final int total;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool complete = total > 0 && done == total;

    return Semantics(
      label: '${fullDate(day)}: $done of $total habits done',
      child: Column(
        children: <Widget>[
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              weekdayShort(day),
              style: theme.textTheme.labelSmall?.copyWith(
                color: isToday ? scheme.primary : scheme.onSurfaceVariant,
                fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(height: 6),
          SizedBox(
            width: 30,
            height: 30,
            child: CircularProgressIndicator(
              value: fraction,
              strokeWidth: 4,
              strokeCap: StrokeCap.round,
              backgroundColor: scheme.surfaceContainerHighest,
              color: complete ? AppTheme.successOf(context) : scheme.primary,
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              '${day.day}',
              style: theme.textTheme.labelSmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HabitInsightCard extends StatelessWidget {
  const _HabitInsightCard({required this.habit, required this.today});

  final Habit habit;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final Color habitColor = Color(habit.colorValue);
    final int done = habit.doneInLastDays(7);

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: scheme.surfaceContainerHigh,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: habitColor.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    habit.emoji,
                    style: const TextStyle(fontSize: 20),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    habit.name,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '$done/7',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: scheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: <Widget>[
                for (int i = 6; i >= 0; i--)
                  Expanded(
                    child: _WeekPill(
                      done: habit.isDone(addDays(today, -i)),
                      color: habitColor,
                      letter: weekdayShort(addDays(today, -i)).substring(0, 1),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              '${habit.currentStreak} day streak · best ${habit.bestStreak}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WeekPill extends StatelessWidget {
  const _WeekPill({
    required this.done,
    required this.color,
    required this.letter,
  });

  final bool done;
  final Color color;
  final String letter;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Column(
        children: <Widget>[
          Container(
            height: 28,
            decoration: BoxDecoration(
              color: done ? color : scheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(8),
            ),
            child: done
                ? const Icon(
                    Icons.check_rounded,
                    size: 16,
                    color: Colors.white,
                  )
                : null,
          ),
          const SizedBox(height: 4),
          Text(
            letter,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
          ),
        ],
      ),
    );
  }
}
