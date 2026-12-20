import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/habit_store.dart';
import '../widgets/add_habit_sheet.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_tile.dart';
import '../widgets/progress_card.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key, required this.store});

  final HabitStore store;

  static const List<String> _weekdays = <String>[
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  static const List<String> _months = <String>[
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final now = DateTime.now();
        final habits = store.habits;
        final completed = habits.where((habit) => habit.isDoneOn(now)).length;
        final total = habits.length;

        return Scaffold(
          body: CustomScrollView(
            slivers: <Widget>[
              const SliverAppBar.large(title: Text('Today')),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                sliver: SliverList.list(
                  children: <Widget>[
                    Text(
                      _greeting(now),
                      style: textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${_weekdays[now.weekday - 1]}, '
                      '${_months[now.month - 1]} ${now.day}',
                      style: textTheme.titleMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TodayProgressCard(completed: completed, total: total),
                    const SizedBox(height: 24),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            'Daily checklist',
                            style: textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        if (total > 0)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: scheme.surfaceContainerHigh,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              '$completed of $total',
                              style: textTheme.labelLarge?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (habits.isEmpty)
                      EmptyState(
                        icon: Icons.checklist_rounded,
                        title: 'A fresh start',
                        message: 'Add a habit you want to repeat each day. '
                            'It will show up here as a simple checklist.',
                        actionLabel: 'Add your first habit',
                        onAction: () => showAddHabitSheet(context, store),
                      )
                    else ...<Widget>[
                      for (final habit in habits)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: HabitTile(
                            habit: habit,
                            onToggle: () {
                              HapticFeedback.lightImpact();
                              store.toggle(habit, now);
                            },
                          ),
                        ),
                      const SizedBox(height: 12),
                      FilledButton.icon(
                        onPressed: () => showAddHabitSheet(context, store),
                        icon: const Icon(Icons.add_rounded),
                        label: const Text('Add habit'),
                      ),
                    ],
                    const SizedBox(height: 24),
                    Text(
                      'Small steps, repeated daily, add up.',
                      textAlign: TextAlign.center,
                      style: textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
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

  String _greeting(DateTime time) {
    if (time.hour < 12) {
      return 'Good morning';
    }
    if (time.hour < 17) {
      return 'Good afternoon';
    }
    return 'Good evening';
  }
}
