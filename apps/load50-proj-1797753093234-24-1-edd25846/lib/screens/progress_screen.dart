import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_tracker.dart';
import '../utils/dates.dart';
import '../widgets/app_widgets.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({
    super.key,
    required this.tracker,
    required this.onAddHabit,
  });

  final HabitTracker tracker;
  final VoidCallback onAddHabit;

  @override
  Widget build(BuildContext context) {
    final today = dateOnly(DateTime.now());
    final habits = tracker.habits;
    final days = tracker.recentDays(7, end: today);
    final weekCompleted = days.fold<int>(
      0,
      (sum, day) => sum + day.completed,
    );
    final weekScheduled = days.fold<int>(
      0,
      (sum, day) => sum + day.scheduled,
    );
    final weekRate = weekScheduled == 0 ? 0.0 : weekCompleted / weekScheduled;
    final perfectDays = days.where((day) => day.isPerfect).length;
    final bestStreak = tracker.bestCurrentStreak(asOf: today);

    return CustomScrollView(
      key: const PageStorageKey<String>('progress-scroll'),
      slivers: <Widget>[
        const SliverAppBar.large(title: Text('Progress')),
        SliverToBoxAdapter(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    if (habits.isEmpty)
                      CalmEmptyState(
                        icon: Icons.insights_rounded,
                        title: 'Your progress will show up here',
                        message:
                            'Add a habit and check it off to see your week take shape.',
                        actionLabel: 'Create a habit',
                        actionIcon: Icons.add_rounded,
                        onAction: onAddHabit,
                      )
                    else ...<Widget>[
                      _WeeklySummaryCard(
                        rate: weekRate,
                        completed: weekCompleted,
                        scheduled: weekScheduled,
                      ),
                      const SizedBox(height: 16),
                      IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            Expanded(
                              child: _StatCard(
                                icon: Icons.auto_awesome_outlined,
                                value: '$perfectDays',
                                label: perfectDays == 1
                                    ? 'Perfect day'
                                    : 'Perfect days',
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _StatCard(
                                icon: Icons.local_fire_department_outlined,
                                value:
                                    '$bestStreak ${bestStreak == 1 ? 'day' : 'days'}',
                                label: 'Best streak',
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      _WeeklyBarsCard(days: days, today: today),
                      const SizedBox(height: 24),
                      const SectionHeader(
                        title: 'Habit by habit',
                        trailing: '7 days',
                      ),
                      const SizedBox(height: 12),
                      const _DotsLegend(),
                      const SizedBox(height: 12),
                      for (var index = 0; index < habits.length; index++) ...<Widget>[
                        _HabitProgressCard(
                          key: ValueKey<String>(habits[index].id),
                          habit: habits[index],
                          streak: tracker.currentStreak(
                            habits[index],
                            asOf: today,
                          ),
                          tracker: tracker,
                          days: days,
                          today: today,
                        ),
                        if (index != habits.length - 1) const SizedBox(height: 12),
                      ],
                      const SizedBox(height: 24),
                      FilledButton.icon(
                        onPressed: onAddHabit,
                        icon: const Icon(Icons.add_rounded),
                        label: const Text('Add a habit'),
                      ),
                    ],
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

class _WeeklySummaryCard extends StatelessWidget {
  const _WeeklySummaryCard({
    required this.rate,
    required this.completed,
    required this.scheduled,
  });

  final double rate;
  final int completed;
  final int scheduled;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final onCard = scheme.onPrimaryContainer;
    final percent = (rate * 100).round();

    final String message;
    if (scheduled == 0 || completed == 0) {
      message = 'Your week is wide open. Check off one habit to begin.';
    } else if (rate >= 1) {
      message = 'A full week of check-offs. Your routine is holding steady.';
    } else if (rate >= 0.7) {
      message = 'Strong week. Keep the chain going one day at a time.';
    } else if (rate >= 0.4) {
      message = 'Good momentum. A few small check-offs go a long way.';
    } else {
      message = 'Every check-off counts. Pick one easy win next.';
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  'Last 7 days',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: onCard,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Icon(Icons.date_range_rounded, size: 22, color: onCard),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '$percent%',
            style: theme.textTheme.displaySmall?.copyWith(
              color: onCard,
              fontWeight: FontWeight.w800,
              height: 1.05,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '$completed of $scheduled check-offs',
            style: theme.textTheme.bodyLarge?.copyWith(
              color: onCard,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          TweenAnimationBuilder<double>(
            tween: Tween<double>(end: rate),
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeOutCubic,
            builder: (context, value, child) {
              return LinearProgressIndicator(
                value: value,
                minHeight: 10,
                borderRadius: BorderRadius.circular(99),
                backgroundColor: onCard.withValues(alpha: 0.16),
                color: scheme.primary,
                semanticsLabel: 'Weekly progress',
                semanticsValue: '$percent',
              );
            },
          ),
          const SizedBox(height: 12),
          Text(
            message,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: onCard,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: scheme.secondaryContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 20, color: scheme.onSecondaryContainer),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
              height: 1.1,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
              height: 1.25,
            ),
          ),
        ],
      ),
    );
  }
}

class _WeeklyBarsCard extends StatelessWidget {
  const _WeeklyBarsCard({required this.days, required this.today});

  final List<DayProgress> days;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            'Daily check-offs',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Each bar shows how much of that day you completed.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 176,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: days.map((day) {
                return Expanded(
                  child: _DayBar(
                    day: day,
                    isToday: isSameDay(day.date, today),
                  ),
                );
              }).toList(growable: false),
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
    final hasProgress = day.completed > 0;

    return Semantics(
      label:
          '${weekdayName(day.date)}, ${monthName(day.date)} ${day.date.day}. ${day.completed} of ${day.scheduled} complete.',
      child: ExcludeSemantics(
        child: Column(
          children: <Widget>[
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final available = math.max(0.0, constraints.maxHeight);
                  final target = day.scheduled == 0 ? 8.0 : day.rate * available;
                  final barHeight = math.min(
                    available,
                    math.max(8.0, target),
                  );
                  return Align(
                    alignment: Alignment.bottomCenter,
                    child: Container(
                      width: 24,
                      height: barHeight,
                      decoration: BoxDecoration(
                        color: hasProgress
                            ? scheme.primary
                            : scheme.outlineVariant.withValues(alpha: 0.8),
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            Text(
              weekdayInitial(day.date),
              style: theme.textTheme.labelSmall?.copyWith(
                color: isToday ? scheme.primary : scheme.onSurfaceVariant,
                fontWeight: isToday ? FontWeight.w800 : FontWeight.w600,
              ),
            ),
            const SizedBox(height: 2),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: isToday ? scheme.primaryContainer : Colors.transparent,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '${day.date.day}',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: isToday
                      ? scheme.onPrimaryContainer
                      : scheme.onSurfaceVariant,
                  fontWeight: isToday ? FontWeight.w800 : FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

enum _DotStatus { done, missed, notScheduled }

class _DotsLegend extends StatelessWidget {
  const _DotsLegend();

  @override
  Widget build(BuildContext context) {
    return const Wrap(
      spacing: 16,
      runSpacing: 8,
      children: <Widget>[
        _LegendItem(status: _DotStatus.done, label: 'Done'),
        _LegendItem(status: _DotStatus.missed, label: 'Missed'),
        _LegendItem(status: _DotStatus.notScheduled, label: 'Not scheduled'),
      ],
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({required this.status, required this.label});

  final _DotStatus status;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        _StatusDot(status: status, size: 20),
        const SizedBox(width: 6),
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _StatusDot extends StatelessWidget {
  const _StatusDot({required this.status, required this.size});

  final _DotStatus status;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final iconSize = size * 0.56;

    switch (status) {
      case _DotStatus.done:
        return Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: scheme.primary,
            shape: BoxShape.circle,
          ),
          child: Icon(Icons.check_rounded, size: iconSize, color: scheme.onPrimary),
        );
      case _DotStatus.missed:
        return Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: scheme.surfaceContainerHighest,
            shape: BoxShape.circle,
            border: Border.all(color: scheme.outlineVariant),
          ),
          child: Icon(
            Icons.close_rounded,
            size: iconSize,
            color: scheme.onSurfaceVariant,
          ),
        );
      case _DotStatus.notScheduled:
        return SizedBox(
          width: size,
          height: size,
          child: Icon(
            Icons.remove_rounded,
            size: iconSize * 1.2,
            color: scheme.outline,
          ),
        );
    }
  }
}

class _HabitProgressCard extends StatelessWidget {
  const _HabitProgressCard({
    super.key,
    required this.habit,
    required this.streak,
    required this.tracker,
    required this.days,
    required this.today,
  });

  final Habit habit;
  final int streak;
  final HabitTracker tracker;
  final List<DayProgress> days;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              HabitGlyph(habit: habit, size: 44),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      habit.title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${habit.category.label} · ${habit.repeatLabel} · ${streakLabel(streak)}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: days.map((day) {
              final scheduled = habit.isScheduledOn(day.date);
              final done = scheduled && tracker.isCompletedOn(habit.id, day.date);
              final status = done
                  ? _DotStatus.done
                  : scheduled
                      ? _DotStatus.missed
                      : _DotStatus.notScheduled;
              final isToday = isSameDay(day.date, today);
              final statusWord = done
                  ? 'done'
                  : scheduled
                      ? 'missed'
                      : 'not scheduled';

              return Expanded(
                child: Semantics(
                  label: '${weekdayName(day.date)}: $statusWord',
                  child: ExcludeSemantics(
                    child: Column(
                      children: <Widget>[
                        Text(
                          weekdayInitial(day.date),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: isToday
                                ? scheme.primary
                                : scheme.onSurfaceVariant,
                            fontWeight:
                                isToday ? FontWeight.w800 : FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 6),
                        _StatusDot(status: status, size: 28),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(growable: false),
          ),
        ],
      ),
    );
  }
}
