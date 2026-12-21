import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme/app_theme.dart';
import '../utils/date_format.dart';
import '../widgets/calm_empty_state.dart';
import '../widgets/habit_tile.dart';
import '../widgets/progress_ring.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({
    super.key,
    required this.store,
    required this.onAddHabit,
  });

  final HabitStore store;
  final VoidCallback onAddHabit;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (BuildContext context, Widget? child) {
        final DateTime now = DateTime.now();
        final List<Habit> habits = store.habits;
        final int done = store.completedOn(now);
        final int total = habits.length;
        final double completion = total == 0 ? 0.0 : done / total;
        final ThemeData theme = Theme.of(context);
        final ColorScheme scheme = theme.colorScheme;

        return CustomScrollView(
          slivers: <Widget>[
            SliverAppBar.large(
              title: const Text('Stress 10'),
              actions: <Widget>[
                IconButton.filledTonal(
                  onPressed: onAddHabit,
                  tooltip: 'Add habit',
                  icon: const Icon(Icons.add_rounded),
                ),
                const SizedBox(width: 8),
              ],
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
              sliver: SliverList(
                delegate: SliverChildListDelegate(<Widget>[
                  Text(
                    greetingFor(now),
                    style: theme.textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    formatFullDate(now),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 20),
                  _TodaySummary(
                    done: done,
                    total: total,
                    completion: completion,
                    bestStreak: store.bestStreak,
                  ),
                  const SizedBox(height: 24),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          'Daily checklist',
                          style: theme.textTheme.titleLarge,
                        ),
                      ),
                      if (total > 0)
                        Text(
                          '$done of $total',
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: scheme.primary,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (habits.isEmpty)
                    CalmEmptyState(
                      icon: Icons.spa_outlined,
                      title: 'A calm start',
                      message:
                          'Add one small habit to begin your daily checklist.',
                      actionLabel: 'Add your first habit',
                      onAction: onAddHabit,
                    )
                  else ...<Widget>[
                    for (final Habit habit in habits)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: HabitTile(
                          habit: habit,
                          done: store.isDone(habit, now),
                          streak: store.streakFor(habit, end: now),
                          onToggle: () {
                            HapticFeedback.lightImpact();
                            store.toggle(habit, now);
                          },
                        ),
                      ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: onAddHabit,
                        icon: const Icon(Icons.add_rounded),
                        label: const Text('Add a habit'),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Your checklist starts fresh each day.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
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

class _TodaySummary extends StatelessWidget {
  const _TodaySummary({
    required this.done,
    required this.total,
    required this.completion,
    required this.bestStreak,
  });

  final int done;
  final int total;
  final double completion;
  final int bestStreak;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool allDone = total > 0 && done == total;
    final String message;
    if (total == 0) {
      message = 'Add a habit to begin.';
    } else if (allDone) {
      message = 'Everything checked in. Enjoy the calm.';
    } else if (done == 0) {
      message = 'A small check-in is a good place to start.';
    } else {
      message = 'Nice work. Keep the momentum gentle.';
    }

    final Widget ring = ProgressRing(
      value: completion,
      size: 86,
      color: allDone ? AppColors.success(context) : null,
    );

    final Widget copy = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text('Today\'s calm plan', style: theme.textTheme.titleMedium),
        const SizedBox(height: 4),
        Text(
          '$done of $total habits checked in',
          style: theme.textTheme.bodyLarge,
        ),
        const SizedBox(height: 4),
        Text(
          message,
          style: theme.textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        if (bestStreak > 0 && total > 0) ...<Widget>[
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.successContainer(context),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(
                  Icons.local_fire_department_outlined,
                  size: 18,
                  color: AppColors.success(context),
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    'Best streak: $bestStreak day${bestStreak == 1 ? '' : 's'}',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: AppColors.onSuccessContainer(context),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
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
