import 'package:flutter/material.dart';

import 'habit_store.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final HabitStore _store = HabitStore();

  static const _emojiChoices = [
    '💧', '🧘', '📚', '💪', '🥗', '🏃', '😴', '🎸', '✅',
  ];

  static const _weekdayLetters = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  static const _weekdayNames = [
    'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday',
  ];

  String _dayHeader(DateTime day) {
    final today = normalize(DateTime.now());
    if (day == today) return 'Today';
    if (day == shiftDay(today, -1)) return 'Yesterday';
    final name = _weekdayNames[day.weekday - 1];
    return '$name, ${day.month}/${day.day}';
  }

  Future<void> _showAddHabitDialog() async {
    final controller = TextEditingController();
    var emoji = _emojiChoices.first;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('New habit'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                autofocus: true,
                controller: controller,
                decoration: const InputDecoration(
                  labelText: 'Habit name',
                  hintText: 'e.g. Meditate for 5 minutes',
                ),
                onChanged: (_) => setDialogState(() {}),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: [
                  for (final choice in _emojiChoices)
                    ChoiceChip(
                      label: Text(choice),
                      selected: emoji == choice,
                      onSelected: (_) =>
                          setDialogState(() => emoji = choice),
                    ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: controller.text.trim().isEmpty
                  ? null
                  : () {
                      _store.addHabit(controller.text, emoji);
                      Navigator.of(dialogContext).pop();
                    },
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
    controller.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Stress stress037'),
        centerTitle: false,
        actions: [
          if (!_store.isToday)
            IconButton(
              tooltip: 'Back to today',
              icon: const Icon(Icons.today),
              onPressed: _store.jumpToToday,
            ),
        ],
      ),
      body: ListenableBuilder(
        listenable: _store,
        builder: (context, _) {
          final store = _store;
          final day = store.selectedDay;
          final total = store.totalCount;
          final done = store.doneCount;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
                child: Card(
                  child: Row(
                    children: [
                      for (final d in store.lastSevenDays)
                        _DayCell(
                          day: d,
                          weekdayLetter: _weekdayLetters[d.weekday - 1],
                          isComplete:
                              total > 0 && store.doneOn(d) == total,
                          isSelected: d == day,
                          onTap: () => store.selectDay(d),
                        ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _dayHeader(day),
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          total == 0
                              ? 'No habits yet'
                              : '$done of $total completed',
                          style:
                              Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                        ),
                        const SizedBox(height: 12),
                        LinearProgressIndicator(
                          value: total == 0 ? 0 : done / total,
                          minHeight: 8,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Expanded(
                child: total == 0
                    ? _EmptyState(onAdd: _showAddHabitDialog)
                    : ListView(
                        padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
                        children: [
                          for (final habit in store.habits)
                            _HabitCard(
                              habit: habit,
                              isDone: habit.isDone(day),
                              onToggle: () =>
                                  store.toggleHabit(habit.id),
                              onDismissed: () =>
                                  store.removeHabit(habit.id),
                            ),
                        ],
                      ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddHabitDialog,
        tooltip: 'Add habit',
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.weekdayLetter,
    required this.isComplete,
    required this.isSelected,
    required this.onTap,
  });

  final DateTime day;
  final String weekdayLetter;
  final bool isComplete;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final background =
        isSelected ? colorScheme.primaryContainer : Colors.transparent;
    final foreground =
        isSelected ? colorScheme.onPrimaryContainer : colorScheme.onSurface;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              Text(
                weekdayLetter,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: foreground,
                    ),
              ),
              const SizedBox(height: 2),
              Text(
                '${day.day}',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: foreground,
                    ),
              ),
              const SizedBox(height: 4),
              Icon(
                isComplete ? Icons.check_circle : Icons.circle_outlined,
                size: 10,
                color: isComplete
                    ? colorScheme.primary
                    : colorScheme.outlineVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HabitCard extends StatelessWidget {
  const _HabitCard({
    required this.habit,
    required this.isDone,
    required this.onToggle,
    required this.onDismissed,
  });

  final Habit habit;
  final bool isDone;
  final VoidCallback onToggle;
  final VoidCallback onDismissed;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Dismissible(
      key: ValueKey(habit.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDismissed(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 0),
        decoration: BoxDecoration(
          color: colorScheme.errorContainer,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(Icons.delete_outline, color: colorScheme.onErrorContainer),
      ),
      child: Card(
        margin: const EdgeInsets.symmetric(vertical: 4),
        child: ListTile(
          leading: CircleAvatar(
            backgroundColor: colorScheme.surfaceContainerHighest,
            child: Text(habit.emoji, style: const TextStyle(fontSize: 18)),
          ),
          title: Text(
            habit.name,
            style: TextStyle(
              decoration:
                  isDone ? TextDecoration.lineThrough : TextDecoration.none,
              color: isDone ? colorScheme.outline : colorScheme.onSurface,
            ),
          ),
          subtitle: Text(
            habit.streak > 0 ? '🔥 ${habit.streak} day streak' : 'No streak yet',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          trailing: Checkbox(
            value: isDone,
            onChanged: (_) => onToggle(),
          ),
          onTap: onToggle,
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('🌱', style: TextStyle(fontSize: 48)),
          const SizedBox(height: 12),
          Text(
            'No habits yet',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 4),
          Text(
            'Tap + to start your daily checklist',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
          const SizedBox(height: 16),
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
