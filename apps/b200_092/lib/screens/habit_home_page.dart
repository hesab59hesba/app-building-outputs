import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../widgets/add_habit_dialog.dart';

class HabitHomePage extends StatelessWidget {
  const HabitHomePage({super.key, required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (BuildContext context, Widget? child) {
        final List<Habit> habits = store.habits;
        final int done = store.completedCount;
        final int total = store.totalCount;
        return Scaffold(
          appBar: AppBar(
            title: const Text('Bound b200_092'),
            actions: <Widget>[
              IconButton(
                tooltip: "Reset today's checklist",
                onPressed: () => _resetToday(context),
                icon: const Icon(Icons.restart_alt),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _showAddHabit(context),
            icon: const Icon(Icons.add),
            label: const Text('New habit'),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 104),
            children: <Widget>[
              _TodayCard(
                done: done,
                total: total,
                progress: store.progress,
                allDone: store.allDone,
                dateLabel: _formatDate(DateTime.now()),
              ),
              const SizedBox(height: 20),
              if (habits.isEmpty)
                const _EmptyState()
              else ...<Widget>[
                for (final Habit habit in habits)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _HabitCard(
                      habit: habit,
                      done: store.isDoneToday(habit),
                      streak: store.streakFor(habit),
                      onToggle: () => store.toggle(habit),
                      onDelete: () => store.removeHabit(habit.id),
                    ),
                  ),
                const SizedBox(height: 6),
                Center(
                  child: Text(
                    'Swipe a habit left to delete it.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  void _resetToday(BuildContext context) {
    final messenger = ScaffoldMessenger.of(context);
    store.clearToday();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text("Today's checklist has been reset.")),
      );
  }

  Future<void> _showAddHabit(BuildContext context) {
    return showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) => AddHabitDialog(
        onAdd: (String name, String emoji) =>
            store.addHabit(name: name, emoji: emoji),
      ),
    );
  }
}

class _TodayCard extends StatelessWidget {
  const _TodayCard({
    required this.done,
    required this.total,
    required this.progress,
    required this.allDone,
    required this.dateLabel,
  });

  final int done;
  final int total;
  final double progress;
  final bool allDone;
  final String dateLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Card(
      color: colors.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Today',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: colors.onPrimaryContainer,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        dateLabel,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colors.onPrimaryContainer.withValues(
                            alpha: 0.75,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  width: 60,
                  height: 60,
                  child: Stack(
                    alignment: Alignment.center,
                    children: <Widget>[
                      CircularProgressIndicator(
                        value: progress,
                        strokeWidth: 7,
                        backgroundColor:
                            colors.onPrimaryContainer.withValues(alpha: 0.15),
                        valueColor: AlwaysStoppedAnimation<Color>(
                          colors.onPrimaryContainer,
                        ),
                      ),
                      Text(
                        '${(progress * 100).round()}%',
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: colors.onPrimaryContainer,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 8,
                backgroundColor:
                    colors.onPrimaryContainer.withValues(alpha: 0.12),
                valueColor: AlwaysStoppedAnimation<Color>(
                  colors.onPrimaryContainer,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: <Widget>[
                Text(
                  total == 0 ? 'No habits yet' : '$done of $total complete',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onPrimaryContainer,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                if (total > 0)
                  Text(
                    allDone ? 'All done!' : '${total - done} to go',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.onPrimaryContainer.withValues(alpha: 0.75),
                    ),
                  ),
              ],
            ),
            if (allDone) ...<Widget>[
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: colors.onPrimaryContainer.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: <Widget>[
                    const Text('\u{1F389}', style: TextStyle(fontSize: 20)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Every habit is checked off — great work!',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onPrimaryContainer,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _HabitCard extends StatelessWidget {
  const _HabitCard({
    required this.habit,
    required this.done,
    required this.streak,
    required this.onToggle,
    required this.onDelete,
  });

  final Habit habit;
  final bool done;
  final int streak;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final String streakLabel =
        streak == 0 ? 'Start a streak today' : '\u{1F525} $streak-day streak';
    return Dismissible(
      key: ValueKey<int>(habit.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        decoration: BoxDecoration(
          color: colors.errorContainer,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Icon(Icons.delete_outline, color: colors.onErrorContainer),
      ),
      child: Card(
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        child: CheckboxListTile(
          value: done,
          onChanged: (_) => onToggle(),
          controlAffinity: ListTileControlAffinity.leading,
          secondary: Text(
            habit.emoji,
            style: const TextStyle(fontSize: 26),
          ),
          title: Text(
            habit.name,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
              decoration: done ? TextDecoration.lineThrough : null,
              color: done ? colors.onSurfaceVariant : colors.onSurface,
            ),
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              streakLabel,
              style: theme.textTheme.bodySmall?.copyWith(
                color: streak > 0
                    ? colors.primary
                    : colors.onSurfaceVariant,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 16),
      child: Column(
        children: <Widget>[
          Icon(Icons.event_available, size: 64, color: colors.primary),
          const SizedBox(height: 16),
          Text(
            'No habits yet',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Tap "New habit" to build your daily checklist.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

String _formatDate(DateTime date) {
  const List<String> weekdays = <String>[
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];
  const List<String> months = <String>[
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
  return '${weekdays[date.weekday - 1]}, ${months[date.month - 1]} ${date.day}';
}
