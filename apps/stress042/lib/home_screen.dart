import 'package:flutter/material.dart';

import 'habit_store.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final HabitStore _store = HabitStore.withDefaults();

  static const _emojiChoices = ['💪', '💧', '📖', '🧘', '🏃', '🥗', '🌙', '✍️'];

  Future<void> _addHabit() async {
    final nameController = TextEditingController();
    var emoji = _emojiChoices.first;
    final name = await showDialog<String>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: const Text('New habit'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: nameController,
                  autofocus: true,
                  decoration: const InputDecoration(
                    labelText: 'Habit name',
                    hintText: 'e.g. Meditate 5 minutes',
                  ),
                  onSubmitted: (value) => Navigator.of(dialogContext).pop(value),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 6,
                  runSpacing: 0,
                  children: [
                    for (final choice in _emojiChoices)
                      ChoiceChip(
                        label: Text(choice),
                        selected: emoji == choice,
                        onSelected: (_) => setDialogState(() => emoji = choice),
                      ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(nameController.text),
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
    nameController.dispose();
    if (name != null && name.trim().isNotEmpty) {
      _store.addHabit(name.trim(), emoji);
    }
  }

  void _onHabitDismissed(int index) {
    final habit = _store.habits[index];
    _store.removeHabit(habit.id);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${habit.emoji} ${habit.name} removed'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => _store.restoreHabit(habit, index),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _store,
      builder: (context, _) {
        final habits = _store.habits;
        final done = _store.doneTodayCount;
        final progress = habits.isEmpty ? 0.0 : done / habits.length;
        return Scaffold(
          appBar: AppBar(
            title: const Text('Stress stress042'),
            centerTitle: true,
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: _addHabit,
            icon: const Icon(Icons.add),
            label: const Text('New habit'),
          ),
          body: habits.isEmpty
              ? const _EmptyState()
              : Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '$done of ${habits.length} completed today',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: 8),
                              LinearProgressIndicator(value: progress),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: ListView.builder(
                        padding: const EdgeInsets.only(bottom: 88),
                        itemCount: habits.length,
                        itemBuilder: (context, index) {
                          final habit = habits[index];
                          final isDone = habit.isDoneOn(DateTime.now());
                          final streak = habit.streakEndingToday();
                          return Dismissible(
                            key: ValueKey(habit.id),
                            direction: DismissDirection.endToStart,
                            background: Container(
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 24),
                              margin: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 4,
                              ),
                              color: Theme.of(context).colorScheme.errorContainer,
                              child: Icon(
                                Icons.delete,
                                color: Theme.of(context).colorScheme.onErrorContainer,
                              ),
                            ),
                            onDismissed: (_) => _onHabitDismissed(index),
                            child: Card(
                              margin: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 4,
                              ),
                              child: CheckboxListTile(
                                value: isDone,
                                onChanged: (_) => _store.toggleToday(habit.id),
                                secondary: Text(
                                  habit.emoji,
                                  style: const TextStyle(fontSize: 26),
                                ),
                                title: Text(
                                  habit.name,
                                  style: TextStyle(
                                    decoration: isDone
                                        ? TextDecoration.lineThrough
                                        : TextDecoration.none,
                                  ),
                                ),
                                subtitle: Text(
                                  streak > 0 ? '🔥 $streak day streak' : 'Not started yet',
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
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
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('📭', style: TextStyle(fontSize: 48)),
          const SizedBox(height: 12),
          Text('No habits yet', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          const Text('Tap "New habit" to start your daily checklist.'),
        ],
      ),
    );
  }
}
