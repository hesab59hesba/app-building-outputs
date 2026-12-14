import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../widgets/add_habit_dialog.dart';
import '../widgets/habit_tile.dart';
import '../widgets/today_summary_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final HabitStore _store;

  @override
  void initState() {
    super.initState();
    _store = HabitStore();
  }

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  Future<void> _openAddHabit() async {
    await showDialog<void>(
      context: context,
      builder: (BuildContext context) => AddHabitDialog(store: _store),
    );
  }

  void _deleteHabit(Habit habit) {
    _store.removeHabit(habit.id);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('Removed "${habit.name}"')),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AnimatedBuilder(
      animation: _store,
      builder: (BuildContext context, Widget? child) {
        final habits = _store.habits;
        return Scaffold(
          appBar: AppBar(
            title: const Text('Daily Habits'),
            actions: <Widget>[
              IconButton(
                tooltip: 'Add habit',
                onPressed: _openAddHabit,
                icon: const Icon(Icons.add),
              ),
            ],
          ),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
              children: <Widget>[
                TodaySummaryCard(store: _store),
                const SizedBox(height: 20),
                Row(
                  children: <Widget>[
                    Text(
                      "Today's checklist",
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${_store.completedToday}/${_store.totalHabits}',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (habits.isEmpty)
                  _EmptyState(onAdd: _openAddHabit)
                else
                  for (final habit in habits)
                    HabitTile(
                      key: ValueKey<String>(habit.id),
                      habit: habit,
                      onToggle: () => _store.toggleToday(habit.id),
                      onDelete: () => _deleteHabit(habit),
                    ),
              ],
            ),
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: _openAddHabit,
            icon: const Icon(Icons.add),
            label: const Text('New habit'),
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
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Column(
        children: <Widget>[
          Icon(
            Icons.checklist_rounded,
            size: 64,
            color: theme.colorScheme.primary,
          ),
          const SizedBox(height: 16),
          Text('No habits yet', style: theme.textTheme.titleMedium),
          const SizedBox(height: 6),
          Text(
            'Add your first daily habit to start a streak.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.add),
            label: const Text('Add habit'),
          ),
        ],
      ),
    );
  }
}
