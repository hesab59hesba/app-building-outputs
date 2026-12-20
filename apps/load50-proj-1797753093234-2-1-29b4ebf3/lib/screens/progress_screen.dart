import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme/app_theme.dart';
import '../utils/date_labels.dart';
import '../widgets/add_habit_sheet.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_emoji_badge.dart';
import '../widgets/surface_card.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key, required this.store});

  final HabitStore store;

  Future<void> _addHabit(BuildContext context) {
    HapticFeedback.selectionClick();
    return showAddHabitSheet(context, store);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final habits = store.habits;
    final today = store.today;
    final children = <Widget>[
      Text(
        'A calm look at how your routines are growing.',
        style: theme.textTheme.bodyLarge?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
      ),
      const SizedBox(height: 16),
    ];

    if (habits.isEmpty) {
      children.add(
        EmptyState(
          icon: Icons.insights_rounded,
          title: 'No progress yet',
          message: 'Add a habit and your weekly insights will appear here.',
          action: FilledButton.icon(
            onPressed: () => _addHabit(context),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Add a habit'),
          ),
        ),
      );
    } else {
      final week = store.lastSevenDays;
      final weekPercent = (store.weekProgress * 100).round();
      final bestStreak = store.bestCurrentStreak;
      final bestLabel = bestStreak == 1 ? '1 day' : '$bestStreak days';

      children.addAll(<Widget>[
        _WeekSummary(percent: weekPercent),
        const SizedBox(height: 16),
        _WeekChart(days: week, today: today),
        const SizedBox(height: 16),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Expanded(
                child: _StatCard(
                  icon: Icons.local_fire_department_outlined,
                  value: bestLabel,
                  label: 'Best active streak',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatCard(
                  icon: Icons.task_alt_rounded,
                  value: '${store.totalCheckIns}',
                  label: 'Total check-ins',
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Text(
          'By habit',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 12),
        SurfaceCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Column(
            children: <Widget>[
              for (var index = 0; index < habits.length; index++) ...<Widget>[
                if (index > 0)
                  Divider(
                    height: 1,
                    color: scheme.outlineVariant.withValues(alpha: 0.5),
                  ),
                _HabitBreakdown(habit: habits[index], today: today),
              ],
            ],
          ),
        ),
      ]);
    }

    return CustomScrollView(
      key: const PageStorageKey<String>('progress-scroll'),
      slivers: <Widget>[
        const SliverAppBar.large(title: Text('Progress')),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
          sliver: SliverList.list(children: children),
        ),
      ],
    );
  }
}

class _WeekSummary extends StatelessWidget {
  const _WeekSummary({required this.percent});

  final int percent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final foreground = scheme.onPrimaryContainer;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  'This week',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: foreground,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Icon(Icons.insights_rounded, color: foreground),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            '$percent%',
            style: theme.textTheme.displayMedium?.copyWith(
              color: foreground,
              fontWeight: FontWeight.w700,
              height: 1.05,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'of check-ins complete',
            style: theme.textTheme.bodyLarge?.copyWith(
              color: foreground.withValues(alpha: 0.86),
            ),
          ),
        ],
      ),
    );
  }
}

class _WeekChart extends StatelessWidget {
  const _WeekChart({required this.days, required this.today});

  final List<DaySummary> days;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final average = days.isEmpty
        ? 0.0
        : days.fold<double>(0, (sum, day) => sum + day.rate) / days.length;

    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  'Daily completion',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${(average * 100).round()}%',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: scheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 140,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                for (final day in days)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: Column(
                        children: <Widget>[
                          Expanded(
                            child: LayoutBuilder(
                              builder: (context, constraints) {
                                final rate = day.rate.clamp(0.0, 1.0);
                                final barHeight = rate <= 0
                                    ? 6.0
                                    : 8.0 +
                                        (constraints.maxHeight - 8.0) * rate;
                                return Align(
                                  alignment: Alignment.bottomCenter,
                                  child: Semantics(
                                    label:
                                        '${weekdayName(day.date)}: ${day.completed} of ${day.total} complete',
                                    child: ExcludeSemantics(
                                      child: AnimatedContainer(
                                        duration: const Duration(
                                          milliseconds: 350,
                                        ),
                                        curve: Curves.easeOutCubic,
                                        width: 24,
                                        height: barHeight,
                                        decoration: BoxDecoration(
                                          color: rate > 0
                                              ? scheme.primary
                                              : scheme.surfaceContainerHighest,
                                          border: rate <= 0
                                              ? Border.all(
                                                  color: scheme.outlineVariant,
                                                )
                                              : null,
                                          borderRadius:
                                              const BorderRadius.vertical(
                                            top: Radius.circular(8),
                                            bottom: Radius.circular(4),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 8),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              shortWeekday(day.date),
                              maxLines: 1,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: isSameDay(day.date, today)
                                    ? scheme.primary
                                    : scheme.onSurfaceVariant,
                                fontWeight: isSameDay(day.date, today)
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              ),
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
    return SurfaceCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(icon, size: 24, color: scheme.primary),
          const SizedBox(height: 12),
          Text(
            value,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _HabitBreakdown extends StatelessWidget {
  const _HabitBreakdown({required this.habit, required this.today});

  final Habit habit;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final count = habit.completionsInLastDays(today, 7);
    final progress = count / 7;
    final accent = AppPalette.habitAccent(context, habit.colorIndex);

    return Semantics(
      label: '${habit.name}: $count of 7 days complete',
      child: ExcludeSemantics(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  HabitEmojiBadge(
                    emoji: habit.emoji,
                    colorIndex: habit.colorIndex,
                    size: 42,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      habit.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '$count of 7',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 8,
                  color: accent,
                  backgroundColor: scheme.surfaceContainerHighest,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
