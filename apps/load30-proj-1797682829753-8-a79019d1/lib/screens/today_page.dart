import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme.dart';
import '../widgets/add_habit_sheet.dart';
import '../widgets/empty_state.dart';

class TodayPage extends StatelessWidget {
  const TodayPage({super.key, required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final habits = store.habits;
    final now = DateTime.now();
    final dateLabel = MaterialLocalizations.of(context).formatFullDate(now);

    return CustomScrollView(
      slivers: <Widget>[
        SliverAppBar.large(
          title: const Text('Today'),
          actions: <Widget>[
            IconButton(
              tooltip: 'Add habit',
              onPressed: () => showAddHabitSheet(context, store),
              icon: const Icon(Icons.add),
            ),
          ],
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
          sliver: SliverList(
            delegate: SliverChildListDelegate(<Widget>[
              Text(
                dateLabel,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              _TodayProgressCard(store: store),
              const SizedBox(height: 24),
              if (habits.isEmpty)
                EmptyState(
                  icon: Icons.checklist_rounded,
                  title: 'No habits yet',
                  message:
                      'Add your first habit and start a gentle daily streak.',
                  actionLabel: 'Add a habit',
                  onAction: () => showAddHabitSheet(context, store),
                )
              else ...<Widget>[
                Text(
                  'Daily checklist',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                for (final habit in habits) ...<Widget>[
                  _HabitCheckTile(store: store, habit: habit),
                  const SizedBox(height: 12),
                ],
              ],
            ]),
          ),
        ),
      ],
    );
  }
}

class _TodayProgressCard extends StatelessWidget {
  const _TodayProgressCard({required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = context.appColors;
    final total = store.totalHabits;
    final done = store.completedToday;
    final progress = store.todayProgress;
    final allDone = total > 0 && done == total;
    final accent = allDone ? colors.success : scheme.primary;

    final String message;
    if (total == 0) {
      message = 'A fresh start is one habit away.';
    } else if (allDone) {
      message = 'All done. Enjoy the rest of your day.';
    } else if (done == 0) {
      message = 'One small check is all it takes to begin.';
    } else {
      message = 'Nice work. Keep the momentum going.';
    }

    final titleColor = allDone ? colors.onSuccessContainer : scheme.onSurface;
    final bodyColor =
        allDone ? colors.onSuccessContainer : scheme.onSurfaceVariant;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: allDone ? colors.successContainer : scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: <Widget>[
          SizedBox(
            width: 76,
            height: 76,
            child: Stack(
              alignment: Alignment.center,
              children: <Widget>[
                SizedBox(
                  width: 76,
                  height: 76,
                  child: CircularProgressIndicator(
                    value: progress,
                    strokeWidth: 8,
                    strokeCap: StrokeCap.round,
                    color: accent,
                    backgroundColor: allDone
                        ? colors.onSuccessContainer.withValues(alpha: 0.16)
                        : scheme.surfaceContainerHighest,
                  ),
                ),
                Text(
                  '${(progress * 100).round()}%',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: titleColor,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  total == 0 ? 'Start small' : '$done of $total done',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: titleColor,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  message,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: bodyColor,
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

class _HabitCheckTile extends StatelessWidget {
  const _HabitCheckTile({required this.store, required this.habit});

  final HabitStore store;
  final Habit habit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = context.appColors;
    final completed = store.isCompletedToday(habit);
    final streak = habit.currentStreak;

    final String subtitle;
    if (completed) {
      subtitle = 'Checked off today';
    } else if (streak > 0) {
      subtitle = '$streak day streak';
    } else {
      subtitle = 'Tap to check off';
    }

    return MergeSemantics(
      child: Material(
        color: completed ? colors.successContainer : scheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(
            color: completed
                ? colors.success.withValues(alpha: 0.35)
                : scheme.outlineVariant,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            HapticFeedback.lightImpact();
            store.toggleToday(habit);
          },
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
            child: Row(
              children: <Widget>[
                Container(
                  width: 48,
                  height: 48,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: scheme.surface.withValues(alpha: 0.72),
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    habit.emoji,
                    style: const TextStyle(fontSize: 24),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        habit.name,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: completed
                              ? colors.onSuccessContainer
                              : scheme.onSurface,
                          decoration:
                              completed ? TextDecoration.lineThrough : null,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: completed
                              ? colors.onSuccessContainer
                              : scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Checkbox(
                  value: completed,
                  onChanged: (_) {
                    HapticFeedback.lightImpact();
                    store.toggleToday(habit);
                  },
                  activeColor: colors.success,
                  checkColor: colors.onSuccess,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
