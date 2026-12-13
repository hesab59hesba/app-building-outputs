import 'package:flutter/material.dart';

void main() => runApp(const MassApp());

const String appTitle = 'Mass mass0027';

class MassApp extends StatelessWidget {
  const MassApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: appTitle,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.teal,
          brightness: Brightness.dark,
        ),
      ),
      themeMode: ThemeMode.system,
      home: ChecklistPage(model: HabitModel()),
    );
  }
}

const List<String> _weekdayNames = [
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
  'Sun',
];

const List<String> _monthNames = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

const List<String> emojiChoices = [
  '🔥',
  '💧',
  '🏃',
  '📚',
  '🧘',
  '💪',
  '🎯',
  '⭐',
];

String dayKey(DateTime day) => '${day.year.toString().padLeft(4, '0')}-'
    '${day.month.toString().padLeft(2, '0')}-'
    '${day.day.toString().padLeft(2, '0')}';

DateTime _dateOnly(DateTime day) => DateTime(day.year, day.month, day.day);

class Habit {
  Habit({required this.name, required this.emoji, Set<String>? done})
      : done = done ?? <String>{};

  final String name;
  final String emoji;
  final Set<String> done;

  bool isDoneOn(DateTime day) => done.contains(dayKey(day));

  int get streak {
    var day = _dateOnly(DateTime.now());
    if (!isDoneOn(day)) day = day.subtract(const Duration(days: 1));
    var count = 0;
    while (isDoneOn(day)) {
      count++;
      day = day.subtract(const Duration(days: 1));
    }
    return count;
  }
}

class HabitModel extends ChangeNotifier {
  final List<Habit> _habits = [
    Habit(name: 'Drink 8 glasses of water', emoji: '💧'),
    Habit(name: 'Move for 30 minutes', emoji: '🏃'),
    Habit(name: 'Read 10 pages', emoji: '📚'),
    Habit(name: 'Meditate for 5 minutes', emoji: '🧘'),
  ];

  DateTime selectedDay = DateTime.now();

  List<Habit> get habits => List.unmodifiable(_habits);

  int get doneCount => _habits.where((h) => h.isDoneOn(selectedDay)).length;

  void addHabit(String name, String emoji) {
    _habits.add(Habit(name: name, emoji: emoji));
    notifyListeners();
  }

  void toggle(Habit habit) {
    final key = dayKey(selectedDay);
    if (habit.done.contains(key)) {
      habit.done.remove(key);
    } else {
      habit.done.add(key);
    }
    notifyListeners();
  }

  void delete(Habit habit) {
    _habits.remove(habit);
    notifyListeners();
  }

  void restore(Habit habit, int index) {
    final max = _habits.length;
    _habits.insert(index < 0 ? 0 : (index > max ? max : index), habit);
    notifyListeners();
  }

  void selectDay(DateTime day) {
    selectedDay = _dateOnly(day);
    notifyListeners();
  }
}

class ChecklistPage extends StatelessWidget {
  ChecklistPage({super.key, required this.model});

