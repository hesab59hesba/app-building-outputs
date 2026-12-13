import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import 'add_habit_sheet.dart';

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

class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mass mass0017'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showAddHabitSheet(context, store),
        icon: const Icon(Icons.add),
        label: const Text('New habit'),
      ),
      body: ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          final habits = store.habits;
          if (habits.isEmpty) {
            return const _EmptyState();
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
            children: [
              _ProgressHeader(store: store),
              const SizedBox(height: 8),
              for (final habit in habits)
                _HabitCard(
                  key: ValueKey(habit.id),
                  store: store,
                  habit: habit,
                ),
            ],
          );
        },
      ),
    );
  }
}

class _ProgressHeader extends StatelessWidget {
  const _ProgressHeader({required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final now = DateTime.now();
    final dateLabel =
        '${_weekdayNames[now.weekday - 1]}, ${_monthNames[now.month - 1]} ${now.day}';
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(dateLabel, style: textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(
              store.allDone
                  ? 'All habits done — great job! 🎉'
                  : '${store.doneToday} of ${store.total} done today',
              style: textTheme.bodyLarge,
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(5),
              child: LinearProgressIndicator(
                value: store.progress,
                minHeight: 10,
                backgroundColor: scheme.surfaceContainerHighest,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Tap a habit to check it off. Swipe left to delete.',
              style: textTheme.bodySmall?.copyWith(color: scheme.outline),
            ),
          ],
        ),
      ),
    );
  }
}

class _HabitCard extends StatelessWidget {
  const _HabitCard({super.key, required this.store, required this.habit});

  final HabitStore store;
  final Habit habit;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final done = store.isDoneToday(habit);
    final streak = store.streakOf(habit);
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: scheme.secondaryContainer,
          child: Text(habit.emoji),
        ),
        title: Text(
          habit.name,
          style: TextStyle(
            decoration: done ? TextDecoration.lineThrough : null,
            color: done ? scheme.outline : scheme.onSurface,
          ),
        ),
        subtitle: Text(
          done
              ? 'Done ✓${streak > 1 ? ' · 🔥 $streak day streak' : ''}'
              : streak > 0
                  ? '🔥 $streak day streak'
                  : 'Not done yet today',
        ),
        trailing: Checkbox(
          value: done,
          onChanged: (_) => store.toggleToday(habit.id),
        ),
        onTap: () => store.toggleToday(habit.id),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('🌱', style: textTheme.displayLarge),
            const SizedBox(height: 12),
            Text('No habits yet', style: textTheme.titleLarge),
            const SizedBox(height: 8),
            const Text(
              'Tap "New habit" below to start building your daily checklist.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
