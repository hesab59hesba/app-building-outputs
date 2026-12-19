import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../utils/formatters.dart';
import '../widgets/animated_progress_bar.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_editor_sheet.dart';
import '../widgets/habit_visuals.dart';

/// Seven-day summary, completion chart, and current habit streaks.
class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key, required this.store});

  final HabitStore store;

  Future<void> _openEditor(BuildContext context) {
    return showHabitEditor(context, store: store);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (BuildContext context, Widget? child) {
        final ThemeData theme = Theme.of(context);
        final ColorScheme scheme = theme.colorScheme;
        final List<Habit> habits = store.habits;

        if (habits.isEmpty) {
          return CustomScrollView(
            key: const PageStorageKey<String>('progress-scroll'),
            primary: false,
            slivers: <Widget>[
              const SliverAppBar.large(
                pinned: true,
                title: Text('Progress'),
              ),
              SliverFillRemaining(
                hasScrollBody: false,
                child: EmptyState(
                  icon: Icons.insights_rounded,
                  title: 'Your progress will show up here',
                  message:
                      'Add a habit and check it off to start building your weekly rhythm and streaks.',
                  actionLabel: 'Add a habit',
                  onAction: () => _openEditor(context),
                ),
              ),
            ],
          );
        }

        final List<DayProgress> days = store.lastDays(7);
        final int completed = days.fold<int>(
          0,
          (int sum, DayProgress day) => sum + day.completed,
        );
        final int total = days.fold<int>(
          0,
          (int sum, DayProgress day) => sum + day.total,
        );
        final double rate = total == 0 ? 0 : completed / total;

        final List<({Habit habit, int streak})> streakEntries =
            <({Habit habit, int streak})>[
          for (final Habit habit in habits)
            (habit: habit, streak: store.currentStreak(habit)),
        ];
        streakEntries.sort(
            (({Habit habit, int streak}) a, ({Habit habit, int streak}) b) {
          final int byStreak = b.streak.compareTo(a.streak);
          return byStreak != 0
              ? byStreak
              : a.habit.name.compareTo(b.habit.name);
        });

        return CustomScrollView(
          key: const PageStorageKey<String>('progress-scroll'),
          primary: false,
          slivers: <Widget>[
            const SliverAppBar.large(
              pinned: true,
              title: Text('Progress'),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              sliver: SliverList.list(
                children: <Widget>[
                  Text('Your week at a glance',
                      style: theme.textTheme.titleLarge),
                  const SizedBox(height: 8),
                  Text(
                    'A look at your last seven days and the streaks you are building.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 24),
                  _WeeklySummaryCard(
                    rate: rate,
                    completed: completed,
                    total: total,
                  ),
                  const SizedBox(height: 16),
                  _QuickStatsCard(
                    bestStreak: store.bestCurrentStreak,
                    totalCheckIns: store.totalCheckIns,
                  ),
                  const SizedBox(height: 24),
                  _WeeklyChartCard(days: days),
                  const SizedBox(height: 24),
                  _StreaksCard(entries: streakEntries),
                ],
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
    required this.total,
  });

  final double rate;
  final int completed;
  final int total;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool hasData = total > 0;

    return Card(
      color: scheme.primaryContainer,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        '7-day completion',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: scheme.onPrimaryContainer,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        hasData ? percentLabel(rate) : 'No check-ins yet',
                        style: hasData
                            ? theme.textTheme.displaySmall?.copyWith(
                                color: scheme.onPrimaryContainer,
                              )
                            : theme.textTheme.headlineSmall?.copyWith(
                                color: scheme.onPrimaryContainer,
                              ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        hasData
                            ? '$completed of $total check-ins completed'
                            : 'Your first check-ins will show up here.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onPrimaryContainer,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Container(
                  width: 64,
                  height: 64,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: scheme.primary,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.insights_rounded,
                    size: 32,
                    color: scheme.onPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            AnimatedProgressBar(
              value: rate,
              height: 8,
              color: scheme.onPrimaryContainer,
              trackColor: scheme.onPrimaryContainer.withValues(alpha: 0.18),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickStatsCard extends StatelessWidget {
  const _QuickStatsCard({
    required this.bestStreak,
    required this.totalCheckIns,
  });

  final int bestStreak;
  final int totalCheckIns;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Expanded(
                child: _StatBlock(
                  icon: Icons.local_fire_department_rounded,
                  iconColor: flameColor(theme.brightness),
                  label: 'Best current streak',
                  value: bestStreak == 0
                      ? 'None yet'
                      : streakCountLabel(bestStreak),
                ),
              ),
              VerticalDivider(
                width: 25,
                thickness: 1,
                color: scheme.outlineVariant.withValues(alpha: 0.6),
              ),
              Expanded(
                child: _StatBlock(
                  icon: Icons.task_alt_rounded,
                  iconColor: scheme.primary,
                  label: 'Total check-ins',
                  value: '$totalCheckIns',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatBlock extends StatelessWidget {
  const _StatBlock({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Icon(icon, size: 20, color: iconColor),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(value, style: theme.textTheme.titleLarge),
      ],
    );
  }
}

class _WeeklyChartCard extends StatelessWidget {
  const _WeeklyChartCard({required this.days});

  final List<DayProgress> days;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text('Past 7 days', style: theme.textTheme.titleMedium),
                      const SizedBox(height: 4),
                      Text(
                        'Daily check-ins completed',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: scheme.primaryContainer,
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    'Today',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: scheme.onPrimaryContainer,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 168,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  for (var index = 0; index < days.length; index++)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: _DayBar(
                          day: days[index],
                          isToday: index == days.length - 1,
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
}

class _DayBar extends StatelessWidget {
  const _DayBar({required this.day, required this.isToday});

  final DayProgress day;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final Brightness brightness = theme.brightness;
    final String weekday = weekdayNames[day.date.weekday - 1];
    final String semanticsLabel = day.total == 0
        ? '$weekday${isToday ? ', today' : ''}: no habits scheduled'
        : '$weekday${isToday ? ', today' : ''}: ${day.completed} of ${day.total} complete';
    final Color fillColor = isToday
        ? scheme.primary
        : scheme.primary.withValues(
            alpha: brightness == Brightness.dark ? 0.62 : 0.42,
          );

    return Semantics(
      label: semanticsLabel,
      child: ExcludeSemantics(
        child: Column(
          children: <Widget>[
            SizedBox(
              height: 20,
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    '${day.completed}/${day.total}',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color:
                          isToday ? scheme.onSurface : scheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Expanded(
              child: Container(
                width: 24,
                alignment: Alignment.bottomCenter,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0, end: day.rate.clamp(0.0, 1.0)),
                  duration: const Duration(milliseconds: 520),
                  curve: Curves.easeOutCubic,
                  builder: (
                    BuildContext context,
                    double value,
                    Widget? child,
                  ) {
                    if (day.total == 0 || day.completed == 0) {
                      return const SizedBox.shrink();
                    }
                    return FractionallySizedBox(
                      heightFactor: value,
                      widthFactor: 1,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: fillColor,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 8),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                weekdayTwoLetter[day.date.weekday - 1],
                style: theme.textTheme.labelMedium?.copyWith(
                  color: isToday ? scheme.primary : scheme.onSurfaceVariant,
                  fontWeight: isToday ? FontWeight.w700 : FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Container(
              width: 4,
              height: 4,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isToday ? scheme.primary : Colors.transparent,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StreaksCard extends StatelessWidget {
  const _StreaksCard({required this.entries});

  final List<({Habit habit, int streak})> entries;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text('Habit streaks', style: theme.textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(
              'Keep a run going by checking off each habit on its scheduled days.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            for (var index = 0; index < entries.length; index++) ...<Widget>[
              if (index > 0)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Divider(
                    height: 1,
                    color: scheme.outlineVariant.withValues(alpha: 0.5),
                  ),
                ),
              _StreakRow(
                habit: entries[index].habit,
                streak: entries[index].streak,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _StreakRow extends StatelessWidget {
  const _StreakRow({required this.habit, required this.streak});

  final Habit habit;
  final int streak;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final Brightness brightness = theme.brightness;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: <Widget>[
          HabitIconBadge(
            icon: habit.icon,
            color: habit.color,
            size: 40,
            iconSize: 22,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(habit.name, style: theme.textTheme.titleSmall),
                const SizedBox(height: 2),
                Text(
                  streakSentence(streak),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          if (streak > 0) ...<Widget>[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: flameTint(brightness),
                borderRadius: BorderRadius.circular(99),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(
                    Icons.local_fire_department_rounded,
                    size: 16,
                    color: flameColor(brightness),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '$streak',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: scheme.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
