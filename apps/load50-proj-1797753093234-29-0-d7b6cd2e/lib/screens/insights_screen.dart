import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_tracker_store.dart';
import '../utils/day.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_emoji_badge.dart';

class InsightsScreen extends StatelessWidget {
  const InsightsScreen({
    super.key,
    required this.store,
    required this.onPlanHabit,
  });

  final HabitTrackerStore store;
  final VoidCallback onPlanHabit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final habits = store.habits;

        if (habits.isEmpty) {
          return CustomScrollView(
            key: const PageStorageKey<String>('insights-scroll'),
            slivers: [
              SliverAppBar.large(
                title: const Text('Insights'),
                backgroundColor: scheme.surface,
              ),
              SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                    child: EmptyState(
                      icon: Icons.bar_chart_rounded,
                      title: 'Patterns will appear here',
                      message:
                          'Plan a habit and check in for a few days. Your progress will take shape here.',
                      actionLabel: 'Plan a habit',
                      actionIcon: Icons.add_task_rounded,
                      onAction: onPlanHabit,
                    ),
                  ),
                ),
              ),
            ],
          );
        }

        final days = store.lastSevenDays;
        final completed = store.weeklyCompleted;
        final possible = store.weeklyPossible;
        final rate = store.weeklyRate;
        final best = store.bestStreak;
        final perfectDays = store.perfectDaysThisWeek;

        return CustomScrollView(
          key: const PageStorageKey<String>('insights-scroll'),
          slivers: [
            SliverAppBar.large(
              title: const Text('Insights'),
              backgroundColor: scheme.surface,
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  Text(
                    'A calm look at your last seven days. No scores, just patterns.',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 24),
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: _StatCard(
                            icon: Icons.donut_large_rounded,
                            label: 'Completion',
                            value: '${(rate * 100).round()}%',
                            caption: '$completed of $possible check-ins',
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _StatCard(
                            icon: Icons.local_fire_department_rounded,
                            label: 'Best streak',
                            value: dayCountLabel(best),
                            caption: best > 0
                                ? 'Your longest run so far'
                                : 'Complete a day to start one',
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  _WeeklyCard(
                    days: days,
                    today: store.today,
                    perfectDays: perfectDays,
                  ),
                  const SizedBox(height: 16),
                  _HabitBreakdownCard(habits: habits, store: store),
                  const SizedBox(height: 24),
                ]),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _CardShell extends StatelessWidget {
  const _CardShell({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.6)),
      ),
      child: child,
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.caption,
  });

  final IconData icon;
  final String label;
  final String value;
  final String caption;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return _CardShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: scheme.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                value,
                maxLines: 1,
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: scheme.onSurface,
                  fontWeight: FontWeight.w800,
                  height: 1.1,
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            caption,
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _WeeklyCard extends StatelessWidget {
  const _WeeklyCard({
    required this.days,
    required this.today,
    required this.perfectDays,
  });

  final List<DayProgress> days;
  final DateTime today;
  final int perfectDays;

  String get _summary {
    if (perfectDays == 7) return 'Every day complete. A perfect week.';
    if (perfectDays == 0) return 'No perfect days yet. Keep showing up.';
    if (perfectDays == 1) return '1 perfect day in the last seven.';
    return '$perfectDays perfect days in the last seven.';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return _CardShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Weekly rhythm',
            style: theme.textTheme.titleLarge?.copyWith(
              color: scheme.onSurface,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _summary,
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 184,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < days.length; i++)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 1),
                      child: _DayBar(
                        day: days[i],
                        isToday: isSameDay(days[i].date, today),
                        weekdayLetter:
                            weekdayInitials[days[i].date.weekday - 1],
                      ),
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

class _DayBar extends StatelessWidget {
  const _DayBar({
    required this.day,
    required this.isToday,
    required this.weekdayLetter,
  });

  final DayProgress day;
  final bool isToday;
  final String weekdayLetter;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final fillColor = isToday
        ? scheme.primary
        : day.isPerfect
            ? scheme.primary.withValues(alpha: 0.78)
            : scheme.primary.withValues(alpha: 0.45);
    final habitWord = day.total == 1 ? 'habit' : 'habits';

    return Semantics(
      label:
          '${weekdayLong(day.date)}${isToday ? ', today' : ''}: ${day.completed} of ${day.total} $habitWord done',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 3),
        decoration: BoxDecoration(
          color: isToday ? scheme.surfaceContainerHigh : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: isToday
              ? Border.all(color: scheme.outlineVariant.withValues(alpha: 0.6))
              : null,
        ),
        child: Column(
          children: [
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final barWidth = constraints.maxWidth * 0.64;
                  final barHeight = constraints.maxHeight;
                  return Stack(
                    alignment: Alignment.bottomCenter,
                    children: [
                      Container(
                        width: barWidth,
                        height: barHeight,
                        decoration: BoxDecoration(
                          color: scheme.surfaceContainerHighest.withValues(
                            alpha: 0.85,
                          ),
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      TweenAnimationBuilder<double>(
                        tween: Tween<double>(begin: 0, end: day.fraction),
                        duration: const Duration(milliseconds: 500),
                        curve: Curves.easeOutCubic,
                        builder: (context, value, child) {
                          return Container(
                            width: barWidth,
                            height: barHeight * value,
                            decoration: BoxDecoration(
                              color: fillColor,
                              borderRadius: BorderRadius.circular(8),
                            ),
                          );
                        },
                      ),
                    ],
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            Text(
              weekdayLetter,
              style: theme.textTheme.labelMedium?.copyWith(
                color: isToday ? scheme.primary : scheme.onSurfaceVariant,
                fontWeight: isToday ? FontWeight.w800 : FontWeight.w600,
              ),
            ),
            const SizedBox(height: 2),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                '${day.completed}/${day.total}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontWeight: isToday ? FontWeight.w700 : FontWeight.w400,
                  height: 1.2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HabitBreakdownCard extends StatelessWidget {
  const _HabitBreakdownCard({required this.habits, required this.store});

  final List<Habit> habits;
  final HabitTrackerStore store;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return _CardShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'By habit',
            style: theme.textTheme.titleLarge?.copyWith(
              color: scheme.onSurface,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Check-ins over the last seven days',
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          for (var i = 0; i < habits.length; i++) ...[
            if (i > 0) const SizedBox(height: 16),
            _HabitTrendRow(habit: habits[i], store: store),
          ],
        ],
      ),
    );
  }
}

class _HabitTrendRow extends StatelessWidget {
  const _HabitTrendRow({required this.habit, required this.store});

  final Habit habit;
  final HabitTrackerStore store;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final activeDays = store.recentActiveDaysFor(habit, 7);
    final completed = store.recentCompletionsFor(habit, 7);
    final fraction = activeDays == 0 ? 0.0 : completed / activeDays;
    final accent = displayAccent(context, habit.colorValue);
    final daysLabel = dayCountLabel(activeDays);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            HabitEmojiBadge(
              emoji: habit.emoji,
              colorValue: habit.colorValue,
              size: 40,
              radius: 12,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    habit.name,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: scheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '$completed of $daysLabel',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Semantics(
          label: '${habit.name}: $completed of $daysLabel complete',
          excludeSemantics: true,
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: fraction),
            duration: const Duration(milliseconds: 450),
            curve: Curves.easeOutCubic,
            builder: (context, value, child) {
              return ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: value,
                  minHeight: 8,
                  color: accent,
                  backgroundColor: scheme.surfaceContainerHighest,
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
