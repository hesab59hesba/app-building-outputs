import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme/habit_palette.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_badge.dart';

class HabitsScreen extends StatelessWidget {
  final HabitStore store;
  final VoidCallback onAddHabit;
  final ValueChanged<Habit> onEditHabit;

  const HabitsScreen({
    super.key,
    required this.store,
    required this.onAddHabit,
    required this.onEditHabit,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final scheme = Theme.of(context).colorScheme;
        final text = Theme.of(context).textTheme;
        final habits = store.habits;

        return CustomScrollView(
          slivers: [
            SliverAppBar.large(
              title: const Text('Habits'),
              backgroundColor: scheme.surface,
              surfaceTintColor: Colors.transparent,
              scrolledUnderElevation: 0,
              automaticallyImplyLeading: false,
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Small actions, repeated daily. Tap a habit to change its name, icon, or time of day.',
                      style: text.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 20),
                    if (habits.isEmpty)
                      EmptyHabitState(
                        icon: Icons.checklist_rounded,
                        title: 'No habits yet',
                        message:
                            'Add a routine you want to repeat every day. You can rename or restyle it anytime.',
                        actionLabel: 'Add habit',
                        onAction: onAddHabit,
                      )
                    else ...[
                      for (final part in DayPart.values)
                        if (store.habitsFor(part).isNotEmpty) ...[
                          _DayPartHeader(part: part),
                          const SizedBox(height: 10),
                          for (final habit in store.habitsFor(part))
                            Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: _HabitManageCard(
                                habit: habit,
                                store: store,
                                onEdit: () => onEditHabit(habit),
                              ),
                            ),
                          const SizedBox(height: 12),
                        ],
                      const SizedBox(height: 4),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: onAddHabit,
                          icon: const Icon(Icons.add_rounded),
                          label: const Text('New habit'),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _DayPartHeader extends StatelessWidget {
  final DayPart part;

  const _DayPartHeader({required this.part});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Row(
      children: [
        Icon(part.icon, size: 18, color: scheme.onSurfaceVariant),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            part.label,
            style: text.titleSmall?.copyWith(
              color: scheme.onSurfaceVariant,
              letterSpacing: 0.4,
            ),
          ),
        ),
      ],
    );
  }
}

class _HabitManageCard extends StatelessWidget {
  final Habit habit;
  final HabitStore store;
  final VoidCallback onEdit;

  const _HabitManageCard({
    required this.habit,
    required this.store,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final accent = HabitPalette.accentFor(context, habit.colorIndex);
    final streak = store.streakFor(habit);
    final weekDone = store.weekCompletionsFor(habit);
    final days = store.lastSevenDays;

    return Material(
      color: scheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onEdit,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  HabitBadge(
                    icon: habit.icon,
                    colorIndex: habit.colorIndex,
                    size: 48,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          habit.title,
                          style: text.titleMedium?.copyWith(
                            color: scheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: accent.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    streak > 0
                                        ? Icons.local_fire_department_rounded
                                        : Icons.local_fire_department_outlined,
                                    size: 15,
                                    color: streak > 0
                                        ? accent
                                        : scheme.onSurfaceVariant,
                                  ),
                                  const SizedBox(width: 4),
                                  Flexible(
                                    child: Text(
                                      streak > 0
                                          ? '$streak-day streak'
                                          : 'No streak yet',
                                      style: text.labelMedium?.copyWith(
                                        color: scheme.onSurface,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              '$weekDone of 7 this week',
                              style: text.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 2),
                  IconButton(
                    tooltip: 'Edit ${habit.title}',
                    onPressed: onEdit,
                    icon: Icon(
                      Icons.edit_outlined,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    'Last 7 days',
                    style: text.labelSmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  Semantics(
                    label: 'Completed $weekDone of the last 7 days',
                    child: ExcludeSemantics(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          for (var i = 0; i < days.length; i++)
                            Padding(
                              padding: EdgeInsets.only(
                                right: i == days.length - 1 ? 0 : 4,
                              ),
                              child: _DayDot(
                                completed: habit.isCompletedOn(days[i]),
                                isToday: i == days.length - 1,
                                accent: accent,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DayDot extends StatelessWidget {
  final bool completed;
  final bool isToday;
  final Color accent;

  const _DayDot({
    required this.completed,
    required this.isToday,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: 20,
      height: 20,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: isToday ? scheme.onSurfaceVariant : Colors.transparent,
          width: 1.5,
        ),
      ),
      child: Container(
        width: 12,
        height: 12,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: completed ? accent : scheme.surfaceContainerHighest,
          border: Border.all(
            color: completed ? accent : scheme.outlineVariant,
            width: 1.2,
          ),
        ),
      ),
    );
  }
}
