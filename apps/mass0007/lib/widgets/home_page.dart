import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_tracker.dart';
import 'add_habit_dialog.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.tracker});

  final HabitTracker tracker;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  static const List<String> _weekdays = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  Future<bool> _confirmDelete(Habit habit) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete "${habit.name}"?'),
        content: const Text('This habit and its history will be removed.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    return confirmed ?? false;
  }

  void _onDismissed(Habit habit, int index) {
    widget.tracker.removeHabit(habit.id);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('"${habit.name}" deleted'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => widget.tracker.restoreHabit(habit, index),
          ),
        ),
      );
  }

  Widget _buildHabitRow(Habit habit, int index) {
    final now = DateTime.now();
    final done = habit.isCompletedOn(now);
    final streak = habit.currentStreak();
    final subtitle = streak == 0
        ? 'No streak yet'
        : '🔥 $streak day${streak == 1 ? '' : 's'} in a row';
    final colorScheme = Theme.of(context).colorScheme;
    return Dismissible(
      key: ValueKey(habit.id),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) => _confirmDelete(habit),
      onDismissed: (_) => _onDismissed(habit, index),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        color: colorScheme.errorContainer,
        child: Icon(Icons.delete, color: colorScheme.onErrorContainer),
      ),
      child: CheckboxListTile(
        secondary: Text(habit.emoji, style: const TextStyle(fontSize: 26)),
        title: Text(
          habit.name,
          style: TextStyle(
            decoration: done ? TextDecoration.lineThrough : TextDecoration.none,
          ),
        ),
        subtitle: Text(subtitle),
        value: done,
        onChanged: (_) => widget.tracker.toggleToday(habit.id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tracker = widget.tracker;
    return AnimatedBuilder(
      animation: tracker,
      builder: (context, _) {
        final habits = tracker.habits;
        final now = DateTime.now();
        return Scaffold(
          appBar: AppBar(title: const Text('Mass mass0007')),
          floatingActionButton: FloatingActionButton(
            onPressed: () => showAddHabitDialog(context, tracker),
            tooltip: 'Add habit',
            child: const Icon(Icons.add),
          ),
          body: SafeArea(
            child: habits.isEmpty
                ? const _EmptyState()
                : ListView(
                    padding: const EdgeInsets.only(bottom: 96),
                    children: [
                      _ProgressHeader(
                        tracker: tracker,
                        weekday: _weekdays[now.weekday - 1],
                      ),
                      for (var i = 0; i < habits.length; i++)
                        _buildHabitRow(habits[i], i),
                    ],
                  ),
          ),
        );
      },
    );
  }
}

class _ProgressHeader extends StatelessWidget {
  const _ProgressHeader({required this.tracker, required this.weekday});

  final HabitTracker tracker;
  final String weekday;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Today · $weekday',
              style: theme.textTheme.labelLarge
                  ?.copyWith(color: theme.colorScheme.primary),
            ),
            const SizedBox(height: 4),
            Text(
              '${tracker.todayCompleted} of ${tracker.todayTotal} completed',
              style: theme.textTheme.headlineSmall,
            ),
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: tracker.todayProgress,
              minHeight: 10,
              borderRadius: BorderRadius.circular(999),
            ),
          ],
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
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('🎯', style: TextStyle(fontSize: 48)),
          const SizedBox(height: 12),
          Text('No habits yet', style: theme.textTheme.titleLarge),
          const SizedBox(height: 4),
          Text(
            'Tap + to add your first daily habit.',
            style: theme.textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}
