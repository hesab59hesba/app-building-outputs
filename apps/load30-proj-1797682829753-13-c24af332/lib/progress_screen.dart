import 'package:flutter/material.dart';

import 'add_habit_sheet.dart';
import 'habit.dart';
import 'theme.dart';
import 'widgets.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key, required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final DateTime today = dayOnly(DateTime.now());
    final int total = store.totalHabits;
    final int doneToday = store.completedToday;
    final int todayPercent = total == 0 ? 0 : (doneToday / total * 100).round();

    int bestStreak = 0;
    int weekCheckIns = 0;
    for (final Habit habit in store.habits) {
      final int streak = habit.currentStreak(today);
      if (streak > bestStreak) {
        bestStreak = streak;
      }
      weekCheckIns += habit.doneInLastDays(7, today);
    }

    final List<_DayCount> week = List<_DayCount>.generate(7, (int index) {
      final DateTime date = DateTime(
        today.year,
        today.month,
        today.day - (6 - index),
      );
      final int count =
          store.habits.where((Habit habit) => habit.isDoneOn(date)).length;
      return _DayCount(date: date, done: count);
    });

    return Scaffold(
      appBar: AppBar(title: const Text('Progress')),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
          children: <Widget>[
            Text(
              'Small steps add up. Here is how your habits are going.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            if (store.isEmpty)
              EmptyState(
                icon: Icons.insights_rounded,
                title: 'Nothing to track yet',
                message:
                    'Add a habit and your streaks will start showing up here.',
                actionLabel: 'Add habit',
                onAction: () {
                  showAddHabitSheet(context, store);
                },
              )
            else ...<Widget>[
              LayoutBuilder(
                builder: (
                  BuildContext context,
                  BoxConstraints constraints,
                ) {
                  final double width = (constraints.maxWidth - 12) / 2;
                  return Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: <Widget>[
                      SizedBox(
                        width: width,
                        child: _StatCard(
                          icon: Icons.today_rounded,
                          label: 'Done today',
                          value: '$todayPercent%',
                          tint: scheme.primary,
                        ),
                      ),
                      SizedBox(
                        width: width,
                        child: _StatCard(
                          icon: Icons.local_fire_department_rounded,
                          label: 'Best current streak',
                          value: bestStreak == 1 ? '1 day' : '$bestStreak days',
                          tint: context.appColors.warning,
                        ),
                      ),
                      SizedBox(
                        width: width,
                        child: _StatCard(
                          icon: Icons.check_circle_outline_rounded,
                          label: 'Check-ins this week',
                          value: '$weekCheckIns',
                          tint: context.appColors.success,
                        ),
                      ),
                      SizedBox(
                        width: width,
                        child: _StatCard(
                          icon: Icons.checklist_rounded,
                          label: 'Habits tracked',
                          value: '$total',
                          tint: scheme.tertiary,
                        ),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 24),
              _WeekChart(week: week, total: total),
              const SizedBox(height: 24),
              const SectionHeader(title: 'Habit streaks'),
              const SizedBox(height: 12),
              for (final Habit habit in store.habits)
                _HabitStreakCard(habit: habit, today: today),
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

class _DayCount {
  const _DayCount({required this.date, required this.done});

  final DateTime date;
  final int done;
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.tint,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color tint;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: tint.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: tint, size: 22),
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _WeekChart extends StatelessWidget {
  const _WeekChart({required this.week, required this.total});

  final List<_DayCount> week;
  final int total;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Last 7 days',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Habits done each day',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            SizedBox(
              height: 172,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  for (int i = 0; i < week.length; i++)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        child: _DayBar(
                          day: week[i],
                          total: total,
                          isToday: i == week.length - 1,
                        ),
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

class _DayBar extends StatelessWidget {
  const _DayBar({
    required this.day,
    required this.total,
    required this.isToday,
  });

  final _DayCount day;
  final int total;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final double ratio = total == 0 ? 0 : day.done / total;
    final Color barColor =
        isToday ? scheme.primary : scheme.primary.withValues(alpha: 0.55);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisAlignment: MainAxisAlignment.end,
      children: <Widget>[
        Text(
          '${day.done}',
          textAlign: TextAlign.center,
          style: theme.textTheme.labelSmall?.copyWith(
            color: isToday ? scheme.primary : scheme.onSurfaceVariant,
            fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          height: 6 + (ratio * 88),
          decoration: BoxDecoration(
            color: ratio > 0 ? barColor : scheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          weekdayInitial(day.date),
          textAlign: TextAlign.center,
          style: theme.textTheme.labelSmall?.copyWith(
            color: isToday ? scheme.primary : scheme.onSurfaceVariant,
            fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _HabitStreakCard extends StatelessWidget {
  const _HabitStreakCard({required this.habit, required this.today});

  final Habit habit;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final Color accent = habitAccent(context, habit.color);
    final int streak = habit.currentStreak(today);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: <Widget>[
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                ),
                child: Icon(habit.icon, color: accent, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      habit.name,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: <Widget>[
                        for (int i = 0; i < 7; i++)
                          Padding(
                            padding: EdgeInsets.only(right: i == 6 ? 0 : 5),
                            child: Container(
                              width: 10,
                              height: 10,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: habit.isDoneOn(
                                  DateTime(
                                    today.year,
                                    today.month,
                                    today.day - (6 - i),
                                  ),
                                )
                                    ? accent
                                    : scheme.surfaceContainerHighest,
                                border: Border.all(
                                  color: scheme.outlineVariant
                                      .withValues(alpha: 0.6),
                                  width: 1,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  Text(
                    '$streak',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    streak == 1 ? 'day' : 'days',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
