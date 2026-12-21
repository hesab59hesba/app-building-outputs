import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme.dart';
import '../utils/dates.dart';
import '../widgets/add_habit_sheet.dart';
import '../widgets/empty_state.dart';
import '../widgets/progress_ring.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key, required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, child) {
        final habits = store.habits;
        final today = store.today;

        return CustomScrollView(
          slivers: <Widget>[
            const SliverAppBar.large(title: Text('Progress')),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              sliver: SliverList(
                delegate: SliverChildListDelegate(<Widget>[
                  if (habits.isEmpty)
                    EmptyState(
                      icon: Icons.insights_outlined,
                      title: 'Your progress starts here',
                      message:
                          'Add a habit and check in each day to see your streak grow.',
                      actionLabel: 'Add a habit',
                      onAction: () => showAddHabitSheet(context, store),
                    )
                  else ...<Widget>[
                    _TodayProgressCard(
                      done: store.doneToday,
                      total: store.totalToday,
                      progress: store.todayProgress,
                      allDone: store.allDone,
                      onCompleteAll: () {
                        HapticFeedback.mediumImpact();
                        store.completeAll();
                      },
                    ),
                    const SizedBox(height: 24),
                    _StatsWrap(
                      bestStreak: store.bestStreak,
                      perfectDays: store.perfectDaysLast30,
                      activeDays: store.activeDaysLast30,
                    ),
                    const SizedBox(height: 24),
                    _HeatmapCard(days: store.lastDays(30), today: today),
                    const SizedBox(height: 16),
                    _WeekChartCard(days: store.lastDays(7), today: today),
                    const SizedBox(height: 16),
                    _ConsistencyCard(habits: habits, today: today),
                  ],
                ]),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _TodayProgressCard extends StatelessWidget {
  const _TodayProgressCard({
    required this.done,
    required this.total,
    required this.progress,
    required this.allDone,
    required this.onCompleteAll,
  });

  final int done;
  final int total;
  final double progress;
  final bool allDone;
  final VoidCallback onCompleteAll;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final percent = (progress * 100).round();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Today',
                      style: text.labelLarge?.copyWith(
                        color: scheme.onPrimaryContainer,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$percent%',
                      style: text.displaySmall?.copyWith(
                        color: scheme.onPrimaryContainer,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$done of $total habits checked off',
                      style: text.bodyMedium?.copyWith(
                        color:
                            scheme.onPrimaryContainer.withValues(alpha: 0.82),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              ProgressRing(
                progress: progress,
                size: 88,
                strokeWidth: 10,
                color: scheme.primary,
                trackColor: scheme.onPrimaryContainer.withValues(alpha: 0.16),
                center: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Text(
                      '$done/$total',
                      style: text.titleMedium?.copyWith(
                        color: scheme.onPrimaryContainer,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: allDone ? null : onCompleteAll,
              icon: Icon(
                allDone ? Icons.check_circle_rounded : Icons.done_all_rounded,
              ),
              label: Text(
                allDone ? 'All done for today' : "Complete today's list",
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatsWrap extends StatelessWidget {
  const _StatsWrap({
    required this.bestStreak,
    required this.perfectDays,
    required this.activeDays,
  });

  final int bestStreak;
  final int perfectDays;
  final int activeDays;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = 12.0;
        final cardWidth = (constraints.maxWidth - gap) / 2;

        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: <Widget>[
            SizedBox(
              width: cardWidth,
              child: _StatCard(
                icon: Icons.local_fire_department_outlined,
                iconColor: scheme.onTertiaryContainer,
                iconBackground: scheme.tertiaryContainer,
                value: '$bestStreak',
                label: 'Best streak (days)',
              ),
            ),
            SizedBox(
              width: cardWidth,
              child: _StatCard(
                icon: Icons.verified_outlined,
                iconColor: successColor(scheme),
                iconBackground: successContainerColor(scheme),
                value: '$perfectDays',
                label: 'Perfect days',
              ),
            ),
            SizedBox(
              width: cardWidth,
              child: _StatCard(
                icon: Icons.calendar_month_outlined,
                iconColor: scheme.onSecondaryContainer,
                iconBackground: scheme.secondaryContainer,
                value: '$activeDays',
                label: 'Active days',
              ),
            ),
          ],
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.iconColor,
    required this.iconBackground,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final Color iconColor;
  final Color iconBackground;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: iconBackground,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, size: 22, color: iconColor),
            ),
            const SizedBox(height: 14),
            Text(
              value,
              style: text.headlineMedium?.copyWith(color: scheme.onSurface),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeatmapCard extends StatelessWidget {
  const _HeatmapCard({required this.days, required this.today});

  final List<DaySnapshot> days;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    const spacing = 8.0;
    const columns = 7;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: scheme.secondaryContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.grid_view_rounded,
                    size: 22,
                    color: scheme.onSecondaryContainer,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Last 30 days',
                    style: text.titleMedium?.copyWith(color: scheme.onSurface),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Each square is a day. Stronger color means more habits completed.',
              style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 16),
            LayoutBuilder(
              builder: (context, constraints) {
                final cellSize =
                    ((constraints.maxWidth - spacing * (columns - 1)) / columns)
                        .floorToDouble();
                return Wrap(
                  spacing: spacing,
                  runSpacing: spacing,
                  children: <Widget>[
                    for (final day in days)
                      _HeatCell(
                        snapshot: day,
                        size: cellSize,
                        isToday: daysBetween(day.date, today) == 0,
                      ),
                  ],
                );
              },
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: <Widget>[
                Text(
                  'Less',
                  style: text.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(width: 8),
                for (final step in <int>[0, 1, 2, 3]) ...<Widget>[
                  _LegendSwatch(step: step),
                  if (step != 3) const SizedBox(width: 4),
                ],
                const SizedBox(width: 8),
                Text(
                  'More',
                  style: text.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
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

class _HeatCell extends StatelessWidget {
  const _HeatCell({
    required this.snapshot,
    required this.size,
    required this.isToday,
  });

  final DaySnapshot snapshot;
  final double size;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final ratio = snapshot.ratio;
    final label = snapshot.total == 0
        ? '${formatMonthDay(snapshot.date)}: no habits yet'
        : '${formatMonthDay(snapshot.date)}: ${snapshot.completed} of ${snapshot.total} habits';

    final Color background;
    final Color foreground;
    if (ratio <= 0) {
      background = scheme.surfaceContainerHighest;
      foreground = scheme.onSurfaceVariant;
    } else if (ratio < 0.5) {
      background = Color.alphaBlend(
        scheme.primary.withValues(alpha: 0.24),
        scheme.surfaceContainerHighest,
      );
      foreground = scheme.onSurface;
    } else if (ratio < 1) {
      background = Color.alphaBlend(
        scheme.primary.withValues(alpha: 0.58),
        scheme.surfaceContainerHighest,
      );
      foreground = scheme.onSurface;
    } else {
      background = scheme.primary;
      foreground = scheme.onPrimary;
    }

    return Tooltip(
      message: label,
      child: Semantics(
        label: label,
        child: Container(
          width: size,
          height: size,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(12),
            border:
                isToday ? Border.all(color: scheme.onSurface, width: 2) : null,
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: Text(
                '${snapshot.date.day}',
                style: TextStyle(
                  color: foreground,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LegendSwatch extends StatelessWidget {
  const _LegendSwatch({required this.step});

  final int step;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = switch (step) {
      0 => scheme.surfaceContainerHighest,
      1 => Color.alphaBlend(
          scheme.primary.withValues(alpha: 0.24),
          scheme.surfaceContainerHighest,
        ),
      2 => Color.alphaBlend(
          scheme.primary.withValues(alpha: 0.58),
          scheme.surfaceContainerHighest,
        ),
      _ => scheme.primary,
    };

    return Container(
      width: 14,
      height: 14,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }
}

class _WeekChartCard extends StatelessWidget {
  const _WeekChartCard({required this.days, required this.today});

  final List<DaySnapshot> days;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: scheme.tertiaryContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.bar_chart_rounded,
                    size: 22,
                    color: scheme.onTertiaryContainer,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'This week',
                    style: text.titleMedium?.copyWith(color: scheme.onSurface),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Habits completed each day',
              style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 156,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  for (final day in days)
                    Expanded(
                      child: _WeekBar(
                        snapshot: day,
                        isToday: daysBetween(day.date, today) == 0,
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

class _WeekBar extends StatelessWidget {
  const _WeekBar({required this.snapshot, required this.isToday});

  final DaySnapshot snapshot;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final ratio = snapshot.ratio.clamp(0.0, 1.0).toDouble();
    final label =
        '${formatShortDate(snapshot.date)}: ${snapshot.completed} of ${snapshot.total} habits';

    return Semantics(
      label: label,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: <Widget>[
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final barHeight = 8 + (constraints.maxHeight - 8) * ratio;
                final color = ratio <= 0
                    ? scheme.surfaceContainerHighest
                    : (isToday ? scheme.primary : scheme.secondary);
                return Align(
                  alignment: Alignment.bottomCenter,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 400),
                    curve: Curves.easeOutCubic,
                    width: 24,
                    height: barHeight,
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Text(
            narrowWeekday(snapshot.date),
            style: text.labelMedium?.copyWith(
              color: isToday ? scheme.primary : scheme.onSurfaceVariant,
              fontWeight: isToday ? FontWeight.w800 : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _ConsistencyCard extends StatelessWidget {
  const _ConsistencyCard({required this.habits, required this.today});

  final List<Habit> habits;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'Habit consistency',
              style: text.titleMedium?.copyWith(color: scheme.onSurface),
            ),
            const SizedBox(height: 4),
            Text(
              'Check-ins over the last 7 days',
              style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 20),
            for (var i = 0; i < habits.length; i += 1) ...<Widget>[
              _ConsistencyRow(habit: habits[i], today: today),
              if (i != habits.length - 1) const SizedBox(height: 18),
            ],
          ],
        ),
      ),
    );
  }
}

class _ConsistencyRow extends StatelessWidget {
  const _ConsistencyRow({required this.habit, required this.today});

  final Habit habit;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final count = habit.completionsInLast(7, today);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: scheme.secondaryContainer,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            habit.icon,
            size: 22,
            color: scheme.onSecondaryContainer,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                habit.name,
                style: text.titleSmall?.copyWith(color: scheme.onSurface),
              ),
              const SizedBox(height: 2),
              Text(
                '$count of 7 days',
                style: text.labelMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: count / 7,
                  minHeight: 8,
                  backgroundColor: scheme.surfaceContainerHighest,
                  color: scheme.primary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
