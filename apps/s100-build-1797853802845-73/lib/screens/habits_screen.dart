import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../widgets/common.dart';
import '../widgets/habit_editor_sheet.dart';

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({
    super.key,
    required this.store,
  });

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final List<Habit> habits = store.habits;

    return Scaffold(
      body: CustomScrollView(
        slivers: <Widget>[
          const SliverAppBar.large(
            pinned: true,
            title: Text('Habits'),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
            sliver: SliverList(
              delegate: SliverChildListDelegate(<Widget>[
                Text(
                  'Choose a routine that fits your real days, not a perfect week.',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: scheme.onSurfaceVariant,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 20),
                if (habits.isEmpty)
                  EmptyState(
                    icon: Icons.add_task_rounded,
                    title: 'No habits yet',
                    message:
                        'Start with something small, specific and repeatable.',
                    action: FilledButton.icon(
                      onPressed: () => showHabitEditor(context, store),
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Create a habit'),
                    ),
                  )
                else ...<Widget>[
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () => showHabitEditor(context, store),
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('New habit'),
                    ),
                  ),
                  const SizedBox(height: 28),
                  SectionHeader(
                    title: 'Your habits',
                    trailing: '${habits.length}',
                  ),
                  const SizedBox(height: 12),
                  ...habits.map(
                    (Habit habit) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _HabitListCard(
                        habit: habit,
                        today: store.today,
                        onTap: () =>
                            showHabitEditor(context, store, habit: habit),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Tap a habit to edit its name, icon, color or schedule.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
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

class _HabitListCard extends StatelessWidget {
  const _HabitListCard({
    required this.habit,
    required this.today,
    required this.onTap,
  });

  final Habit habit;
  final DateTime today;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final int completed = habit.completedInLastDays(today, 7);
    final int scheduled = habit.scheduledInLastDays(today, 7);
    final double progress = scheduled == 0 ? 0 : completed / scheduled;

    return SurfaceCard(
      onTap: onTap,
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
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
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        habit.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(
                      Icons.chevron_right_rounded,
                      color: scheme.onSurfaceVariant,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${habit.schedule.label}  •  $completed of $scheduled this week',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 5,
                    backgroundColor: scheme.surfaceContainerHighest,
                    valueColor: AlwaysStoppedAnimation<Color>(habit.color),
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
