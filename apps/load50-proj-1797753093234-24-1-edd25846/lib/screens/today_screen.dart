import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/habit_tracker.dart';
import '../theme/app_theme.dart';
import '../utils/dates.dart';
import '../widgets/app_widgets.dart';
import '../widgets/habit_checklist_tile.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({
    super.key,
    required this.tracker,
    required this.onAddHabit,
  });

  final HabitTracker tracker;
  final VoidCallback onAddHabit;

  @override
  Widget build(BuildContext context) {
    final today = dateOnly(DateTime.now());
    final scheduled = tracker.habitsForDay(today);
    final total = scheduled.length;
    final completed = tracker.completedCount(today);
    final allDone = total > 0 && completed == total;
    final rate = total == 0 ? 0.0 : completed / total;
    final hasAnyHabits = tracker.habits.isNotEmpty;

    return CustomScrollView(
      key: const PageStorageKey<String>('today-scroll'),
      slivers: <Widget>[
        const SliverAppBar.large(title: Text('Load 24-1')),
        SliverToBoxAdapter(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    _DateHeading(date: today),
                    const SizedBox(height: 20),
                    if (total == 0)
                      CalmEmptyState(
                        icon: hasAnyHabits
                            ? Icons.wb_sunny_outlined
                            : Icons.checklist_rounded,
                        title: hasAnyHabits
                            ? 'A quiet day'
                            : 'Start your first habit',
                        message: hasAnyHabits
                            ? 'Nothing is scheduled for today. Add a habit or enjoy the pause.'
                            : 'Pick one small thing to do each day. You can add more later.',
                        actionLabel: 'Add a habit',
                        actionIcon: Icons.add_rounded,
                        onAction: onAddHabit,
                      )
                    else ...<Widget>[
                      _TodaySummaryCard(
                        completed: completed,
                        total: total,
                        rate: rate,
                        allDone: allDone,
                      ),
                      const SizedBox(height: 16),
                      FilledButton.icon(
                        onPressed: onAddHabit,
                        icon: const Icon(Icons.add_rounded),
                        label: const Text('New habit'),
                      ),
                      const SizedBox(height: 24),
                      SectionHeader(
                        title: "Today's checklist",
                        trailing: allDone ? 'All done' : '${total - completed} left',
                      ),
                      const SizedBox(height: 12),
                      for (var index = 0; index < scheduled.length; index++) ...<Widget>[
                        HabitChecklistTile(
                          key: ValueKey<String>(scheduled[index].id),
                          habit: scheduled[index],
                          completed: tracker.isCompletedOn(
                            scheduled[index].id,
                            today,
                          ),
                          streak: tracker.currentStreak(
                            scheduled[index],
                            asOf: today,
                          ),
                          onToggle: () {
                            final wasDone = tracker.isCompletedOn(
                              scheduled[index].id,
                              today,
                            );
                            if (wasDone) {
                              HapticFeedback.selectionClick();
                            } else {
                              HapticFeedback.mediumImpact();
                            }
                            tracker.toggleCompletion(
                              scheduled[index].id,
                              today,
                            );
                          },
                        ),
                        if (index != scheduled.length - 1)
                          const SizedBox(height: 12),
                      ],
                      if (allDone) ...<Widget>[
                        const SizedBox(height: 16),
                        const _AllDoneCard(),
                      ],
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

class _DateHeading extends StatelessWidget {
  const _DateHeading({required this.date});

  final DateTime date;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          'TODAY',
          style: theme.textTheme.labelMedium?.copyWith(
            color: scheme.primary,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          formatFullDate(date),
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800,
            height: 1.15,
          ),
        ),
      ],
    );
  }
}

class _TodaySummaryCard extends StatelessWidget {
  const _TodaySummaryCard({
    required this.completed,
    required this.total,
    required this.rate,
    required this.allDone,
  });

  final int completed;
  final int total;
  final double rate;
  final bool allDone;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantic = theme.semanticColors;
    final cardColor =
        allDone ? semantic.successContainer : scheme.primaryContainer;
    final onCard =
        allDone ? semantic.onSuccessContainer : scheme.onPrimaryContainer;
    final progressColor = allDone ? semantic.success : scheme.primary;
    final remaining = total - completed;

    final String title;
    final String message;
    if (allDone) {
      title = 'All done for today';
      message = 'That is the whole list. Let it settle.';
    } else if (completed == 0) {
      title = '0 of $total complete';
      message = 'Start with the easiest one.';
    } else if (remaining == 1) {
      title = '$completed of $total complete';
      message = 'One small step left.';
    } else {
      title = '$completed of $total complete';
      message = '$remaining small steps left.';
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOutCubic,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: <Widget>[
          Semantics(
            label: 'Daily progress',
            value: '$completed of $total habits complete',
            child: ExcludeSemantics(
              child: SizedBox(
                width: 84,
                height: 84,
                child: Stack(
                  alignment: Alignment.center,
                  children: <Widget>[
                    TweenAnimationBuilder<double>(
                      tween: Tween<double>(end: rate),
                      duration: const Duration(milliseconds: 350),
                      curve: Curves.easeOutCubic,
                      builder: (context, value, child) {
                        return SizedBox(
                          width: 84,
                          height: 84,
                          child: CircularProgressIndicator(
                            value: value,
                            strokeWidth: 8,
                            strokeCap: StrokeCap.round,
                            backgroundColor: onCard.withValues(alpha: 0.16),
                            color: progressColor,
                          ),
                        );
                      },
                    ),
                    Text(
                      '${(rate * 100).round()}%',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: onCard,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: onCard,
                    fontWeight: FontWeight.w800,
                    height: 1.15,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  message,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: onCard,
                    height: 1.35,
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

class _AllDoneCard extends StatelessWidget {
  const _AllDoneCard();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = theme.semanticColors;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: semantic.successContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: semantic.success,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.auto_awesome_rounded,
              color: semantic.onSuccess,
              size: 26,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'All done for today',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: semantic.onSuccessContainer,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Come back tomorrow to keep the rhythm going.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: semantic.onSuccessContainer,
                    height: 1.35,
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
