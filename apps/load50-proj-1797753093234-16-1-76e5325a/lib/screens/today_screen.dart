import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_scope.dart';
import '../widgets/add_habit_sheet.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_tile.dart';
import '../widgets/progress_card.dart';
import '../widgets/week_strip.dart';

class TodayScreen extends StatefulWidget {
  const TodayScreen({super.key});

  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen> {
  DateTime _selected = dateOnly(DateTime.now());

  @override
  Widget build(BuildContext context) {
    final store = HabitScope.of(context);
    final habits = store.habits;
    final today = dateOnly(DateTime.now());
    final isToday = isSameDay(_selected, today);
    final done = store.doneCount(_selected);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final localizations = MaterialLocalizations.of(context);

    final children = <Widget>[
      WeekStrip(
        habits: habits,
        selectedDay: _selected,
        today: today,
        onSelect: (day) => setState(() => _selected = day),
      ),
      const SizedBox(height: 16),
      Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Text(
              localizations.formatFullDate(_selected),
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          if (!isToday)
            TextButton(
              onPressed: () => setState(() => _selected = today),
              child: const Text('Back to today'),
            ),
        ],
      ),
      const SizedBox(height: 12),
      DayProgressCard(done: done, total: habits.length),
      const SizedBox(height: 24),
      if (habits.isEmpty)
        EmptyState(
          icon: Icons.checklist_rounded,
          title: 'Your checklist is empty',
          message: 'Add your first habit and start building a daily streak.',
          action: FilledButton.icon(
            onPressed: () => showHabitSheet(context),
            icon: const Icon(Icons.add),
            label: const Text('Add a habit'),
          ),
        )
      else ...[
        Text(
          'Checklist',
          style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 12),
        for (final habit in habits)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: HabitTile(
              habit: habit,
              day: _selected,
              onToggle: () {
                HapticFeedback.selectionClick();
                store.toggleHabit(habit, _selected);
              },
            ),
          ),
        const SizedBox(height: 4),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: () => showHabitSheet(context),
            icon: const Icon(Icons.add),
            label: const Text('New habit'),
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              backgroundColor: scheme.primary,
              foregroundColor: scheme.onPrimary,
            ),
          ),
        ),
      ],
    ];

    return CustomScrollView(
      slivers: [
        SliverAppBar.large(
          title: Text(isToday ? 'Today' : 'Checklist'),
          backgroundColor: scheme.surface,
          surfaceTintColor: Colors.transparent,
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
          sliver: SliverList.list(children: children),
        ),
      ],
    );
  }
}
