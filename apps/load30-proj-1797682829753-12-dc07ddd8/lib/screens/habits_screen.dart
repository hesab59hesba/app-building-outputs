import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../utils/formatters.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_editor_sheet.dart';
import '../widgets/habit_visuals.dart';

/// Manage every routine: review its schedule, edit it, or add a new one.
class HabitsScreen extends StatelessWidget {
  const HabitsScreen({super.key, required this.store});

  final HabitStore store;

  Future<void> _openEditor(BuildContext context, [Habit? habit]) {
    return showHabitEditor(context, store: store, habit: habit);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (BuildContext context, Widget? child) {
        final ThemeData theme = Theme.of(context);
        final ColorScheme scheme = theme.colorScheme;
        final List<Habit> habits = store.habits;
        final DateTime today = store.today;

        return CustomScrollView(
          key: const PageStorageKey<String>('habits-scroll'),
          primary: false,
          slivers: <Widget>[
            const SliverAppBar.large(
              pinned: true,
              title: Text('Habits'),
            ),
            if (habits.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: EmptyState(
                  icon: Icons.track_changes_rounded,
                  title: 'No habits yet',
                  message:
                      'Add a small routine you can repeat through the week. You can change the days, icon, and color anytime.',
                  actionLabel: 'Add your first habit',
                  onAction: () => _openEditor(context),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                sliver: SliverList.list(
                  children: <Widget>[
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 12,
                      runSpacing: 8,
                      children: <Widget>[
                        Text('My routines', style: theme.textTheme.titleLarge),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: scheme.surfaceContainerHigh,
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Text(
                            '${habits.length} ${habits.length == 1 ? 'habit' : 'habits'}',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Shape your week one routine at a time. Tap any habit to change its details, days, or icon.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 24),
                    for (var index = 0;
                        index < habits.length;
                        index++) ...<Widget>[
                      if (index > 0) const SizedBox(height: 16),
                      _HabitRoutineCard(
                        key: ValueKey<String>('habit-card-${habits[index].id}'),
                        habit: habits[index],
                        scheduledToday: habits[index].isScheduledOn(today),
                        completedToday: habits[index].isCompletedOn(today),
                        streak: store.currentStreak(habits[index]),
                        onTap: () => _openEditor(context, habits[index]),
                      ),
                    ],
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        key: const Key('habits-new-habit-button'),
                        onPressed: () => _openEditor(context),
                        icon: const Icon(Icons.add_rounded),
                        label: const Text('New habit'),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}

class _HabitRoutineCard extends StatelessWidget {
  const _HabitRoutineCard({
    super.key,
    required this.habit,
    required this.scheduledToday,
    required this.completedToday,
    required this.streak,
    required this.onTap,
  });

  final Habit habit;
  final bool scheduledToday;
  final bool completedToday;
  final int streak;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final Brightness brightness = theme.brightness;
    final String schedule = scheduleLabel(habit.days);

    final String? todayText = !scheduledToday
        ? null
        : completedToday
            ? 'Done today'
            : 'Due today';
    final String semanticsLabel = <String>[
      'Edit ${habit.name}',
      'Repeats $schedule',
      if (todayText != null) todayText,
      if (streak > 0) '${streakCountLabel(streak)} streak',
    ].join('. ');

    return Semantics(
      button: true,
      label: semanticsLabel,
      onTap: onTap,
      child: ExcludeSemantics(
        child: Card(
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: <Widget>[
                  HabitIconBadge(icon: habit.icon, color: habit.color),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(habit.name, style: theme.textTheme.titleMedium),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 12,
                          runSpacing: 6,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: <Widget>[
                            _MetaItem(
                              icon: Icons.repeat_rounded,
                              label: schedule,
                            ),
                            if (todayText != null)
                              _MetaItem(
                                icon: completedToday
                                    ? Icons.check_circle_rounded
                                    : Icons.today_rounded,
                                label: todayText,
                                color: scheme.primary,
                                emphasized: true,
                              ),
                            if (streak > 0)
                              _MetaItem(
                                icon: Icons.local_fire_department_rounded,
                                label: '${streakCountLabel(streak)} streak',
                                iconColor: flameColor(brightness),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    width: 40,
                    height: 40,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color:
                          scheme.surfaceContainerHighest.withValues(alpha: 0.6),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.edit_outlined,
                      size: 20,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MetaItem extends StatelessWidget {
  const _MetaItem({
    required this.icon,
    required this.label,
    this.color,
    this.iconColor,
    this.emphasized = false,
  });

  final IconData icon;
  final String label;
  final Color? color;
  final Color? iconColor;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final Color textColor = color ?? scheme.onSurfaceVariant;
    final Color leadingColor = iconColor ?? textColor;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(icon, size: 16, color: leadingColor),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: textColor,
              fontWeight: emphasized ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}
