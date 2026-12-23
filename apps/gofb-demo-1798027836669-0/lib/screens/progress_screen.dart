import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({
    super.key,
    required this.store,
    required this.onGoToToday,
  });

  final HabitStore store;
  final VoidCallback onGoToToday;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final theme = Theme.of(context);
        final scheme = theme.colorScheme;
        final days = store.lastSevenDays();
        final habits = store.habits;
        final totalDone = days.fold<int>(0, (sum, day) => sum + day.done);
        final totalScheduled =
            days.fold<int>(0, (sum, day) => sum + day.scheduled);
        final overall = totalScheduled == 0 ? 0.0 : totalDone / totalScheduled;

        return Scaffold(
          body: CustomScrollView(
            slivers: [
              const SliverAppBar.large(title: Text('Progress')),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                sliver: SliverList.list(
                  children: [
                    if (habits.isEmpty)
                      _EmptyProgress(onGoToToday: onGoToToday)
                    else ...[
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Text(
                          'A look at the last seven days of check-ins.',
                          style: theme.textTheme.bodyLarge
                              ?.copyWith(color: scheme.onSurfaceVariant),
                        ),
                      ),
                      const SizedBox(height: 16),
                      _WeekOverviewCard(
                        days: days,
                        totalDone: totalDone,
                        totalScheduled: totalScheduled,
                        overall: overall,
                      ),
                      const SizedBox(height: 16),
                      _WeekChartCard(days: days, today: store.today),
                      const SizedBox(height: 24),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Text(
                          'By habit',
                          style: theme.textTheme.titleLarge,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 4),
                        child: _Legend(),
                      ),
                      const SizedBox(height: 12),
                      for (final habit in habits) ...[
                        _HabitHistoryCard(
                          habit: habit,
                          days: days,
                          streak: store.streakFor(habit),
                        ),
                        const SizedBox(height: 12),
                      ],
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _WeekOverviewCard extends StatelessWidget {
  const _WeekOverviewCard({
    required this.days,
    required this.totalDone,
    required this.totalScheduled,
    required this.overall,
  });

  final List<DayProgress> days;
  final int totalDone;
  final int totalScheduled;
  final double overall;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final percent = (overall * 100).round();

    final String headline;
    if (totalScheduled == 0) {
      headline = 'No check-ins scheduled yet this week';
    } else if (overall >= 1) {
      headline = 'A perfect week so far';
    } else if (overall >= 0.7) {
      headline = 'Strong week, keep it rolling';
    } else if (overall >= 0.4) {
      headline = 'Good momentum building';
    } else {
      headline = 'Every check-in counts';
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Last 7 days', style: theme.textTheme.titleMedium),
                    const SizedBox(height: 2),
                    Text(
                      formatDayRange(days.first.day, days.last.day),
                      style: theme.textTheme.bodySmall
                          ?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Text(
                '$percent%',
                style: theme.textTheme.headlineMedium?.copyWith(
                  color: scheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: overall),
              duration: const Duration(milliseconds: 550),
              curve: Curves.easeOutCubic,
              builder: (context, value, _) {
                return LinearProgressIndicator(
                  value: value,
                  minHeight: 10,
                  backgroundColor: scheme.surfaceContainerHighest,
                  valueColor: AlwaysStoppedAnimation<Color>(scheme.primary),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          Text(
            totalScheduled == 0
                ? 'Nothing was scheduled in this window.'
                : '$totalDone of $totalScheduled check-ins completed',
            style: theme.textTheme.bodyMedium
                ?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 4),
          Text(
            headline,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: successColor(scheme),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _WeekChartCard extends StatelessWidget {
  const _WeekChartCard({required this.days, required this.today});

  final List<DayProgress> days;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final summary = days.map((day) {
      final label = kWeekdayLong[day.day.weekday - 1];
      if (day.scheduled == 0) return '$label: nothing scheduled';
      return '$label: ${day.done} of ${day.scheduled} done';
    }).join('. ');

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Daily completion', style: theme.textTheme.titleMedium),
          const SizedBox(height: 16),
          Semantics(
            container: true,
            label: 'Daily completion for the last seven days. $summary.',
            child: ExcludeSemantics(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (final day in days) ...[
                    Expanded(
                      child: _DayBar(
                        day: day,
                        isToday: dayKey(day.day) == dayKey(today),
                      ),
                    ),
                    if (day != days.last) const SizedBox(width: 8),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DayBar extends StatelessWidget {
  const _DayBar({required this.day, required this.isToday});

  final DayProgress day;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    final Color barColor;
    if (day.scheduled == 0) {
      barColor = scheme.surfaceContainerHighest;
    } else if (day.isComplete) {
      barColor = isToday
          ? scheme.primary
          : Color.lerp(scheme.primary, scheme.surfaceContainerLow, 0.15)!;
    } else if (day.done == 0) {
      barColor = scheme.outlineVariant;
    } else {
      barColor = Color.lerp(
        scheme.surfaceContainerLow,
        scheme.primary,
        (0.35 + 0.5 * day.ratio).clamp(0.0, 1.0),
      )!;
    }

    final double barHeight;
    if (day.scheduled == 0) {
      barHeight = 6;
    } else {
      barHeight = 10 + 70 * day.ratio;
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: 84,
          child: Align(
            alignment: Alignment.bottomCenter,
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 6, end: barHeight),
              duration: const Duration(milliseconds: 500),
              curve: Curves.easeOutCubic,
              builder: (context, value, _) {
                return Container(
                  width: 20,
                  height: value,
                  decoration: BoxDecoration(
                    color: barColor,
                    borderRadius: BorderRadius.circular(10),
                  ),
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: isToday ? scheme.secondaryContainer : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            kWeekdaySingle[day.day.weekday - 1],
            style: theme.textTheme.labelMedium?.copyWith(
              color: isToday ? scheme.onSecondaryContainer : scheme.onSurface,
              fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
        const SizedBox(height: 2),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            day.scheduled == 0 ? 'Rest' : '${day.done}/${day.scheduled}',
            maxLines: 1,
            style: theme.textTheme.labelSmall
                ?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ),
      ],
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final style = theme.textTheme.labelMedium
        ?.copyWith(color: scheme.onSurfaceVariant);

    Widget dot({Color? fill, Color? border}) {
      return Container(
        width: 12,
        height: 12,
        decoration: BoxDecoration(
          color: fill,
          shape: BoxShape.circle,
          border: border == null ? null : Border.all(color: border, width: 2),
        ),
      );
    }

    return Wrap(
      spacing: 16,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            dot(fill: scheme.primary),
            const SizedBox(width: 6),
            Text('Done', style: style),
          ],
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            dot(border: scheme.outline),
            const SizedBox(width: 6),
            Text('Not done', style: style),
          ],
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            dot(fill: scheme.surfaceContainerHighest),
            const SizedBox(width: 6),
            Text('Not scheduled', style: style),
          ],
        ),
      ],
    );
  }
}

class _HabitHistoryCard extends StatelessWidget {
  const _HabitHistoryCard({
    required this.habit,
    required this.days,
    required this.streak,
  });

  final Habit habit;
  final List<DayProgress> days;
  final int streak;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final accent = habitAccent(habit.color, scheme);
    final checkIconColor = onHabitAccent(accent);

    final todayKey = dayKey(days.last.day);
    final summary = days.map((day) {
      final weekday = kWeekdayLong[day.day.weekday - 1];
      if (!habit.isScheduledOn(day.day)) return '$weekday: not scheduled';
      if (habit.isDoneOn(day.day)) return '$weekday: completed';
      return dayKey(day.day) == todayKey
          ? '$weekday: not done yet'
          : '$weekday: missed';
    }).join('. ');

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
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: habitTint(habit.color, scheme),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  habit.emoji,
                  style: const TextStyle(fontSize: 20),
                  textScaler: TextScaler.noScaling,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      habit.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      streak == 0
                          ? '${habit.repeatLabel} · no streak yet'
                          : '${habit.repeatLabel} · $streak day streak',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall
                          ?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Semantics(
            container: true,
            label: '${habit.name}, last seven days. $summary.',
            child: ExcludeSemantics(
              child: Column(
                children: [
                  Row(
                    children: [
                      for (final day in days)
                        Expanded(
                          child: Center(
                            child: _DayMark(
                              done: habit.isScheduledOn(day.day) &&
                                  habit.isDoneOn(day.day),
                              scheduled: habit.isScheduledOn(day.day),
                              filledColor: accent,
                              checkColor: checkIconColor,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      for (final day in days)
                        Expanded(
                          child: Center(
                            child: Text(
                              kWeekdaySingle[day.day.weekday - 1],
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: dayKey(day.day) == dayKey(days.last.day)
                                    ? scheme.onSurface
                                    : scheme.onSurfaceVariant,
                                fontWeight: dayKey(day.day) ==
                                        dayKey(days.last.day)
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DayMark extends StatelessWidget {
  const _DayMark({
    required this.done,
    required this.scheduled,
    required this.filledColor,
    required this.checkColor,
  });

  final bool done;
  final bool scheduled;
  final Color filledColor;
  final Color checkColor;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    if (done) {
      return Container(
        width: 28,
        height: 28,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: filledColor, shape: BoxShape.circle),
        child: Icon(Icons.check_rounded, size: 18, color: checkColor),
      );
    }
    if (scheduled) {
      return Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: scheme.outline, width: 2),
        ),
      );
    }
    return Container(
      width: 10,
      height: 10,
      margin: const EdgeInsets.symmetric(vertical: 9),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        shape: BoxShape.circle,
      ),
    );
  }
}

class _EmptyProgress extends StatelessWidget {
  const _EmptyProgress({required this.onGoToToday});

  final VoidCallback onGoToToday;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(24, 32, 24, 28),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          children: [
            Container(
              width: 64,
              height: 64,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: scheme.secondaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.insights_rounded,
                size: 32,
                color: scheme.onSecondaryContainer,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'No progress to show yet',
              style: theme.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              'Once you add a habit and start checking it off, your weekly trends will appear here.',
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: scheme.onSurfaceVariant),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: onGoToToday,
              icon: const Icon(Icons.checklist_rounded),
              label: const Text('Go to Today'),
            ),
          ],
        ),
      ),
    );
  }
}
