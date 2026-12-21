import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../util/date_utils.dart';
import '../widgets/common.dart';
import '../widgets/habit_editor_sheet.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({
    super.key,
    required this.store,
  });

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final List<Habit> scheduled = store.todayHabits;
    final int completed = store.completedToday;
    final bool hasHabits = store.habits.isNotEmpty;

    return Scaffold(
      body: CustomScrollView(
        slivers: <Widget>[
          const SliverAppBar.large(
            pinned: true,
            title: Text('Today'),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
            sliver: SliverList(
              delegate: SliverChildListDelegate(<Widget>[
                _TodayProgressCard(
                  store: store,
                  scheduled: scheduled,
                  completed: completed,
                ),
                const SizedBox(height: 16),
                if (!hasHabits)
                  EmptyState(
                    icon: Icons.checklist_rounded,
                    title: 'A fresh start',
                    message:
                        'Add one small habit and give your day a gentle shape.',
                    action: FilledButton.icon(
                      onPressed: () => showHabitEditor(context, store),
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Create your first habit'),
                    ),
                  )
                else ...<Widget>[
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () => showHabitEditor(context, store),
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Add a habit'),
                    ),
                  ),
                  const SizedBox(height: 28),
                  SectionHeader(
                    title: 'Daily checklist',
                    trailing: scheduled.isEmpty
                        ? null
                        : '$completed/${scheduled.length}',
                  ),
                  const SizedBox(height: 12),
                  if (scheduled.isEmpty)
                    const _RestDayCard()
                  else
                    ...scheduled.map(
                      (Habit habit) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _HabitChecklistTile(
                          habit: habit,
                          today: store.today,
                          completed: habit.isCompletedOn(store.today),
                          onToggle: () {
                            HapticFeedback.lightImpact();
                            store.toggleHabit(habit);
                          },
                          onEdit: () =>
                              showHabitEditor(context, store, habit: habit),
                        ),
                      ),
                    ),
                ],
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _TodayProgressCard extends StatelessWidget {
  const _TodayProgressCard({
    required this.store,
    required this.scheduled,
    required this.completed,
  });

  final HabitStore store;
  final List<Habit> scheduled;
  final int completed;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final int total = scheduled.length;
    final int remaining = total - completed;
    final double progress = total == 0 ? 0 : completed / total;
    final bool allDone = total > 0 && completed == total;

    final String message;
    if (total == 0) {
      message = 'Nothing is scheduled today. Add a habit or enjoy the pause.';
    } else if (allDone) {
      message = 'Everything is checked off. Let the day settle.';
    } else if (completed == 0) {
      message = 'One small check is all it takes to begin.';
    } else {
      message = '$remaining left. Keep the rhythm gentle.';
    }

    return Semantics(
      container: true,
      label: total == 0
          ? 'No habits scheduled today'
          : '$completed of $total habits complete today',
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: scheme.primaryContainer,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Wrap(
              spacing: 12,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: <Widget>[
                Text(
                  fullDateLabel(store.today),
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: scheme.onPrimaryContainer,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (store.bestStreak > 0) _StreakPill(days: store.bestStreak),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              total == 0
                  ? 'A quiet day'
                  : allDone
                      ? 'All done for today'
                      : '$completed of $total complete',
              style: theme.textTheme.headlineSmall?.copyWith(
                color: scheme.onPrimaryContainer,
                fontWeight: FontWeight.w800,
                height: 1.15,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              message,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onPrimaryContainer.withValues(alpha: 0.82),
                height: 1.4,
              ),
            ),
            if (total > 0) ...<Widget>[
              const SizedBox(height: 18),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 10,
                  backgroundColor:
                      scheme.onPrimaryContainer.withValues(alpha: 0.16),
                  valueColor: AlwaysStoppedAnimation<Color>(
                    scheme.onPrimaryContainer,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 16,
                runSpacing: 8,
                children: <Widget>[
                  _ProgressFact(
                    icon: Icons.task_alt_rounded,
                    label: '$completed done',
                  ),
                  _ProgressFact(
                    icon: Icons.pending_actions_rounded,
                    label: '$remaining left',
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _StreakPill extends StatelessWidget {
  const _StreakPill({required this.days});

  final int days;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: scheme.onPrimaryContainer.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(
            Icons.local_fire_department_rounded,
            size: 16,
            color: scheme.onPrimaryContainer,
          ),
          const SizedBox(width: 4),
          Text(
            days == 1 ? 'Best 1 day' : 'Best $days days',
            style: theme.textTheme.labelSmall?.copyWith(
              color: scheme.onPrimaryContainer,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgressFact extends StatelessWidget {
  const _ProgressFact({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(icon, size: 17, color: scheme.onPrimaryContainer),
        const SizedBox(width: 6),
        Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            color: scheme.onPrimaryContainer,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _RestDayCard extends StatelessWidget {
  const _RestDayCard();

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return SurfaceCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          HabitIconBadge(
            icon: Icons.spa_rounded,
            color: scheme.primary,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Nothing scheduled today',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Your habits are set for other days. Add one for today or enjoy the pause.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                    height: 1.4,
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

class _HabitChecklistTile extends StatelessWidget {
  const _HabitChecklistTile({
    required this.habit,
    required this.today,
    required this.completed,
    required this.onToggle,
    required this.onEdit,
  });

  final Habit habit;
  final DateTime today;
  final bool completed;
  final VoidCallback onToggle;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final int streak = habit.currentStreak(today);
    final String streakLabel =
        streak == 0 ? 'Start today' : '$streak day${streak == 1 ? '' : 's'}';

    return SurfaceCard(
      color: completed ? scheme.surfaceContainerHigh : null,
      onTap: onEdit,
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
      child: Row(
        children: <Widget>[
          HabitIconBadge(
            icon: habit.icon,
            color: habit.color,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  habit.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color:
                        completed ? scheme.onSurfaceVariant : scheme.onSurface,
                    decoration: completed ? TextDecoration.lineThrough : null,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${habit.schedule.label}  •  $streakLabel',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 4),
          Semantics(
            checked: completed,
            label: '${habit.name} for today',
            child: IconButton(
              onPressed: onToggle,
              tooltip: completed
                  ? 'Mark ${habit.name} as not done'
                  : 'Mark ${habit.name} as done',
              style: IconButton.styleFrom(
                minimumSize: const Size(48, 48),
                backgroundColor:
                    completed ? scheme.primary : scheme.surfaceContainerHighest,
                foregroundColor:
                    completed ? scheme.onPrimary : scheme.onSurfaceVariant,
              ),
              icon: AnimatedSwitcher(
                duration: const Duration(milliseconds: 180),
                transitionBuilder: (Widget child, Animation<double> animation) {
                  return ScaleTransition(scale: animation, child: child);
                },
                child: Icon(
                  completed
                      ? Icons.check_rounded
                      : Icons.radio_button_unchecked_rounded,
                  key: ValueKey<bool>(completed),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
