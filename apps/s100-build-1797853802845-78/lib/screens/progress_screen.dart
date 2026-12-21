import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme/app_theme.dart';
import '../util/date_helpers.dart';
import '../widgets/emoji_badge.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_editor_sheet.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({
    super.key,
    required this.store,
    required this.onGoToToday,
  });

  final HabitStore store;
  final VoidCallback onGoToToday;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final habits = store.habits;
        final today = todayOnly();
        final week = store.completionsForLastDays(7, endingOn: today);
        final completed = week.fold<int>(0, (sum, value) => sum + value);
        final possible = habits.length * 7;
        final rate = possible == 0 ? 0.0 : completed / possible;
        final best = store.bestStreak;

        return CustomScrollView(
          slivers: [
            const SliverAppBar.large(title: Text('Progress')),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  if (habits.isEmpty)
                    EmptyState(
                      emoji: '📈',
                      title: 'Nothing to chart yet',
                      message: 'Add a habit and start checking in. Your weekly '
                          'progress will appear here.',
                      actionLabel: 'Add a habit',
                      onAction: () => showHabitEditor(context, store),
                    )
                  else ...[
                    _WeekSummaryCard(
                      rate: rate,
                      completed: completed,
                      possible: possible,
                      bestStreak: best,
                    ),
                    const SizedBox(height: 16),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Daily check-ins',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Completed habits per day',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.onSurfaceVariant,
                                  ),
                            ),
                            const SizedBox(height: 16),
                            _WeekBars(
                              counts: week,
                              totalHabits: habits.length,
                              today: today,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Habit breakdown',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Last 7 days by habit',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                    ),
                    const SizedBox(height: 12),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            for (var i = 0; i < habits.length; i++) ...[
                              if (i > 0) const Divider(height: 24),
                              _HabitStatRow(habit: habits[i], today: today),
                            ],
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: onGoToToday,
                        icon: const Icon(Icons.check_circle_rounded),
                        label: const Text('Check in today'),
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

class _WeekSummaryCard extends StatelessWidget {
  const _WeekSummaryCard({
    required this.rate,
    required this.completed,
    required this.possible,
    required this.bestStreak,
  });

  final double rate;
  final int completed;
  final int possible;
  final int bestStreak;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final onContainer = scheme.onPrimaryContainer;
    final streakLabel = bestStreak == 0
        ? 'No streak yet'
        : bestStreak == 1
            ? '1 day best'
            : '$bestStreak days best';

    return Card(
      color: scheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'LAST 7 DAYS',
              style: textTheme.labelSmall?.copyWith(
                color: onContainer.withValues(alpha: 0.75),
                letterSpacing: 1.1,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 12,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  '${(rate * 100).round()}%',
                  style: textTheme.displaySmall?.copyWith(
                    color: onContainer,
                    fontWeight: FontWeight.w700,
                    height: 1.0,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: onContainer.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '🔥',
                        textScaler: TextScaler.noScaling,
                        style: const TextStyle(fontSize: 14),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        streakLabel,
                        style: textTheme.labelSmall?.copyWith(
                          color: onContainer,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '$completed of $possible check-ins complete',
              style: textTheme.bodyMedium?.copyWith(
                color: onContainer.withValues(alpha: 0.85),
              ),
            ),
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: rate,
                minHeight: 10,
                backgroundColor: onContainer.withValues(alpha: 0.15),
                color: onContainer,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WeekBars extends StatelessWidget {
  const _WeekBars({
    required this.counts,
    required this.totalHabits,
    required this.today,
  });

  final List<int> counts;
  final int totalHabits;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final days = List<DateTime>.generate(
      counts.length,
      (index) => today.subtract(Duration(days: counts.length - 1 - index)),
    );

    return Row(
      children: [
        for (var i = 0; i < counts.length; i++) ...[
          if (i > 0) const SizedBox(width: 6),
          Expanded(
            child: Column(
              children: [
                Text(
                  '${counts[i]}',
                  style: textTheme.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                SizedBox(
                  height: 92,
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 320),
                      curve: Curves.easeOutCubic,
                      width: 18,
                      height: counts[i] == 0
                          ? 6
                          : (92 * counts[i] / totalHabits)
                              .clamp(10, 92)
                              .toDouble(),
                      decoration: BoxDecoration(
                        color: counts[i] == 0
                            ? scheme.surfaceContainerHighest
                            : isSameDay(days[i], today)
                                ? scheme.primary
                                : scheme.primary.withValues(alpha: 0.55),
                        borderRadius: BorderRadius.circular(9),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    weekdayShort(days[i]),
                    maxLines: 1,
                    style: textTheme.labelSmall?.copyWith(
                      color: isSameDay(days[i], today)
                          ? scheme.primary
                          : scheme.onSurfaceVariant,
                      fontWeight: isSameDay(days[i], today)
                          ? FontWeight.w700
                          : FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _HabitStatRow extends StatelessWidget {
  const _HabitStatRow({required this.habit, required this.today});

  final Habit habit;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final done = habit.completedInLastDays(today, days: 7);
    final rate = done / 7;
    final accent = readableAccent(context, habit.color);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            EmojiBadge(emoji: habit.emoji, color: habit.color, size: 38),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                habit.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '${(rate * 100).round()}%',
              style: textTheme.labelLarge?.copyWith(
                color: accent,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: rate,
            minHeight: 8,
            color: accent,
            backgroundColor: scheme.surfaceContainerHighest,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '$done of 7 days',
          style: textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
