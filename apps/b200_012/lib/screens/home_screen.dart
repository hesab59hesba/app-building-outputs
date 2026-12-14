import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../widgets/add_habit_sheet.dart';
import '../widgets/habit_tile.dart';
import '../widgets/progress_header.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final HabitStore _store = HabitStore();

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  void _openAddSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => AddHabitSheet(store: _store),
    );
  }

  void _deleteHabit(Habit habit) {
    _store.deleteHabit(habit);
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text('"${habit.name}" removed'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () => _store.restoreHabit(habit),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final theme = Theme.of(context).textTheme;

    return AnimatedBuilder(
      animation: _store,
      builder: (context, _) {
        final date = _store.selectedDate;
        final total = _store.habits.length;
        final done = _store.completedCount(date);

        return Scaffold(
          appBar: AppBar(
            title: const Text('Bound b200_012'),
            actions: <Widget>[
              if (!_store.isToday)
                IconButton(
                  tooltip: 'Jump to today',
                  onPressed: _store.selectToday,
                  icon: const Icon(Icons.event_available),
                ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: _openAddSheet,
            icon: const Icon(Icons.add),
            label: const Text('New habit'),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
            children: <Widget>[
              ProgressHeader(store: _store),
              const SizedBox(height: 18),
              if (_store.isEmpty)
                _EmptyState(onAdd: _openAddSheet)
              else ...<Widget>[
                Row(
                  children: <Widget>[
                    Text(
                      'Daily checklist',
                      style: theme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const Spacer(),
                    Text(
                      '$done/$total',
                      style: theme.labelLarge
                          ?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ..._store.habits.map(
                  (habit) => HabitTile(
                    habit: habit,
                    date: date,
                    onToggle: () => _store.toggleHabit(habit),
                    onDelete: () => _deleteHabit(habit),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Tap a habit to check it off. Swipe left to remove it.',
                  textAlign: TextAlign.center,
                  style: theme.bodySmall
                      ?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final theme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
      child: Column(
        children: <Widget>[
          Icon(Icons.checklist_rounded, size: 72, color: scheme.primary),
          const SizedBox(height: 16),
          Text(
            'No habits yet',
            style: theme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Text(
            'Add your first habit and start building a streak today.',
            textAlign: TextAlign.center,
            style: theme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.add),
            label: const Text('Add a habit'),
          ),
        ],
      ),
    );
  }
}
