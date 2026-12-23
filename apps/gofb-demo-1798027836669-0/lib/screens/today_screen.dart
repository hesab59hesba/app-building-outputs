import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme.dart';
import '../widgets/habit_sheet.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key, required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final theme = Theme.of(context);
        final scheme = theme.colorScheme;
        final today = store.today;
        final scheduled = store.habitsFor(today);
        final done = scheduled.where((habit) => habit.isDoneOn(today)).length;
        final total = scheduled.length;
        final ratio = total == 0 ? 0.0 : done / total;

        return Scaffold(
          body: CustomScrollView(
            slivers: [
              const SliverAppBar.large(title: Text('Today')),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                sliver: SliverList.list(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Text(
                        formatLongDate(today),
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _DailyProgressCard(
                      done: done,
                      total: total,
                      ratio: ratio,
                    ),
                    const SizedBox(height: 24),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Daily checklist',
                                  style: theme.textTheme.titleLarge,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  total == 0
                                      ? 'No habits due today'
                                      : done == total
                                          ? 'All checked off'
                                          : '${total - done} left for today',
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (scheduled.isEmpty)
                      _EmptyChecklist(storeIsEmpty: store.isEmpty)
                    else
                      for (final habit in scheduled) ...[
                        _TodayHabitTile(store: store, habit: habit, day: today),
                        const SizedBox(height: 12),
                      ],
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () => showHabitSheet(context, store),
                        icon: const Icon(Icons.add_rounded),
                        label: Text(
                          scheduled.isEmpty && store.isEmpty
                              ? 'Create a habit'
                              : 'Add habit',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _DailyProgressCard extends StatelessWidget {
  const _DailyProgressCard({
    required this.done,
    required this.total,
    required this.ratio,
  });

  final int done;
  final int total;
  final double ratio;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final percent = (ratio * 100).round();

    final String headline;
    final String message;
    if (total == 0) {
      headline = 'A clear day';
      message = 'Add a habit to start your daily checklist.';
    } else if (done == total) {
      headline = 'All done for today';
      message = 'Every habit is checked off. See you tomorrow.';
    } else if (done == 0) {
      headline = 'Ready when you are';
      message = 'Check off your first habit to get the day moving.';
    } else {
      headline = 'Keep it going';
      message = 'Small steps add up. You are closer than you think.';
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Semantics(
            label: total == 0
                ? 'No habits scheduled today'
                : '$done of $total habits completed, $percent percent',
            child: SizedBox(
              width: 76,
              height: 76,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  TweenAnimationBuilder<double>(
                    tween: Tween<double>(begin: 0, end: ratio),
                    duration: const Duration(milliseconds: 450),
                    curve: Curves.easeOutCubic,
                    builder: (context, value, _) {
                      return SizedBox(
                        width: 76,
                        height: 76,
                        child: CircularProgressIndicator(
                          value: value,
                          strokeWidth: 8,
                          strokeCap: StrokeCap.round,
                          backgroundColor: scheme.surfaceContainerHighest,
                          valueColor:
                              AlwaysStoppedAnimation<Color>(scheme.primary),
                        ),
                      );
                    },
                  ),
                  Padding(
                    padding: const EdgeInsets.all(14),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        '$percent%',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: scheme.onSurface,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(headline, style: theme.textTheme.titleMedium),
                const SizedBox(height: 4),
                Text(
                  total == 0
                      ? 'Nothing scheduled for today'
                      : '$done of $total habits checked off',
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(color: scheme.onSurfaceVariant),
                ),
                const SizedBox(height: 6),
                Text(
                  message,
                  style: theme.textTheme.bodySmall
                      ?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TodayHabitTile extends StatelessWidget {
  const _TodayHabitTile({
    required this.store,
    required this.habit,
    required this.day,
  });

  final HabitStore store;
  final Habit habit;
  final DateTime day;

  void _toggle() {
    final nowDone = store.toggleDone(habit, day);
    if (nowDone) {
      HapticFeedback.mediumImpact();
    } else {
      HapticFeedback.selectionClick();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final done = habit.isDoneOn(day);
    final streak = store.streakFor(habit);
    final accent = habitAccent(habit.color, scheme);

    final String streakLabel;
    if (done) {
      streakLabel = streak <= 1 ? '1 day streak' : '$streak day streak';
    } else if (streak > 0) {
      streakLabel = '$streak day streak, check in to keep it';
    } else {
      streakLabel = 'Not checked off yet';
    }

    return Material(
      color: scheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: _toggle,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 4, 10),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: habitTint(habit.color, scheme),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  habit.emoji,
                  style: const TextStyle(fontSize: 24),
                  textScaler: TextScaler.noScaling,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      habit.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        decoration: done ? TextDecoration.lineThrough : null,
                        decorationColor: scheme.onSurfaceVariant,
                        color: done
                            ? scheme.onSurfaceVariant
                            : scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Icon(
                          done
                              ? Icons.local_fire_department_rounded
                              : Icons.radio_button_unchecked_rounded,
                          size: 16,
                          color: done ? accent : scheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            streakLabel,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Checkbox(
                value: done,
                onChanged: (_) => _toggle(),
                shape: const CircleBorder(),
                side: BorderSide(
                  color: done ? accent : scheme.outline,
                  width: 2,
                ),
                fillColor: WidgetStateProperty.resolveWith<Color?>((states) {
                  if (states.contains(WidgetState.selected)) {
                    return accent;
                  }
                  return Colors.transparent;
                }),
                checkColor: onHabitAccent(accent),
                materialTapTargetSize: MaterialTapTargetSize.padded,
                semanticLabel: done
                    ? '${habit.name} completed'
                    : 'Mark ${habit.name} complete',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyChecklist extends StatelessWidget {
  const _EmptyChecklist({required this.storeIsEmpty});

  final bool storeIsEmpty;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: scheme.secondaryContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.event_available_rounded,
              size: 32,
              color: scheme.onSecondaryContainer,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            storeIsEmpty ? 'Start your first habit' : 'A quiet day ahead',
            style: theme.textTheme.titleMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            storeIsEmpty
                ? 'Pick something small you can repeat every day. It will show up right here.'
                : 'None of your habits are scheduled today. Add one for today or enjoy the rest.',
            style: theme.textTheme.bodyMedium
                ?.copyWith(color: scheme.onSurfaceVariant),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
