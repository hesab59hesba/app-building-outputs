import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_scope.dart';
import '../theme.dart';
import '../widgets/add_habit_sheet.dart';
import '../widgets/empty_state.dart';
import '../widgets/progress_ring.dart';

const List<String> _weekdayLetters = <String>[
  '',
  'M',
  'T',
  'W',
  'T',
  'F',
  'S',
  'S',
];

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = HabitScope.of(context);
    final habits = store.habits;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final today = dateOnly(DateTime.now());
    final weekDays = List<DateTime>.generate(
      7,
      (index) => today.subtract(Duration(days: 6 - index)),
    );
    final possible = habits.length * 7;
    final doneTotal = habits.fold<int>(
      0,
      (sum, habit) => sum + habit.completedInRange(7, today),
    );
    final rate = possible == 0 ? 0.0 : doneTotal / possible;

    final children = <Widget>[
      if (habits.isEmpty)
        EmptyState(
          icon: Icons.insights_rounded,
          title: 'No progress to show yet',
          message: 'Add a habit and check it off to see your weekly progress.',
          action: FilledButton.icon(
            onPressed: () => showHabitSheet(context),
            icon: const Icon(Icons.add),
            label: const Text('Add a habit'),
          ),
        )
      else ...[
        _WeekSummaryCard(
          rate: rate,
          doneTotal: doneTotal,
          possible: possible,
          habitCount: habits.length,
        ),
        const SizedBox(height: 20),
        _WeekChart(habits: habits, days: weekDays, today: today),
        const SizedBox(height: 24),
        Text(
          'By habit',
          style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 12),
        for (final habit in habits)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _HabitStatCard(habit: habit, today: today),
          ),
      ],
    ];

    return CustomScrollView(
      slivers: [
        SliverAppBar.large(
          title: const Text('Progress'),
          backgroundColor: scheme.surface,
          surfaceTintColor: Colors.transparent,
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
          sliver: SliverList.list(children: children),
        ),
      ],
    );
  }
}

class _WeekSummaryCard extends StatelessWidget {
  const _WeekSummaryCard({
    required this.rate,
    required this.doneTotal,
    required this.possible,
    required this.habitCount,
  });

  final double rate;
  final int doneTotal;
  final int possible;
  final int habitCount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final percent = (rate * 100).round();
    final complete = rate >= 1;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          ProgressRing(
            value: rate,
            size: 78,
            strokeWidth: 8,
            color: complete ? scheme.success : scheme.primary,
            center: Text(
              '$percent%',
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Last 7 days',
                  style: textTheme.labelLarge?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$doneTotal of $possible checks',
                  style: textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  habitCount == 1
                      ? 'Across 1 habit'
                      : 'Across $habitCount habits',
                  style: textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _WeekChart extends StatelessWidget {
  const _WeekChart({
    required this.habits,
    required this.days,
    required this.today,
  });

  final List<Habit> habits;
  final List<DateTime> days;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final localizations = MaterialLocalizations.of(context);

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'This week',
            style: textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 18),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (var i = 0; i < days.length; i += 1) ...[
                if (i > 0) const SizedBox(width: 6),
                Expanded(
                  child: _ChartBar(
                    day: days[i],
                    done: habits.where((h) => h.isDone(days[i])).length,
                    total: habits.length,
                    isToday: isSameDay(days[i], today),
                    label: _weekdayLetters[days[i].weekday],
                    semanticsLabel:
                        '${localizations.formatFullDate(days[i])}, '
                        '${habits.where((h) => h.isDone(days[i])).length} '
                        'of ${habits.length} done',
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _ChartBar extends StatelessWidget {
  const _ChartBar({
    required this.day,
    required this.done,
    required this.total,
    required this.isToday,
    required this.label,
    required this.semanticsLabel,
  });

  final DateTime day;
  final int done;
  final int total;
  final bool isToday;
  final String label;
  final String semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final fraction = total == 0 ? 0.0 : done / total;
    final height = done == 0 ? 4.0 : 96.0 * fraction + 6.0;
    final full = total > 0 && done == total;

    final Color barColor;
    if (done == 0) {
      barColor = scheme.outlineVariant;
    } else if (full) {
      barColor = scheme.success;
    } else if (isToday) {
      barColor = scheme.primary;
    } else {
      barColor = scheme.primaryContainer;
    }

    return Semantics(
      label: semanticsLabel,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ExcludeSemantics(
            child: Text(
              '$done',
              style: textTheme.labelSmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(height: 6),
          ExcludeSemantics(
            child: SizedBox(
              height: 102,
              child: Align(
                alignment: Alignment.bottomCenter,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 400),
                  curve: Curves.easeOutCubic,
                  width: 18,
                  height: height,
                  decoration: BoxDecoration(
                    color: barColor,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(8),
                      bottom: Radius.circular(4),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          ExcludeSemantics(
            child: Text(
              label,
              style: textTheme.labelSmall?.copyWith(
                color: isToday ? scheme.primary : scheme.onSurfaceVariant,
                fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HabitStatCard extends StatelessWidget {
  const _HabitStatCard({required this.habit, required this.today});

  final Habit habit;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final rate = habit.completionRate(7, today);
    final completed = habit.completedInRange(7, today);
    final streak = habit.currentStreak(today);

    final String streakLabel;
    if (streak == 0) {
      streakLabel = 'No streak yet';
    } else if (streak == 1) {
      streakLabel = '1 day streak';
    } else {
      streakLabel = '$streak day streak';
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHighest,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  habit.emoji,
                  style: const TextStyle(fontSize: 20),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      habit.name,
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$streakLabel · $completed of 7 days',
                      style: textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${(rate * 100).round()}%',
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: rate,
              minHeight: 8,
              backgroundColor: scheme.surfaceContainerHighest,
              color: rate >= 1 ? scheme.success : scheme.primary,
            ),
          ),
        ],
      ),
    );
  }
}