  final HabitModel model;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: model,
      builder: (context, _) {
        final habits = model.habits;
        final done = model.doneCount;
        final total = habits.length;
        return Scaffold(
          appBar: AppBar(title: const Text(appTitle)),
          body: total == 0
              ? const _EmptyState()
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    _ProgressHeader(model: model, done: done, total: total),
                    const SizedBox(height: 12),
                    _DayStrip(model: model),
                    const SizedBox(height: 8),
                    for (final habit in habits)
                      _HabitCard(model: model, habit: habit),
                  ],
                ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _showAddDialog(context),
            icon: const Icon(Icons.add),
            label: const Text('New habit'),
          ),
        );
      },
    );
  }

  Future<void> _showAddDialog(BuildContext context) {
    final nameController = TextEditingController();
    var emoji = '⭐';
    return showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('New habit'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                autofocus: true,
                decoration: const InputDecoration(
                  labelText: 'Habit name',
                  hintText: 'e.g. Stretch for 10 minutes',
                  border: OutlineInputBorder(),
                ),
                onSubmitted: (name) {
                  final trimmed = name.trim();
                  if (trimmed.isEmpty) return;
                  model.addHabit(trimmed, emoji);
                  Navigator.of(dialogContext).pop();
                },
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 6,
                children: [
                  for (final choice in emojiChoices)
                    ChoiceChip(
                      label: Text(choice),
                      selected: emoji == choice,
                      onSelected: (_) => setState(() => emoji = choice),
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
              onPressed: () {
                final name = nameController.text.trim();
                if (name.isEmpty) return;
                model.addHabit(name, emoji);
                Navigator.of(dialogContext).pop();
              },
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProgressHeader extends StatelessWidget {
  const _ProgressHeader(
      {required this.model, required this.done, required this.total});

  final HabitModel model;
  final int done;
  final int total;

  @override
  Widget build(BuildContext context) {
    final day = model.selectedDay;
    final isToday = dayKey(day) == dayKey(DateTime.now());
    final dateLabel = isToday
        ? 'Today'
        : '${_weekdayNames[day.weekday - 1]}, ${_monthNames[day.month - 1]} ${day.day}';
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              dateLabel,
              style: Theme.of(
                context,
              ).textTheme.labelMedium?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              '$done of $total completed',
              style: Theme.of(context).textTheme.titleMedium,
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
    );
  }
}

class _DayStrip extends StatelessWidget {
  const _DayStrip({required this.model});

  final HabitModel model;

  @override
  Widget build(BuildContext context) {
    final today = _dateOnly(DateTime.now());
    final days = [
      for (var i = 6; i >= 0; i--) today.subtract(Duration(days: i)),
    ];
    final selectedKey = dayKey(model.selectedDay);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        for (final day in days)
          _DayBubble(
            day: day,
            label: dayKey(day) == dayKey(today) ? 'Today' : null,
            selected: dayKey(day) == selectedKey,
            onTap: () => model.selectDay(day),
          ),
      ],
    );
  }
}

class _DayBubble extends StatelessWidget {
  const _DayBubble({
    required this.day,
    required this.selected,
    required this.onTap,
    this.label,
  });

  final DateTime day;
  final bool selected;
  final VoidCallback onTap;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
        child: Column(
          children: [
            Text(
              label ?? _weekdayNames[day.weekday - 1],
              style: Theme.of(context).textTheme.labelSmall,
            ),
            const SizedBox(height: 4),
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: selected ? colors.primary : Colors.transparent,
                border: Border.all(color: colors.outlineVariant),
              ),
              alignment: Alignment.center,
              child: Text(
                '${day.day}',
                style: TextStyle(
                  color: selected ? colors.onPrimary : colors.onSurface,
                  fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HabitCard extends StatelessWidget {
  const _HabitCard({required this.model, required this.habit});

  final HabitModel model;
  final Habit habit;

  @override
  Widget build(BuildContext context) {
    final isDone = habit.isDoneOn(model.selectedDay);
    final streak = habit.streak;
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: Dismissible(
        key: ValueKey<Object>(habit),
        direction: DismissDirection.endToStart,
        background: Container(
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 24),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.errorContainer,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            Icons.delete,
            color: Theme.of(context).colorScheme.onErrorContainer,
          ),
        ),
        onDismissed: (_) {
          final index = model.habits.indexOf(habit);
          final name = habit.name;
          model.delete(habit);
          ScaffoldMessenger.of(context).hideCurrentSnackBar();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Deleted "$name"'),
              action: SnackBarAction(
                label: 'Undo',
                onPressed: () => model.restore(habit, index),
              ),
            ),
          );
        },
        child: ListTile(
          onTap: () => model.toggle(habit),
          leading: Text(habit.emoji, style: const TextStyle(fontSize: 24)),
          title: Text(
            habit.name,
            style: TextStyle(
              decoration: isDone ? TextDecoration.lineThrough : null,
              color: isDone
                  ? Theme.of(context).colorScheme.outline
                  : Theme.of(context).colorScheme.onSurface,
            ),
          ),
          subtitle: streak > 0 ? Text('🔥 $streak-day streak') : null,
          trailing: Checkbox(
            value: isDone,
            onChanged: (_) => model.toggle(habit),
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
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('🌱', style: TextStyle(fontSize: 48)),
          const SizedBox(height: 12),
          Text(
            'No habits yet',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 4),
          const Text('Tap “New habit” to plant your first one.'),
        ],
      ),
    );
  }
}
