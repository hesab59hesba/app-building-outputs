import 'package:flutter/material.dart';

import '../store/habit_store.dart';
import '../widgets/add_habit_dialog.dart';
import '../widgets/habit_tile.dart';

const _weekdayNames = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const _monthNames = [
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

String _formatDate(DateTime day) =>
    '${_weekdayNames[day.weekday - 1]}, ${_monthNames[day.month - 1]} ${day.day}';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Stress stress062')),
      body: ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          return Column(
            children: [
              _ProgressHeader(
                completed: store.completedToday,
                total: store.total,
              ),
              Expanded(
                child: store.habits.isEmpty
                    ? const _EmptyState()
                    : _HabitList(store: store),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _addHabit(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  Future<void> _addHabit(BuildContext context) async {
    final result = await showDialog<(String, String)>(
      context: context,
      builder: (context) => const AddHabitDialog(),
    );
    if (result != null) store.addHabit(result.$1, result.$2);
  }
}

class _ProgressHeader extends StatelessWidget {
  const _ProgressHeader({required this.completed, required this.total});

  final int completed;
  final int total;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final message = total == 0
        ? 'Add your first habit below'
        : completed == total
            ? 'All done for today 🎉'
            : '$completed of $total completed';

    return Card(
      margin: const EdgeInsets.fromLTRB(12, 12, 12, 4),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Today', style: textTheme.titleLarge),
                Text(_formatDate(DateTime.now()), style: textTheme.bodySmall),
              ],
            ),
            const SizedBox(height: 4),
            Text(message, style: textTheme.bodyMedium),
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: total == 0 ? 0.0 : completed / total,
              minHeight: 8,
            ),
          ],
        ),
      ),
    );
  }
}

class _HabitList extends StatelessWidget {
  const _HabitList({required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final habits = store.habits;

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(8, 4, 8, 88),
      itemCount: habits.length,
      itemBuilder: (context, index) {
        final habit = habits[index];
        return Dismissible(
          key: ValueKey(habit.id),
          background: Container(
            color: colorScheme.errorContainer,
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Icon(Icons.delete_outline, color: colorScheme.onErrorContainer),
          ),
          onDismissed: (_) {
            store.removeHabit(habit.id);
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text('${habit.name} removed'),
                  action: SnackBarAction(
                    label: 'Undo',
                    onPressed: () => store.restore(habit),
                  ),
                ),
              );
          },
          child: HabitTile(
            habit: habit,
            onToggle: () => store.toggleToday(habit.id),
          ),
        );
      },
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.task_alt, size: 64, color: colorScheme.outline),
          const SizedBox(height: 12),
          const Text('No habits yet'),
          Text(
            'Tap + to add your first habit',
            style: TextStyle(color: colorScheme.outline),
          ),
        ],
      ),
    );
  }
}
