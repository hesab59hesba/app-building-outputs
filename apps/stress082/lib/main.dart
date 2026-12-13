import 'package:flutter/material.dart';

import 'store.dart';

const _weekdayNames = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const _weekdayInitials = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

const _monthNames = [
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

const _emojiChoices = [
  '💧',
  '📖',
  '🏃',
  '🧘',
  '🥗',
  '😴',
  '✍️',
  '🎸',
  '🧹',
  '💊',
];

void main() {
  runApp(const StressApp());
}

class StressApp extends StatelessWidget {
  const StressApp({super.key});

  static ThemeData _theme(Brightness brightness) {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: Colors.teal,
        brightness: brightness,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Stress stress082',
      debugShowCheckedModeBanner: false,
      theme: _theme(Brightness.light),
      darkTheme: _theme(Brightness.dark),
      themeMode: ThemeMode.system,
      home: const ChecklistPage(),
    );
  }
}

class ChecklistPage extends StatefulWidget {
  const ChecklistPage({super.key});

  @override
  State<ChecklistPage> createState() => _ChecklistPageState();
}

class _ChecklistPageState extends State<ChecklistPage> {
  final HabitStore _store = HabitStore();

  String _formatDate(DateTime day) {
    return '${_weekdayNames[day.weekday - 1]}, '
        '${_monthNames[day.month - 1]} ${day.day}';
  }

  Future<void> _showAddHabitDialog() async {
    final nameController = TextEditingController();
    final formKey = GlobalKey<FormState>();
    var selectedEmoji = _emojiChoices.first;

    void submit(BuildContext dialogContext) {
      final isValid = formKey.currentState?.validate() ?? false;
      if (!isValid) return;
      _store.addHabit(nameController.text, selectedEmoji);
      Navigator.of(dialogContext).pop();
    }

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('New habit'),
              scrollable: true,
              content: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextFormField(
                      controller: nameController,
                      autofocus: true,
                      decoration: const InputDecoration(
                        labelText: 'Habit name',
                        hintText: 'e.g. Meditate for 5 minutes',
                      ),
                      validator: (value) =>
                          (value == null || value.trim().isEmpty)
                              ? 'Enter a name'
                              : null,
                      onFieldSubmitted: (_) => submit(dialogContext),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 4,
                      runSpacing: 4,
                      children: [
                        for (final emoji in _emojiChoices)
                          ChoiceChip(
                            label: Text(emoji,
                                style: const TextStyle(fontSize: 18)),
                            labelPadding:
                                const EdgeInsets.all(2),
                            selected: selectedEmoji == emoji,
                            onSelected: (_) => setDialogState(
                              () => selectedEmoji = emoji,
                            ),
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
                  onPressed: () => submit(dialogContext),
                  child: const Text('Add habit'),
                ),
              ],
            );
          },
        );
      },
    );

    nameController.dispose();
  }

  Widget _buildHeaderCard(HabitStore store, DateTime today) {
    final scheme = Theme.of(context).colorScheme;
    final progress =
        store.totalHabits == 0 ? 0.0 : store.doneToday / store.totalHabits;
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _formatDate(today),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            LinearProgressIndicator(value: progress, minHeight: 8),
            const SizedBox(height: 12),
            Text(
              store.totalHabits == 0
                  ? 'Add a habit to get started'
                  : '${store.doneToday} of ${store.totalHabits} completed today',
            ),
            if (store.isTodayComplete) ...[
              const SizedBox(height: 8),
              Text(
                '🎉 All done for today — nice work!',
                style: TextStyle(
                  color: scheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDayDot(Habit habit, DateTime day) {
    final scheme = Theme.of(context).colorScheme;
    final done = habit.isDoneOn(day);
    final isToday = dayOf(day) == dayOf(DateTime.now());
    return Tooltip(
      message: '${_weekdayNames[day.weekday - 1]} ${day.day}',
      child: Column(
        children: [
          Text(
            _weekdayInitials[day.weekday - 1],
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: isToday ? scheme.primary : null,
                  fontWeight: isToday ? FontWeight.bold : null,
                ),
          ),
          const SizedBox(height: 2),
          Container(
            width: 14,
            height: 14,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: done ? scheme.primary : Colors.transparent,
              border: Border.all(
                color: done ? scheme.primary : scheme.outlineVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHabitCard(Habit habit, DateTime today) {
    final scheme = Theme.of(context).colorScheme;
    return Dismissible(
      key: ValueKey(habit.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        color: scheme.errorContainer,
        child: Icon(Icons.delete_outline, color: scheme.onErrorContainer),
      ),
      onDismissed: (_) => _store.removeHabit(habit),
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(4, 4, 4, 10),
          child: Column(
            children: [
              ListTile(
                leading: Text(
                  habit.emoji,
                  style: const TextStyle(fontSize: 26),
                ),
                title: Text(habit.name),
                subtitle: Text(
                  habit.streak > 0
                      ? '🔥 ${habit.streak}-day streak'
                      : 'No streak yet',
                ),
                trailing: Checkbox(
                  value: habit.isDoneOn(today),
                  onChanged: (_) => _store.toggleToday(habit),
                ),
                onTap: () => _store.toggleToday(habit),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    for (var i = 6; i >= 0; i--)
                      Expanded(
                        child: _buildDayDot(
                          habit,
                          today.subtract(Duration(days: i)),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final today = dayOf(DateTime.now());
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daily Checklist'),
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Add habit',
        onPressed: _showAddHabitDialog,
        child: const Icon(Icons.add),
      ),
      body: SafeArea(
        child: AnimatedBuilder(
          animation: _store,
          builder: (context, _) {
            return Column(
              children: [
                _buildHeaderCard(_store, today),
                Expanded(
                  child: _store.totalHabits == 0
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text(
                                '🌱',
                                style: TextStyle(fontSize: 48),
                              ),
                              const SizedBox(height: 12),
                              const Text('No habits yet'),
                              const SizedBox(height: 4),
                              Text(
                                'Tap + to add your first daily habit',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .outline,
                                    ),
                              ),
                            ],
                          ),
                        )
                      : ListView.separated(
                        padding:
                            const EdgeInsets.only(top: 4, bottom: 96),
                        itemCount: _store.habits.length,
                        separatorBuilder: (_, __) =>
                            const SizedBox(height: 0),
                        itemBuilder: (context, index) =>
                            _buildHabitCard(_store.habits[index], today),
                      ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
