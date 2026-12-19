import 'package:flutter/material.dart';

import '../models.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/habit_editor_sheet.dart';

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
    return ListenableBuilder(
      listenable: store,
      builder: (BuildContext context, Widget? _) {
        final ThemeData theme = Theme.of(context);
        final ColorScheme scheme = theme.colorScheme;
        final List<Habit> habits = store.habits;

        if (habits.isEmpty) {
          return CustomScrollView(
            slivers: <Widget>[
              const SliverAppBar.large(title: Text('Progress')),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                sliver: SliverList.list(
                  children: <Widget>[
                    EmptyState(
                      icon: Icons.insights_rounded,
                      title: 'Nothing to chart yet',
                      message: 'Add your first habit and your daily progress will appear here.',
                      actionLabel: 'New habit',
                      onAction: () => showHabitEditor(context, store),
                    ),
                  ],
                ),
              ),
            ],
          );
        }

        final List<DateTime> days = store.recentDays(7);
        final List<int> counts = <int>[
          for (final DateTime day in days) store.completedOn(day),
        ];
        final int total = habits.length;
        final int weekDone = store.weeklyCompletions;
        final int weekTotal = total * 7;
        final double weekRate = store.weeklyProgress;
        final int todayDone = store.completedOn(store.today);
        final int currentStreak = store.bestCurrentStreak;
        final int longestStreak = store.bestLongestStreak;

        final String weekNote;
        if (weekRate >= 0.8) {
          weekNote = 'A strong week. Keep it steady.';
        } else if (weekRate >= 0.5) {
          weekNote = 'Good rhythm. One check-in at a time.';
        } else {
          weekNote = 'Every check-in counts. Start with today.';
        }

        return CustomScrollView(
          slivers: <Widget>[
            const SliverAppBar.large(title: Text('Progress')),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
              sliver: SliverList.list(
                children: <Widget>[
                  _WeekSummaryCard(
                    rate: weekRate,
                    done: weekDone,
                    total: weekTotal,
                    note: weekNote,
                  ),
                  const SizedBox(height: 12),
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Expanded(
                          child: _StreakCard(
                            icon: Icons.local_fire_department_rounded,
                            label: 'Current streak',
                            value: currentStreak,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _StreakCard(
                            icon: Icons.emoji_events_outlined,
                            label: 'Longest streak',
                            value: longestStreak,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Card(
                    color: scheme.surfaceContainerLow,
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'Daily check-ins',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Habits completed each day, oldest to newest.',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 20),
                          _WeekChart(days: days, counts: counts, total: total),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  const SectionHeader(title: 'Habit consistency'),
                  const SizedBox(height: 12),
                  Card(
                    color: scheme.surfaceContainerLow,
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'Check-ins completed in the last 7 days.',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 16),
                          for (int i = 0; i < habits.length; i++) ...<Widget>[
                            if (i > 0)
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 14),
                                child: Divider(),
                              ),
                            _ConsistencyRow(
                              habit: habits[i],
                              count: store.completionsFor(habits[i], days),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  if (todayDone < total)
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: onOpenToday,
                        icon: const Icon(Icons.checklist_rounded),
                        label: Text(
                          todayDone == 0
                              ? "Open today's checklist"
                              : "Finish today's checklist",
                        ),
                      ),
                    )
                  else
                    _AllDoneBanner(done: todayDone, total: total),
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
    required this.done,
    required this.total,
    required this.note,
  });

  final double rate;
  final int done;
  final int total;
  final String note;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return Card(
      color: scheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'Last 7 days',
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: <Widget>[
                TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0, end: rate.clamp(0.0, 1.0).toDouble()),
                  duration: const Duration(milliseconds: 600),
                  curve: Curves.easeOutCubic,
                  builder: (BuildContext context, double value, Widget? _) {
                    return Text(
                      '${(value * 100).round()}%',
                      style: theme.textTheme.displaySmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        height: 1.0,
                        color: scheme.onSurface,
                      ),
                    );
                  },
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(
                      '$done of $total check-ins',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: rate.clamp(0.0, 1.0).toDouble()),
              duration: const Duration(milliseconds: 600),
              curve: Curves.easeOutCubic,
              builder: (BuildContext context, double value, Widget? _) {
                return ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: value,
                    minHeight: 12,
                    backgroundColor: scheme.surfaceContainerHighest,
                    color: scheme.primary,
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
            Text(
              note,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StreakCard extends StatelessWidget {
  const _StreakCard({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return Card(
      color: scheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Icon(icon, size: 20, color: scheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    label,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text.rich(
              TextSpan(
                children: <InlineSpan>[
                  TextSpan(
                    text: '$value',
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: scheme.onSurface,
                    ),
                  ),
                  TextSpan(
                    text: value == 1 ? ' day' : ' days',
                    style: theme.textTheme.bodyMedium?.copyWith(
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

class _WeekChart extends StatelessWidget {
  const _WeekChart({
    required this.days,
    required this.counts,
    required this.total,
  });

  final List<DateTime> days;
  final List<int> counts;
  final int total;

  @override
  Widget build(BuildContext context) {
    const double maxBarHeight = 92;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: <Widget>[
        for (int i = 0; i < days.length; i++)
          Expanded(
            child: Semantics(
              label:
                  '${weekdayName(days[i])}: ${counts[i]} of $total habits completed',
              child: ExcludeSemantics(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        '${counts[i]}',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: Theme.of(context).colorScheme.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                      const SizedBox(height: 6),
                      TweenAnimationBuilder<double>(
                        tween: Tween<double>(
                          begin: 0,
                          end: total == 0 ? 0 : counts[i] / total,
                        ),
                        duration: Duration(milliseconds: 520 + i * 40),
                        curve: Curves.easeOutCubic,
                        builder: (BuildContext context, double value, Widget? _) {
                          final bool isToday = i == days.length - 1;
                          final ColorScheme scheme = Theme.of(context).colorScheme;
                          final Color barColor;
                          if (counts[i] == 0) {
                            barColor = scheme.outlineVariant;
                          } else if (isToday) {
                            barColor = scheme.primary;
                          } else {
                            barColor = scheme.primary.withValues(alpha: 0.55);
                          }
                          return SizedBox(
                            height: 6 + maxBarHeight * value,
                            width: double.infinity,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: barColor,
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 8),
                      Text(
                        weekdayInitial(days[i]),
                        style: Theme.of(context).textTheme.labelMedium?.copyWith(
                              fontWeight: i == days.length - 1
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: i == days.length - 1
                                  ? Theme.of(context).colorScheme.primary
                                  : Theme.of(context).colorScheme.onSurfaceVariant,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        width: 5,
                        height: 5,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: i == days.length - 1
                              ? Theme.of(context).colorScheme.primary
                              : Colors.transparent,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _ConsistencyRow extends StatelessWidget {
  const _ConsistencyRow({required this.habit, required this.count});

  final Habit habit;
  final int count;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final double value = (count / 7).clamp(0.0, 1.0).toDouble();

    return Row(
      children: <Widget>[
        HabitGlyph(icon: habit.icon, color: habit.color, size: 40),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    child: Text(
                      habit.name,
                      style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '$count/7',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: value,
                  minHeight: 8,
                  backgroundColor: scheme.surfaceContainerHighest,
                  color: habitAccent(context, habit.color),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _AllDoneBanner extends StatelessWidget {
  const _AllDoneBanner({required this.done, required this.total});

  final int done;
  final int total;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: scheme.successContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: <Widget>[
          Icon(Icons.verified_rounded, color: scheme.onSuccessContainer),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'All $total habits checked off today. Come back tomorrow to keep it going.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSuccessContainer,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
