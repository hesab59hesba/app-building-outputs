import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../utils/date_labels.dart';
import '../widgets/add_habit_sheet.dart';
import '../widgets/empty_state.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key, required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final today = dateOnly(DateTime.now());
        final habits = store.habits;
        final week = List<DateTime>.generate(
          7,
          (index) => DateTime(today.year, today.month, today.day - (6 - index)),
        );
        final weekCheckIns = week.fold<int>(
          0,
          (sum, day) => sum + store.doneCount(day),
        );
        final possible = habits.length * week.length;
        final weekRate = possible == 0 ? 0.0 : weekCheckIns / possible;
        final perfectDays = habits.isEmpty
            ? 0
            : week.where((day) => store.doneCount(day) == habits.length).length;

        return CustomScrollView(
          slivers: <Widget>[
            const SliverAppBar.large(title: Text('Progress')),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
              sliver: SliverList.list(
                children: <Widget>[
                  if (habits.isEmpty)
                    EmptyState(
                      icon: Icons.insights_rounded,
                      title: 'No progress yet',
                      message:
                          'Add your first habit, then check it off to see weekly progress and streaks here.',
                      actionLabel: 'Add a habit',
                      onAction: () => addHabitFromSheet(context, store),
                    )
                  else ...<Widget>[
                    _WeekSummaryCard(
                      rate: weekRate,
                      checkIns: weekCheckIns,
                      perfectDays: perfectDays,
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Last 7 days',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Column(
                          children: <Widget>[
                            for (var i = 0; i < week.length; i++) ...<Widget>[
                              if (i > 0)
                                const Divider(
                                  height: 1,
                                  indent: 16,
                                  endIndent: 16,
                                ),
                              _DayRow(
                                day: week[i],
                                done: store.doneCount(week[i]),
                                total: habits.length,
                                isToday: dayKey(week[i]) == dayKey(today),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Streaks',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Card(
                      child: Column(
                        children: <Widget>[
                          for (var i = 0; i < habits.length; i++) ...<Widget>[
                            if (i > 0)
                              const Divider(
                                height: 1,
                                indent: 16,
                                endIndent: 16,
                              ),
                            _StreakRow(
                              habit: habits[i],
                              today: today,
                              color: scheme,
                            ),
                          ],
                        ],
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

class _WeekSummaryCard extends StatelessWidget {
  const _WeekSummaryCard({
    required this.rate,
    required this.checkIns,
    required this.perfectDays,
  });

  final double rate;
  final int checkIns;
  final int perfectDays;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final perfectLabel =
        perfectDays == 1 ? '1 perfect day' : '$perfectDays perfect days';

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
              Icon(Icons.insights_rounded, color: scheme.secondary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Last 7 days',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                '${(rate * 100).round()}%',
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
              value: rate,
              minHeight: 10,
              backgroundColor: scheme.surfaceContainerHighest,
              color: scheme.tertiary,
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              _StatPill(
                icon: Icons.check_circle_rounded,
                label: '$checkIns check-ins',
              ),
              _StatPill(
                icon: Icons.local_fire_department_rounded,
                label: perfectLabel,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  const _StatPill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 18, color: scheme.onSurfaceVariant),
          const SizedBox(width: 6),
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _DayRow extends StatelessWidget {
  const _DayRow({
    required this.day,
    required this.done,
    required this.total,
    required this.isToday,
  });

  final DateTime day;
  final int done;
  final int total;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final fraction = total == 0 ? 0.0 : done / total;
    final complete = total > 0 && done == total;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: <Widget>[
          SizedBox(
            width: 84,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  isToday ? 'Today' : formatWeekdayShort(day),
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: isToday ? scheme.primary : scheme.onSurface,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  formatMonthDay(day),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        '$done of $total',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    Text(
                      '${(fraction * 100).round()}%',
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: fraction,
                    minHeight: 8,
                    backgroundColor: scheme.surfaceContainerHighest,
                    color: complete ? scheme.primary : scheme.tertiary,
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

class _StreakRow extends StatelessWidget {
  const _StreakRow({
    required this.habit,
    required this.today,
    required this.color,
  });

  final Habit habit;
  final DateTime today;
  final ColorScheme color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final streak = habit.currentStreak(today);
    final best = habit.bestStreak();

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: Container(
        width: 40,
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: color.secondaryContainer,
          shape: BoxShape.circle,
        ),
        child: Text(habit.emoji, style: const TextStyle(fontSize: 20)),
      ),
      title: Text(
        habit.name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: theme.textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: Text(
        best == 1 ? 'Best 1 day' : 'Best $best days',
        style: theme.textTheme.bodySmall?.copyWith(
          color: color.onSurfaceVariant,
        ),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(
            streak > 0
                ? Icons.local_fire_department_rounded
                : Icons.local_fire_department_outlined,
            size: 20,
            color: streak > 0 ? color.tertiary : color.outline,
          ),
          const SizedBox(width: 4),
          Text(
            '${streak}d',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
