import 'package:flutter/material.dart';

void main() => runApp(const StressStress087App());

class StressStress087App extends StatelessWidget {
  const StressStress087App({super.key});

  @override
  Widget build(BuildContext context) {
    const seed = Colors.deepPurple;
    return MaterialApp(
      title: 'Stress stress087',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: seed),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: seed, brightness: Brightness.dark),
      ),
      themeMode: ThemeMode.system,
      home: const HomePage(),
    );
  }
}

String dayKey(DateTime day) =>
    '${day.year.toString().padLeft(4, '0')}-'
    '${day.month.toString().padLeft(2, '0')}-'
    '${day.day.toString().padLeft(2, '0')}';

const List<String> _emojiPool = [
  '🌱', '🏃', '📚', '🧘', '💪', '🥗', '😴', '✍️', '🎸', '🧹',
];

class Habit {
  const Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.completedDays,
  });

  final String id;
  final String name;
  final String emoji;

  /// Keys are `yyyy-MM-dd` day strings on which the habit was completed.
  final Set<String> completedDays;

  bool isDoneOn(DateTime day) => completedDays.contains(dayKey(day));
}

class HabitTracker extends ChangeNotifier {
  HabitTracker() {
    final today = DateTime.now();
    final yesterday = today.subtract(const Duration(days: 1));
    _habits = [
      Habit(
        id: 'h1',
        name: 'Drink water',
        emoji: '💧',
        completedDays: {dayKey(yesterday), dayKey(today)},
      ),
      Habit(id: 'h2', name: 'Move for 20 minutes', emoji: '🏃', completedDays: {dayKey(yesterday)}),
      Habit(id: 'h3', name: 'Read 10 pages', emoji: '📚', completedDays: {}),
      Habit(id: 'h4', name: 'Meditate', emoji: '🧘', completedDays: {dayKey(yesterday)}),
    ];
  }

  List<Habit> _habits = [];
  int _nextEmoji = 0;

  List<Habit> get habits => List.unmodifiable(_habits);

  int get completedToday => _habits.where((h) => h.isDoneOn(DateTime.now())).length;

  int get total => _habits.length;

  /// Consecutive completed days ending today (or yesterday if today is
  /// still unchecked).
  int streakFor(Habit habit) {
    var day = DateTime.now();
    if (!habit.isDoneOn(day)) day = day.subtract(const Duration(days: 1));
    var streak = 0;
    while (habit.isDoneOn(day)) {
      streak++;
      day = day.subtract(const Duration(days: 1));
    }
    return streak;
  }

  void toggleToday(String id) {
    final index = _habits.indexWhere((h) => h.id == id);
    if (index == -1) return;
    final habit = _habits[index];
    final key = dayKey(DateTime.now());
    final days = Set<String>.of(habit.completedDays);
    if (!days.remove(key)) days.add(key);
    _habits[index] = Habit(
      id: habit.id,
      name: habit.name,
      emoji: habit.emoji,
      completedDays: days,
    );
    notifyListeners();
  }

  void addHabit(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    _habits.add(Habit(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: trimmed,
      emoji: _emojiPool[_nextEmoji++ % _emojiPool.length],
      completedDays: {},
    ));
    notifyListeners();
  }

  /// Removes the habit and returns its old index so it can be restored.
  (Habit, int) removeHabit(String id) {
    final index = _habits.indexWhere((h) => h.id == id);
    final removed = _habits.removeAt(index);
    notifyListeners();
    return (removed, index);
  }

  void restore(Habit habit, int index) {
    _habits.insert(index.clamp(0, _habits.length), habit);
    notifyListeners();
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final HabitTracker _tracker = HabitTracker();

  @override
  void dispose() {
    _tracker.dispose();
    super.dispose();
  }

  Future<void> _promptAddHabit() async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('New habit'),
        content: TextField(
          autofocus: true,
          controller: controller,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            labelText: 'Habit name',
            hintText: 'e.g. Stretch for 5 minutes',
          ),
          onSubmitted: (value) => Navigator.of(context).pop(value),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(controller.text),
            child: const Text('Add'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (name != null) _tracker.addHabit(name);
  }

  void _deleteHabit(Habit habit) {
    final (removed, index) = _tracker.removeHabit(habit.id);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text('"${removed.name}" deleted'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () => _tracker.restore(removed, index),
        ),
      ));
  }

  @override
  Widget build(BuildContext context) {
    const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    final now = DateTime.now();
    final dateLabel =
        '${weekdays[now.weekday - 1]}, ${months[now.month - 1]} ${now.day}';

    return Scaffold(
      appBar: AppBar(title: const Text('Stress stress087')),
      floatingActionButton: FloatingActionButton(
        onPressed: _promptAddHabit,
        tooltip: 'Add habit',
        child: const Icon(Icons.add),
      ),
      body: ListenableBuilder(
        listenable: _tracker,
        builder: (context, _) {
          final habits = _tracker.habits;
          final done = _tracker.completedToday;
          final total = _tracker.total;
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(dateLabel,
                            style: Theme.of(context).textTheme.labelLarge),
                        const SizedBox(height: 4),
                        Text(
                          total == 0
                              ? 'Add your first habit below!'
                              : '$done of $total completed today',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 12),
                        LinearProgressIndicator(
                          value: total == 0 ? null : done / total,
                          minHeight: 8,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Expanded(
                child: habits.isEmpty
                    ? _EmptyState(onAdd: _promptAddHabit)
                    : ListView.builder(
                        padding: const EdgeInsets.only(bottom: 96),
                        itemCount: habits.length,
                        itemBuilder: (context, index) {
                          final habit = habits[index];
                          final doneToday = habit.isDoneOn(now);
                          final streak = _tracker.streakFor(habit);
                          return Card(
                            margin: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 6),
                            child: CheckboxListTile(
                              value: doneToday,
                              onChanged: (_) => _tracker.toggleToday(habit.id),
                              controlAffinity: ListTileControlAffinity.leading,
                              title: Text(
                                '${habit.emoji}  ${habit.name}',
                                style: TextStyle(
                                  decoration: doneToday
                                      ? TextDecoration.lineThrough
                                      : TextDecoration.none,
                                ),
                              ),
                              subtitle: Text(streak > 0
                                  ? '🔥 $streak day streak'
                                  : 'Start your streak today'),
                              secondary: IconButton(
                                icon: const Icon(Icons.delete_outline),
                                tooltip: 'Delete habit',
                                onPressed: () => _deleteHabit(habit),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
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
          const Text('✅', style: TextStyle(fontSize: 48)),
          const SizedBox(height: 12),
          Text('No habits yet',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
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
