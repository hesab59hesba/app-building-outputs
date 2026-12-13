import 'package:flutter/material.dart';

import 'habit_store.dart';

class HomeScreen extends StatelessWidget {
  final HabitStore store;

  const HomeScreen({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final theme = Theme.of(context);
        return Scaffold(
          appBar: AppBar(
            title: const Text('Daily Checklist'),
            backgroundColor: theme.colorScheme.surfaceContainerHighest,
          ),
          floatingActionButton: FloatingActionButton(
            tooltip: 'Add habit',
            onPressed: () => _showAddDialog(context),
            child: const Icon(Icons.add),
          ),
          body: store.total == 0
              ? const _EmptyState()
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _ProgressHeader(store: store),
                    Expanded(
                      child: ListView.builder(
                        padding: const EdgeInsets.only(bottom: 88),
                        itemCount: store.habits.length,
                        itemBuilder: (context, index) {
                          final habit = store.habits[index];
                          return _HabitTile(
                            habit: habit,
                            onToggle: () => store.toggleToday(habit.id),
                            onDelete: () => store.removeHabit(habit.id),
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

  Future<void> _showAddDialog(BuildContext context) {
    return showDialog<void>(
      context: context,
      builder: (_) => _AddHabitDialog(
        onAdd: store.addHabit,
      ),
    );
  }
}

class _ProgressHeader extends StatelessWidget {
  final HabitStore store;

  const _ProgressHeader({required this.store});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final message = store.allDoneToday
        ? 'All done — great job! 🎉'
        : '${store.doneToday} of ${store.total} completed today';
    return Card(
      margin: const EdgeInsets.fromLTRB(12, 12, 12, 4),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(message, style: theme.textTheme.titleMedium),
            const SizedBox(height: 10),
            LinearProgressIndicator(value: store.progress, minHeight: 8),
          ],
        ),
      ),
    );
  }
}

class _HabitTile extends StatelessWidget {
  final Habit habit;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  const _HabitTile({
    required this.habit,
    required this.onToggle,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: Key(habit.id),
      direction: DismissDirection.endToStart,
      background: Container(
        color: Theme.of(context).colorScheme.errorContainer,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        child: Icon(
          Icons.delete_outline,
          color: Theme.of(context).colorScheme.onErrorContainer,
        ),
      ),
      onDismissed: (_) => onDelete(),
      child: CheckboxListTile(
        value: habit.isDoneToday,
        onChanged: (_) => onToggle(),
        title: Text(habit.name),
        subtitle: Text('🔥 ${habit.streak} day streak'),
        controlAffinity: ListTileControlAffinity.leading,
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
          Icon(Icons.task_alt, size: 64, color: theme.colorScheme.primary),
          const SizedBox(height: 12),
          Text('No habits yet', style: theme.textTheme.titleLarge),
          const SizedBox(height: 4),
          Text(
            'Tap + to add your first habit',
            style: theme.textTheme.bodyMedium
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _AddHabitDialog extends StatefulWidget {
  final ValueChanged<String> onAdd;

  const _AddHabitDialog({required this.onAdd});

  @override
  State<_AddHabitDialog> createState() => _AddHabitDialogState();
}

class _AddHabitDialogState extends State<_AddHabitDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('New habit'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        decoration: const InputDecoration(
          hintText: 'e.g. Meditate for 10 minutes',
        ),
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _submit,
          child: const Text('Add'),
        ),
      ],
    );
  }

  void _submit() {
    final name = _controller.text.trim();
    if (name.isEmpty) return;
    Navigator.of(context).pop();
    widget.onAdd(name);
  }
}
