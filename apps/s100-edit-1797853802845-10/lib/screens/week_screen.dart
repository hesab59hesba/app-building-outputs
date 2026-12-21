import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme/app_theme.dart';
import '../utils/date_format.dart';
import '../widgets/calm_empty_state.dart';
import '../widgets/progress_ring.dart';
import '../widgets/weekly_bar_chart.dart';

class WeekScreen extends StatelessWidget {
  const WeekScreen({
    super.key,
    required this.store,
    required this.onGoToToday,
    required this.onAddHabit,
  });

  final HabitStore store;
  final VoidCallback onGoToToday;
  final VoidCallback onAddHabit;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (BuildContext context, Widget? child) {
        final ThemeData theme = Theme.of(context);
        final ColorScheme scheme = theme.colorScheme;
        final List<Habit> habits = store.habits;
        final List<DaySummary> days = store.lastSevenDays();
        final int checkIns = days.fold<int>(
          0,
          (int sum, DaySummary day) => sum + day.completed,
        );
        final int possible = days.fold<int>(
          0,
          (int sum, DaySummary day) => sum + day.total,
        );
        final double weekCompletion = possible == 0 ? 0.0 : checkIns / possible;
        final int perfectDays =
            days.where((DaySummary day) => day.isPerfect).length;
        final int bestStreak = store.bestStreak;

        return CustomScrollView(
          slivers: <Widget>[
            const SliverAppBar.large(title: Text('Your week')),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
              sliver: SliverList(
                delegate: SliverChildListDelegate(<Widget>[
                  Text(
                    'Seven days of small steps.',
                    style: theme.textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'A gentle look at how the week is going.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 20),
                  if (habits.isEmpty)
                    CalmEmptyState(
                      icon: Icons.insights_outlined,
                      title: 'Your week starts here',
                      message:
                          'Add a habit and check in each day to see your progress.',
                      actionLabel: 'Add your first habit',
                      onAction: onAddHabit,
                    )
                  else ...<Widget>[
                    _WeekSummary(
                      checkIns: checkIns,
                      possible: possible,
                      completion: weekCompletion,
                      perfectDays: perfectDays,
                      bestStreak: bestStreak,
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
                      decoration: BoxDecoration(
                        color: scheme.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: scheme.outlineVariant.withValues(alpha: 0.5),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              Expanded(
                                child: Text(
                                  'Last 7 days',
                                  style: theme.textTheme.titleMedium,
                                ),
                              ),
                              Text(
                                '${(weekCompletion * 100).round()}%',
                                style: theme.textTheme.labelLarge?.copyWith(
                                  color: scheme.primary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          WeeklyBarChart(days: days),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text('Habit consistency',
                        style: theme.textTheme.titleLarge),
                    const SizedBox(height: 4),
                    Text(
                      'Each row shows the last seven days at a glance.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 12),
                    for (final Habit habit in habits)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _ConsistencyCard(
                          habit: habit,
                          store: store,
                          days: days,
                        ),
                      ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: onGoToToday,
                        icon: const Icon(Icons.today_rounded),
                        label: const Text('Go to today\'s checklist'),
                      ),
                    ),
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

class _WeekSummary extends StatelessWidget {
  const _WeekSummary({
    required this.checkIns,
    required this.possible,
    required this.completion,
    required this.perfectDays,
    required this.bestStreak,
  });

  final int checkIns;
  final int possible;
  final double completion;
  final int perfectDays;
  final int bestStreak;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final Widget ring = ProgressRing(value: completion, size: 86);

    final Widget copy = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text('This week', style: theme.textTheme.titleMedium),
        const SizedBox(height: 4),
        Text(
          '$checkIns of $possible check-ins',
          style: theme.textTheme.bodyLarge,
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            _StatPill(
              icon: Icons.task_alt_rounded,
              label:
                  '$perfectDays perfect ${perfectDays == 1 ? 'day' : 'days'}',
            ),
            if (bestStreak > 0)
              _StatPill(
                icon: Icons.local_fire_department_outlined,
                label:
                    'Best streak: $bestStreak day${bestStreak == 1 ? '' : 's'}',
              ),
          ],
        ),
      ],
    );

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(24),
      ),
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          if (constraints.maxWidth < 280) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                ring,
                const SizedBox(height: 16),
                copy,
              ],
            );
          }
          return Row(
            children: <Widget>[
              ring,
              const SizedBox(width: 18),
              Expanded(child: copy),
            ],
          );
        },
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
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 18, color: scheme.primary),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              style: theme.textTheme.labelMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ConsistencyCard extends StatelessWidget {
  const _ConsistencyCard({
    required this.habit,
    required this.store,
    required this.days,
  });

  final Habit habit;
  final HabitStore store;
  final List<DaySummary> days;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final Color tone = AppColors.habitTone(scheme, habit.toneIndex);
    final Color onTone = AppColors.habitOnTone(scheme, habit.toneIndex);
    final int completedDays =
        days.where((DaySummary day) => store.isDone(habit, day.date)).length;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(color: tone, shape: BoxShape.circle),
                child: Icon(habit.icon, size: 22, color: onTone),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  habit.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                '$completedDays of ${days.length}',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: scheme.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: <Widget>[
              for (int i = 0; i < days.length; i++) ...<Widget>[
                if (i > 0) const SizedBox(width: 4),
                Expanded(
                  child: Semantics(
                    label:
                        '${weekdayName(days[i].date)}: ${store.isDone(habit, days[i].date) ? 'done' : 'not done'}',
                    child: Container(
                      height: 8,
                      decoration: BoxDecoration(
                        color: store.isDone(habit, days[i].date)
                            ? scheme.primary
                            : scheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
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
