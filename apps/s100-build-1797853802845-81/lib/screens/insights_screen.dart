import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../dates.dart';
import '../habit_store.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_editor.dart';

class InsightsScreen extends StatelessWidget {
  const InsightsScreen({super.key, required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final List<Habit> habits = store.habits;

    if (habits.isEmpty) {
      return Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: CustomScrollView(
            key: const PageStorageKey<String>('insights-scroll'),
            slivers: <Widget>[
              const SliverAppBar.large(title: Text('Insights')),
              SliverFillRemaining(
                hasScrollBody: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
                  child: EmptyState(
                    icon: Icons.insights_rounded,
                    title: 'Your trends will appear here',
                    message:
                        'Add a habit and check it off each day. This page will '
                        'then show your weekly rhythm and streaks.',
                    actionLabel: 'Add your first habit',
                    onAction: () {
                      HapticFeedback.mediumImpact();
                      showHabitEditor(context, store);
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final DateTime today = store.today;
    final List<DateTime> days = List<DateTime>.generate(
      7,
      (int index) => addDays(today, index - 6),
    );
    final List<int> counts = days.map(store.doneCount).toList();
    final List<int> totals = days.map(store.activeCountOn).toList();
    final int weekDone = counts.fold(0, (int sum, int value) => sum + value);
    final int weekPossible =
        totals.fold(0, (int sum, int value) => sum + value);
    final double weekRate = weekPossible == 0 ? 0 : weekDone / weekPossible;
    final int perfectDays = store.perfectDaysInLastDays(7);

    Habit? bestHabit;
    int bestStreak = 0;
    for (final Habit habit in habits) {
      final int longest = store.longestStreak(habit);
      if (longest > bestStreak) {
        bestStreak = longest;
        bestHabit = habit;
      }
    }

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: CustomScrollView(
          key: const PageStorageKey<String>('insights-scroll'),
          slivers: <Widget>[
            const SliverAppBar.large(title: Text('Insights')),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
              sliver: SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    'A gentle look at your last seven days.',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: scheme.onSurfaceVariant,
                      height: 1.4,
                    ),
                  ),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              sliver: SliverToBoxAdapter(
                child: _WeeklyCard(
                  days: days,
                  counts: counts,
                  totals: totals,
                  weekDone: weekDone,
                  weekPossible: weekPossible,
                  weekRate: weekRate,
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              sliver: SliverToBoxAdapter(
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Expanded(
                        child: _StatCard(
                          icon: Icons.task_alt_rounded,
                          iconBackground: scheme.primaryContainer,
                          iconForeground: scheme.onPrimaryContainer,
                          label: 'Perfect days',
                          value: '$perfectDays',
                          caption: 'In the last 7 days',
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _StatCard(
                          icon: Icons.local_fire_department_rounded,
                          iconBackground: scheme.tertiaryContainer,
                          iconForeground: scheme.onTertiaryContainer,
                          label: 'Best streak',
                          value: '$bestStreak day${bestStreak == 1 ? '' : 's'}',
                          caption: bestHabit == null
                              ? 'No streak yet'
                              : bestHabit.name,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
              sliver: SliverToBoxAdapter(
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Semantics(
                        header: true,
                        child: Text(
                          'By habit',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Last 7 days',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverList.separated(
                itemCount: habits.length,
                separatorBuilder: (BuildContext context, int index) =>
                    const SizedBox(height: 12),
                itemBuilder: (BuildContext context, int index) {
                  final Habit habit = habits[index];
                  return _HabitInsightCard(
                    key: ValueKey<String>('insight-${habit.id}'),
                    habit: habit,
                    completed: store.completionsInLastDays(habit, 7),
                  );
                },
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 32)),
          ],
        ),
      ),
    );
  }
}

class _WeeklyCard extends StatelessWidget {
  const _WeeklyCard({
    required this.days,
    required this.counts,
    required this.totals,
    required this.weekDone,
    required this.weekPossible,
    required this.weekRate,
  });

  final List<DateTime> days;
  final List<int> counts;
  final List<int> totals;
  final int weekDone;
  final int weekPossible;
  final double weekRate;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Last 7 days',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '$weekDone of $weekPossible check-ins',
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
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '${(weekRate * 100).round()}%',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: scheme.onPrimaryContainer,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _WeekChart(days: days, counts: counts, totals: totals),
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
    required this.totals,
  });

  final List<DateTime> days;
  final List<int> counts;
  final List<int> totals;

  String _semanticSummary() {
    final StringBuffer buffer = StringBuffer(
      'Daily check-ins for the last seven days. ',
    );
    for (int index = 0; index < days.length; index++) {
      final DateTime day = days[index];
      final String dayName =
          index == days.length - 1 ? 'Today' : kWeekdayNames[day.weekday - 1];
      buffer.write(
        '$dayName: ${counts[index]} of ${totals[index]} completed. ',
      );
    }
    return buffer.toString().trim();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final AppSemanticColors semantic = context.semanticColors;
    final double textScale = MediaQuery.textScalerOf(context).scale(1);
    final double chartHeight = 124 + 36 * textScale;

    return Semantics(
      container: true,
      label: _semanticSummary(),
      child: ExcludeSemantics(
        child: SizedBox(
          height: chartHeight,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: List<Widget>.generate(days.length, (int index) {
              final DateTime day = days[index];
              final int count = counts[index];
              final int total = totals[index];
              final bool isToday = index == days.length - 1;
              final double barHeight = count == 0 || total == 0
                  ? 6
                  : (104 * count / total).clamp(14, 104).toDouble();
              final Color barColor = count == 0
                  ? scheme.outlineVariant
                  : (count == total ? semantic.success : scheme.primary);
              final String label =
                  isToday ? 'Today' : kShortWeekdayNames[day.weekday - 1];

              return Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: <Widget>[
                    Text(
                      '$count',
                      maxLines: 1,
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: count == 0
                            ? scheme.onSurfaceVariant
                            : scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 4),
                    SizedBox(
                      height: 104,
                      child: Stack(
                        alignment: Alignment.bottomCenter,
                        children: <Widget>[
                          Container(
                            width: 22,
                            height: 104,
                            decoration: BoxDecoration(
                              color: scheme.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(999),
                            ),
                          ),
                          TweenAnimationBuilder<double>(
                            tween: Tween<double>(begin: 0, end: barHeight),
                            duration: const Duration(milliseconds: 600),
                            curve: Curves.easeOutCubic,
                            builder: (
                              BuildContext context,
                              double value,
                              Widget? child,
                            ) {
                              return Container(
                                width: 22,
                                height: value,
                                decoration: BoxDecoration(
                                  color: barColor,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        label,
                        maxLines: 1,
                        style: theme.textTheme.labelSmall?.copyWith(
                          fontWeight:
                              isToday ? FontWeight.w800 : FontWeight.w500,
                          color: isToday
                              ? scheme.primary
                              : scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.iconBackground,
    required this.iconForeground,
    required this.label,
    required this.value,
    required this.caption,
  });

  final IconData icon;
  final Color iconBackground;
  final Color iconForeground;
  final String label;
  final String value;
  final String caption;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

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
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 22, color: iconForeground),
            ),
            const SizedBox(height: 12),
            Text(
              label,
              style: theme.textTheme.labelMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 2),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                value,
                maxLines: 1,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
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
      ),
    );
  }
}

class _HabitInsightCard extends StatelessWidget {
  const _HabitInsightCard({
    super.key,
    required this.habit,
    required this.completed,
  });

  final Habit habit;
  final int completed;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final Brightness brightness = theme.brightness;
    final int percent = (completed / 7 * 100).round();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: <Widget>[
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: habit.tone.container(brightness),
                shape: BoxShape.circle,
              ),
              child: Icon(
                habit.icon,
                size: 20,
                color: habit.tone.onContainer(brightness),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    habit.name,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: completed / 7,
                      minHeight: 8,
                      backgroundColor: scheme.surfaceContainerHighest,
                      color: habit.tone.onContainer(brightness),
                      semanticsLabel: '${habit.name} last 7 days',
                      semanticsValue: '${(completed / 7 * 100).round()}%',
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '$completed of 7 days',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Text(
              '$percent%',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
