import 'package:flutter/material.dart';

import '../state/habit_store.dart';
import '../utils/date_format.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_card.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({
    super.key,
    required this.store,
    required this.onAddHabit,
  });

  final HabitStore store;
  final VoidCallback onAddHabit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final habits = store.habits;
    final today = store.today;

    if (habits.isEmpty) {
      return EmptyState(
        icon: Icons.checklist_rounded,
        title: 'Your day starts here',
        message:
            'Add a habit and build a small daily checklist. One tap is all it takes.',
        actionLabel: 'Create your first habit',
        onAction: onAddHabit,
      );
    }

    final done = store.completedToday;
    final remaining = habits.length - done;
    final percent = (store.todayProgress * 100).round();

    final supporting = store.isPerfectDay
        ? 'Every habit is checked off. Enjoy the win.'
        : done == 0
            ? 'A fresh start. Pick one habit to begin.'
            : remaining == 1
                ? 'One habit left for a perfect day.'
                : '$remaining habits left for a perfect day.';

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        Card(
          margin: EdgeInsets.zero,
          elevation: 0,
          color: scheme.surfaceContainerHigh,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        store.isPerfectDay ? 'Perfect day' : 'Today',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: scheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        fullDateLabel(today),
                        style: theme.textTheme.titleLarge,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        '$done of ${habits.length} habits complete',
                        style: theme.textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        supporting,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Semantics(
                  label: '$done of ${habits.length} habits complete',
                  value: '$percent percent',
                  child: SizedBox(
                    width: 68,
                    height: 68,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          width: 68,
                          height: 68,
                          child: CircularProgressIndicator(
                            value: store.todayProgress,
                            strokeWidth: 8,
                            strokeCap: StrokeCap.round,
                            backgroundColor: scheme.surfaceContainerHighest,
                            color: scheme.primary,
                          ),
                        ),
                        Text(
                          '$percent%',
                          style: theme.textTheme.labelLarge,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(
              child: Text(
                'Daily checklist',
                style: theme.textTheme.titleMedium,
              ),
            ),
            Text(
              '$done/${habits.length} done',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        for (final habit in habits)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: HabitCard(habit: habit, store: store, today: today),
          ),
        const SizedBox(height: 8),
        FilledButton.icon(
          onPressed: onAddHabit,
          icon: const Icon(Icons.add),
          label: const Text('Add habit'),
        ),
      ],
    );
  }
}
