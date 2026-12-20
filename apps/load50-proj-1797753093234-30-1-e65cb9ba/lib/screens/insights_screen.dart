import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../widgets/empty_state.dart';

class InsightsScreen extends StatelessWidget {
  const InsightsScreen({
    super.key,
    required this.store,
    required this.onOpenToday,
    required this.onAddHabit,
  });

  final HabitStore store;
  final VoidCallback onOpenToday;
  final VoidCallback onAddHabit;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final theme = Theme.of(context);
        final scheme = theme.colorScheme;
        final today = DateTime.now();
        final habits = store.habits;
        final weeklyRate = store.weeklyCompletionRate(today);
        var weeklyCompleted = 0;
        for (var offset = 0; offset < 7; offset++) {
          weeklyCompleted += store.completionsOn(
            today.subtract(Duration(days: offset)),
          );
        }

        return CustomScrollView(
          key: const PageStorageKey<String>('insights-scroll'),
          slivers: <Widget>[
            const SliverAppBar.large(title: Text('Insights')),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
              sliver: SliverList(
                delegate: SliverChildListDelegate(<Widget>[
                  Text(
                    'A calm look at the last seven days.',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _WeeklySummaryCard(
                    rate: weeklyRate,
                    completed: weeklyCompleted,
                    bestStreak: store.bestStreak,
                  ),
                  const SizedBox(height: 16),
                  _WeekChart(store: store, today: today),
                  if (habits.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 24),
                    Text('By habit', style: theme.textTheme.titleLarge),
                    const SizedBox(height: 12),
                    for (final habit in habits)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _HabitInsightTile(
                          habit: habit,
                          completedThisWeek: store.completionsInLastDays(
                            habit,
                            7,
                            now: today,
                          ),
                          streak: store.streakFor(habit, now: today),
                        ),
                      ),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      onPressed: onOpenToday,
                      icon: const Icon(Icons.today_outlined),
                      label: const Text('Go to today'),
                    ),
                  ] else ...<Widget>[
                    const SizedBox(height: 24),
                    EmptyState(
                      icon: Icons.insights_outlined,
                      title: 'Your progress will bloom here',
                      message:
                          'Add a daily habit, then check it off to see your week take shape.',
                      actionLabel: 'Add a habit',
                      onAction: onAddHabit,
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

class _WeeklySummaryCard extends StatelessWidget {
  const _WeeklySummaryCard({
    required this.rate,
    required this.completed,
    required this.bestStreak,
  });

  final double rate;
  final int completed;
  final int bestStreak;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final percent = (rate * 100).round();

    return Card(
      color: scheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Seven day completion',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: scheme.onPrimaryContainer,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '$percent%',
                        style: theme.textTheme.displaySmall?.copyWith(
                          color: scheme.onPrimaryContainer,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        '$completed check-in${completed == 1 ? '' : 's'} this week',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onPrimaryContainer,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Icon(
                  Icons.insights_rounded,
                  size: 44,
                  color: scheme.onPrimaryContainer,
                ),
              ],
            ),
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: LinearProgressIndicator(
                value: rate,
                minHeight: 8,
                color: scheme.onPrimaryContainer,
                backgroundColor:
                    scheme.onPrimaryContainer.withValues(alpha: 0.18),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: <Widget>[
                Icon(
                  Icons.local_fire_department_outlined,
                  size: 20,
                  color: scheme.onPrimaryContainer,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    '$bestStreak day best streak',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onPrimaryContainer,
                    ),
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

class _WeekChart extends StatelessWidget {
  const _WeekChart({required this.store, required this.today});

  final HabitStore store;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final localizations = MaterialLocalizations.of(context);
    final days = <DateTime>[
      for (var offset = 6; offset >= 0; offset--)
        today.subtract(Duration(days: offset)),
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text('This week', style: theme.textTheme.titleMedium),
            const SizedBox(height: 16),
            SizedBox(
              height: 148,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  for (final day in days)
                    Expanded(
                      child: Semantics(
                        label: _daySemantics(localizations, day),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 3),
                          child: Column(
                            children: <Widget>[
                              Expanded(
                                child: Align(
                                  alignment: Alignment.bottomCenter,
                                  child: FractionallySizedBox(
                                    widthFactor: 0.58,
                                    heightFactor: _barHeight(day),
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: _barColor(day, scheme),
                                        borderRadius: BorderRadius.circular(99),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                localizations.narrowWeekdays[day.weekday % 7],
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: _isToday(day)
                                      ? scheme.primary
                                      : scheme.onSurfaceVariant,
                                  fontWeight: _isToday(day)
                                      ? FontWeight.w700
                                      : null,
                                ),
                              ),
                            ],
                          ),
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

  double _barHeight(DateTime day) {
    final rate = store.completionRate(day);
    if (rate == 0) {
      return 0.05;
    }
    return rate.clamp(0.05, 1.0).toDouble();
  }

  Color _barColor(DateTime day, ColorScheme scheme) {
    if (store.completionsOn(day) == 0) {
      return scheme.surfaceContainerHighest;
    }
    return _isToday(day) ? scheme.tertiary : scheme.primary;
  }

  bool _isToday(DateTime day) => dayKey(day) == dayKey(today);

  String _daySemantics(MaterialLocalizations localizations, DateTime day) {
    final total = store.totalHabits;
    final completed = store.completionsOn(day);
    final dayName = localizations.formatMediumDate(day);
    return '$dayName, $completed of $total habits complete';
  }
}

class _HabitInsightTile extends StatelessWidget {
  const _HabitInsightTile({
    required this.habit,
    required this.completedThisWeek,
    required this.streak,
  });

  final Habit habit;
  final int completedThisWeek;
  final int streak;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final progress = completedThisWeek / 7;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: <Widget>[
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: scheme.secondaryContainer,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                habit.icon,
                color: scheme.onSecondaryContainer,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(habit.name, style: theme.textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(
                    '$completedThisWeek of 7 this week  |  $streak day streak',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(99),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 6,
                      color: scheme.primary,
                      backgroundColor: scheme.surfaceContainerHighest,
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
