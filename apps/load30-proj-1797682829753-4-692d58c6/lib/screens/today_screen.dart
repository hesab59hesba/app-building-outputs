import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/habit_editor_sheet.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key, required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (BuildContext context, Widget? _) {
        final List<Habit> habits = store.habits;
        final int total = habits.length;
        final int done = store.completedOn(store.today);

        return CustomScrollView(
          slivers: <Widget>[
            const SliverAppBar.large(title: Text('Today')),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
              sliver: SliverList.list(
                children: <Widget>[
                  if (total == 0)
                    EmptyState(
                      icon: Icons.checklist_rounded,
                      title: 'Your checklist is clear',
                      message: 'Start with one small habit you can repeat each day. It will show up here every morning.',
                      actionLabel: 'New habit',
                      onAction: () => showHabitEditor(context, store),
                    )
                  else ...<Widget>[
                    _DailySummary(
                      date: store.today,
                      done: done,
                      total: total,
                      progress: done / total,
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () => showHabitEditor(context, store),
                        icon: const Icon(Icons.add_rounded),
                        label: const Text('New habit'),
                      ),
                    ),
                    const SizedBox(height: 24),
                    SectionHeader(
                      title: 'Daily checklist',
                      trailing: '$done of $total done',
                    ),
                    const SizedBox(height: 12),
                    for (final Habit habit in habits) ...<Widget>[
                      _HabitCheckTile(store: store, habit: habit),
                      const SizedBox(height: 12),
                    ],
                    const SizedBox(height: 4),
                    Text(
                      'Tap a habit to check it off. Missed a day? Your streak simply starts again.',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _DailySummary extends StatelessWidget {
  const _DailySummary({
    required this.date,
    required this.done,
    required this.total,
    required this.progress,
  });

  final DateTime date;
  final int done;
  final int total;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool complete = total > 0 && done == total;
    final Color ringColor = complete ? scheme.success : scheme.primary;

    final String message;
    if (complete) {
      message = 'All done for today. Lovely work.';
    } else if (done == 0) {
      message = 'A fresh start. Pick one small win for today.';
    } else {
      final int remaining = total - done;
      message = remaining == 1
          ? 'One habit left to close out the day.'
          : '$remaining habits left to close out the day.';
    }

    return Card(
      color: scheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              formatFullDate(date).toUpperCase(),
              style: theme.textTheme.labelMedium?.copyWith(
                color: scheme.onSurfaceVariant,
                letterSpacing: 0.8,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    '$done of $total habits done',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                      height: 1.2,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                _ProgressRing(value: progress, color: ringColor),
              ],
            ),
            const SizedBox(height: 16),
            AnimatedContainer(
              duration: const Duration(milliseconds: 240),
              curve: Curves.easeOut,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: complete ? scheme.successContainer : scheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: <Widget>[
                  Icon(
                    complete ? Icons.verified_rounded : Icons.tips_and_updates_outlined,
                    size: 20,
                    color: complete ? scheme.onSuccessContainer : scheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      message,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: complete ? scheme.onSuccessContainer : scheme.onSurfaceVariant,
                        fontWeight: complete ? FontWeight.w600 : FontWeight.w500,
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

class _ProgressRing extends StatelessWidget {
  const _ProgressRing({required this.value, required this.color});

  final double value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Semantics(
      label: 'Daily progress',
      value: '${(value * 100).round()} percent',
      child: ExcludeSemantics(
        child: SizedBox(
          width: 76,
          height: 76,
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: value.clamp(0.0, 1.0).toDouble()),
            duration: const Duration(milliseconds: 520),
            curve: Curves.easeOutCubic,
            builder: (BuildContext context, double animated, Widget? _) {
              return Stack(
                alignment: Alignment.center,
                children: <Widget>[
                  SizedBox.expand(
                    child: CircularProgressIndicator(
                      value: animated,
                      strokeWidth: 8,
                      strokeCap: StrokeCap.round,
                      backgroundColor: scheme.surfaceContainerHighest,
                      color: color,
                    ),
                  ),
                  Text(
                    '${(animated * 100).round()}%',
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: scheme.onSurface,
                    ),
                  ),
                ],
              );
            },
          ),
        ),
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
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool done = store.isDoneToday(habit);
    final int streak = store.streakFor(habit);

    return Semantics(
      button: true,
      label: '${habit.name}. ${done ? 'Done today' : 'Not done today'}.',
      hint: done ? 'Double tap to mark as not done' : 'Double tap to check off',
      child: ExcludeSemantics(
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
          clipBehavior: Clip.antiAlias,
          decoration: ShapeDecoration(
            color: done ? scheme.surfaceContainerHigh : scheme.surfaceContainerLow,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(
                color: done
                    ? scheme.primary.withValues(alpha: 0.35)
                    : Colors.transparent,
                width: 1,
              ),
            ),
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: () {
                if (done) {
                  HapticFeedback.selectionClick();
                } else {
                  HapticFeedback.lightImpact();
                }
                store.toggleToday(habit);
              },
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 76),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    children: <Widget>[
                      HabitGlyph(icon: habit.icon, color: habit.color, size: 48),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Text(
                              habit.name,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            if (habit.cue.isNotEmpty) ...<Widget>[
                              const SizedBox(height: 2),
                              Text(
                                habit.cue,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                            const SizedBox(height: 4),
                            Row(
                              children: <Widget>[
                                Icon(
                                  Icons.local_fire_department_rounded,
                                  size: 16,
                                  color: streak > 0
                                      ? habitAccent(context, habit.color)
                                      : scheme.onSurfaceVariant,
                                ),
                                const SizedBox(width: 4),
                                Flexible(
                                  child: Text(
                                    streak > 0
                                        ? '$streak day streak'
                                        : 'Check in to start a streak',
                                    style: theme.textTheme.labelMedium?.copyWith(
                                      color: scheme.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      _CheckCircle(done: done),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CheckCircle extends StatelessWidget {
  const _CheckCircle({required this.done});

  final bool done;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutBack,
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: done ? scheme.primary : Colors.transparent,
        border: Border.all(
          color: done ? scheme.primary : scheme.outline,
          width: 2,
        ),
      ),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 180),
        transitionBuilder: (Widget child, Animation<double> animation) {
          return ScaleTransition(scale: animation, child: child);
        },
        child: done
            ? Icon(
                Icons.check_rounded,
                key: const ValueKey<String>('done'),
                size: 22,
                color: scheme.onPrimary,
              )
            : const SizedBox(key: ValueKey<String>('todo')),
      ),
    );
  }
}
