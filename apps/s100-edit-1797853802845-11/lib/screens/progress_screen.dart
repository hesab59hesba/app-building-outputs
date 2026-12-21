import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../utils/date_utils.dart';
import '../widgets/calm_empty_state.dart';
import '../widgets/habit_editor_sheet.dart';
import '../widgets/habit_glyph.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key, required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      body: ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          final now = DateTime.now();
          final habits = store.habits;

          if (habits.isEmpty) {
            return CustomScrollView(
              slivers: [
                const SliverAppBar.large(title: Text('Progress')),
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: CalmEmptyState(
                    icon: Icons.insights_rounded,
                    title: 'No progress yet',
                    message:
                        'Create a habit and check it off to see your rhythm here.',
                    actionLabel: 'Create a habit',
                    onAction: () => showHabitEditor(context, store),
                  ),
                ),
              ],
            );
          }

          final days = recentDays(7, now: now);
          final weekTotal = habits.length * days.length;
          final weekDone = days.fold<int>(
            0,
            (sum, day) => sum + store.completedOn(day),
          );
          final rate = weekTotal == 0 ? 0.0 : weekDone / weekTotal;
          final bestStreak = store.longestCurrentStreak(now: now);
          final totalCheckIns = store.totalCheckIns;

          return CustomScrollView(
            slivers: [
              const SliverAppBar.large(title: Text('Progress')),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _WeekCard(
                        rate: rate,
                        weekDone: weekDone,
                        weekTotal: weekTotal,
                      ),
                      const SizedBox(height: 12),
                      IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(
                              child: _StatCard(
                                icon: Icons.local_fire_department_rounded,
                                value: '$bestStreak',
                                label: 'Current streak',
                                accent: scheme.tertiary,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _StatCard(
                                icon: Icons.task_alt_rounded,
                                value: '$totalCheckIns',
                                label: 'Total check-ins',
                                accent: scheme.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Last 7 days',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Text(
                            'Daily rhythm',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _WeekChart(store: store, days: days, now: now),
                      const SizedBox(height: 24),
                      Text(
                        'By habit',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverList.separated(
                  itemCount: habits.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 10),
                  itemBuilder: (context, index) => _HabitBreakdown(
                    store: store,
                    habit: habits[index],
                    days: days,
                    now: now,
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 32)),
            ],
          );
        },
      ),
    );
  }
}

class _WeekCard extends StatelessWidget {
  const _WeekCard({
    required this.rate,
    required this.weekDone,
    required this.weekTotal,
  });

  final double rate;
  final int weekDone;
  final int weekTotal;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final percent = (rate * 100).round();

    final message = rate >= 0.8
        ? 'Strong week. Keep the rhythm.'
        : rate >= 0.5
            ? 'Good pace. A few more check-ins.'
            : rate > 0
                ? 'A start is a start.'
                : 'A fresh week is waiting.';

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.35),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'This week',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '$percent%',
                style: theme.textTheme.displaySmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: scheme.primary,
                  height: 1,
                ),
              ),
              const SizedBox(width: 10),
              Flexible(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    'check-ins complete',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: rate,
              minHeight: 10,
              backgroundColor: scheme.surfaceContainerHighest,
              color: scheme.primary,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            message,
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '$weekDone of $weekTotal check-ins in the last 7 days',
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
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
    required this.accent,
  });

  final IconData icon;
  final String value;
  final String label;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.35),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.14),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 22, color: accent),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w700,
              height: 1,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _WeekChart extends StatelessWidget {
  const _WeekChart({
    required this.store,
    required this.days,
    required this.now,
  });

  final HabitStore store;
  final List<DateTime> days;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final total = store.habits.length;
    final today = dayOnly(now);

    return Container(
      height: 190,
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.35),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final day in days)
            Expanded(
              child: Semantics(
                label:
                    '${weekdayLong(day)}: ${store.completedOn(day)} of $total habits',
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: Column(
                    children: [
                      Text(
                        '${store.completedOn(day)}',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: dayOnly(day) == today
                              ? scheme.primary
                              : scheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Expanded(
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            final count = store.completedOn(day);
                            final maxHeight = constraints.maxHeight;
                            final barHeight = count == 0
                                ? 8.0
                                : 12.0 +
                                    (maxHeight - 12) * (count / total);
                            return Align(
                              alignment: Alignment.bottomCenter,
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 350),
                                curve: Curves.easeOutCubic,
                                width: 22,
                                height: barHeight,
                                decoration: BoxDecoration(
                                  color: count == 0
                                      ? scheme.surfaceContainerHighest
                                      : scheme.primary.withValues(
                                          alpha: dayOnly(day) == today
                                              ? 1
                                              : 0.55,
                                        ),
                                  borderRadius: BorderRadius.circular(7),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        weekdayShort(day),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: dayOnly(day) == today
                              ? scheme.primary
                              : scheme.onSurfaceVariant,
                          fontWeight: dayOnly(day) == today
                              ? FontWeight.w700
                              : FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _HabitBreakdown extends StatelessWidget {
  const _HabitBreakdown({
    required this.store,
    required this.habit,
    required this.days,
    required this.now,
  });

  final HabitStore store;
  final Habit habit;
  final List<DateTime> days;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final today = dayOnly(now);
    final count = days.where(habit.isDoneOn).length;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.35),
        ),
      ),
      child: Row(
        children: [
          HabitGlyph(habit: habit, size: 40),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        habit.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '$count of ${days.length}',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Semantics(
                  label:
                      '${habit.name}: completed on $count of the last ${days.length} days',
                  child: ExcludeSemantics(
                    child: Row(
                      children: [
                        for (final day in days)
                          Padding(
                            padding: const EdgeInsets.only(right: 4),
                            child: _DayDot(
                              done: habit.isDoneOn(day),
                              isToday: dayOnly(day) == today,
                              color: habit.color,
                            ),
                          ),
                      ],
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

class _DayDot extends StatelessWidget {
  const _DayDot({
    required this.done,
    required this.isToday,
    required this.color,
  });

  final bool done;
  final bool isToday;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    var fill = color;
    if (theme.brightness == Brightness.dark) {
      fill = HSLColor.fromColor(color)
          .withLightness(0.72)
          .withSaturation(0.45)
          .toColor();
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      width: 12,
      height: 12,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: done ? fill : Colors.transparent,
        border: Border.all(
          color: done
              ? fill
              : isToday
                  ? scheme.primary
                  : scheme.outlineVariant,
          width: isToday ? 2 : 1.5,
        ),
      ),
    );
  }
}
