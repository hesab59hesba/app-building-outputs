import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme/app_theme.dart';
import '../utils/date_labels.dart';
import '../widgets/habit_visuals.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({
    super.key,
    required this.store,
    required this.onOpenToday,
  });

  final HabitStore store;
  final VoidCallback onOpenToday;

  @override
  Widget build(BuildContext context) {
    final days = store.recentDays(7);
    final totalPossible = store.habitCount * 7;
    final checkIns = store.weeklyCheckIns();
    final daysShown = store.daysShownUpThisWeek();
    final perfectDays = store.perfectDaysThisWeek();
    final rankedHabits = store.habitsByStreak();
    final today = dateOnly(DateTime.now());

    return CustomScrollView(
      slivers: <Widget>[
        const SliverAppBar.large(title: Text('Progress')),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
          sliver: SliverList(
            delegate: SliverChildListDelegate(<Widget>[
              _WeeklyOverviewCard(
                completion: store.weeklyCompletion(),
                checkIns: checkIns,
                totalPossible: totalPossible,
                daysShown: daysShown,
                perfectDays: perfectDays,
                hasHabits: !store.isEmpty,
              ),
              const SizedBox(height: 16),
              _WeeklyChartCard(days: days),
              const SizedBox(height: 16),
              _StreakCard(
                habits: rankedHabits,
                store: store,
                today: today,
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: onOpenToday,
                  icon: const Icon(Icons.today_rounded),
                  label: const Text("Open today's checklist"),
                ),
              ),
            ]),
          ),
        ),
      ],
    );
  }
}

class _WeeklyOverviewCard extends StatelessWidget {
  const _WeeklyOverviewCard({
    required this.completion,
    required this.checkIns,
    required this.totalPossible,
    required this.daysShown,
    required this.perfectDays,
    required this.hasHabits,
  });

  final double completion;
  final int checkIns;
  final int totalPossible;
  final int daysShown;
  final int perfectDays;
  final bool hasHabits;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final detail = !hasHabits
        ? 'Add a habit to begin tracking your week.'
        : '$daysShown of 7 days had a check-in. '
              '$perfectDays perfect ${perfectDays == 1 ? 'day' : 'days'}.';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: <Widget>[
            TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: completion),
              duration: const Duration(milliseconds: 550),
              curve: Curves.easeOutCubic,
              builder: (context, value, child) {
                return SizedBox(
                  width: 84,
                  height: 84,
                  child: Stack(
                    alignment: Alignment.center,
                    children: <Widget>[
                      SizedBox.expand(
                        child: CircularProgressIndicator(
                          value: value,
                          strokeWidth: 8,
                          strokeCap: StrokeCap.round,
                          backgroundColor: scheme.surfaceContainerHighest,
                          color: scheme.primary,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(12),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            '${(value * 100).round()}%',
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: scheme.onSurface,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'THIS WEEK',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: scheme.primary,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.6,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    hasHabits
                        ? '$checkIns of $totalPossible check-ins'
                        : 'No check-ins yet',
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    detail,
                    style: theme.textTheme.bodySmall?.copyWith(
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

class _WeeklyChartCard extends StatelessWidget {
  const _WeeklyChartCard({required this.days});

  final List<DayProgress> days;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text('Last 7 days', style: theme.textTheme.titleLarge),
            const SizedBox(height: 4),
            Text(
              'Habits completed each day',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 156,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  for (final day in days)
                    Expanded(child: _DayBar(day: day)),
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
  const _DayBar({required this.day});

  final DayProgress day;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    final barColor = day.completed == 0
        ? scheme.surfaceContainerHighest
        : day.isToday
        ? scheme.primary
        : scheme.primary.withValues(alpha: 0.46);

    return Semantics(
      label:
          '${weekdayShort(day.date)}: ${day.completed} of ${day.total} habits complete',
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: <Widget>[
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return Align(
                  alignment: Alignment.bottomCenter,
                  child: TweenAnimationBuilder<double>(
                    tween: Tween<double>(begin: 0, end: day.ratio),
                    duration: const Duration(milliseconds: 500),
                    curve: Curves.easeOutCubic,
                    builder: (context, value, child) {
                      final height = math.max(
                        8.0,
                        constraints.maxHeight * value,
                      );
                      return Container(
                        width: 22,
                        height: height,
                        decoration: BoxDecoration(
                          color: barColor,
                          borderRadius: BorderRadius.circular(11),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Text(
            weekdayInitial(day.date),
            style: theme.textTheme.labelSmall?.copyWith(
              color: day.isToday ? scheme.primary : scheme.onSurfaceVariant,
              fontWeight: day.isToday ? FontWeight.w800 : FontWeight.w600,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '${day.completed}',
            style: theme.textTheme.labelSmall?.copyWith(
              color: day.isToday ? scheme.onSurface : scheme.onSurfaceVariant,
              fontWeight: day.isToday ? FontWeight.w800 : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _StreakCard extends StatelessWidget {
  const _StreakCard({
    required this.habits,
    required this.store,
    required this.today,
  });

  final List<Habit> habits;
  final HabitStore store;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text('Habit streaks', style: theme.textTheme.titleLarge),
            const SizedBox(height: 4),
            Text(
              'Current run of consecutive days',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            if (habits.isEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  'No habits yet. Add one and your streaks will grow here.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              )
            else
              for (var index = 0; index < habits.length; index++) ...<Widget>[
                _StreakRow(
                  habit: habits[index],
                  streak: store.currentStreak(habits[index]),
                  weekly: store.weeklyCountFor(habits[index]),
                  lastSevenDays: <bool>[
                    for (var offset = 6; offset >= 0; offset--)
                      habits[index].isCompletedOn(addDays(today, -offset)),
                  ],
                ),
                if (index != habits.length - 1)
                  Divider(height: 1, color: scheme.outlineVariant),
              ],
          ],
        ),
      ),
    );
  }
}

class _StreakRow extends StatelessWidget {
  const _StreakRow({
    required this.habit,
    required this.streak,
    required this.weekly,
    required this.lastSevenDays,
  });

  final Habit habit;
  final int streak;
  final int weekly;
  final List<bool> lastSevenDays;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantic = AppSemanticColors.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        children: <Widget>[
          HabitGlyph(icon: habit.icon, color: habit.color, size: 44),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  habit.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Semantics(
                  label:
                      'Last 7 days: $weekly ${weekly == 1 ? 'day' : 'days'} complete',
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      for (var index = 0; index < lastSevenDays.length; index++)
                        Padding(
                          padding: EdgeInsets.only(
                            right: index == lastSevenDays.length - 1 ? 0 : 4,
                          ),
                          child: Container(
                            width: 9,
                            height: 9,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: lastSevenDays[index]
                                  ? semantic.success
                                  : scheme.surfaceContainerHighest,
                              border: lastSevenDays[index]
                                  ? null
                                  : Border.all(color: scheme.outlineVariant),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  weeklyLabel(weekly, 7),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            constraints: const BoxConstraints(minWidth: 56),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: streak > 0
                  ? semantic.successContainer
                  : scheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  '$streak',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: streak > 0
                        ? semantic.onSuccessContainer
                        : scheme.onSurfaceVariant,
                  ),
                ),
                Text(
                  streak == 1 ? 'day' : 'days',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: streak > 0
                        ? semantic.onSuccessContainer
                        : scheme.onSurfaceVariant,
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
