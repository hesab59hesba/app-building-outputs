import 'package:flutter/material.dart';

import '../state/habit_tracker.dart';

const List<String> _emojiChoices = [
  '💧', '🏃', '📚', '🧘', '💪', '🥗', '😴', '✅',
];

Future<void> showAddHabitDialog(BuildContext context, HabitTracker tracker) {
  return showDialog<void>(
    context: context,
    builder: (context) => _AddHabitDialog(tracker: tracker),
  );
}

class _AddHabitDialog extends StatefulWidget {
  const _AddHabitDialog({required this.tracker});

  final HabitTracker tracker;

  @override
  State<_AddHabitDialog> createState() => _AddHabitDialogState();
}

class _AddHabitDialogState extends State<_AddHabitDialog> {
  final TextEditingController _controller = TextEditingController();
  String _emoji = _emojiChoices.first;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _controller.text.trim();
    if (name.isEmpty) return;
    widget.tracker.addHabit(name, _emoji);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('New daily habit'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _controller,
            autofocus: true,
            maxLength: 40,
            decoration: const InputDecoration(
              labelText: 'Habit name',
              hintText: 'e.g. Meditate 10 minutes',
            ),
            onSubmitted: (_) => _submit(),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final emoji in _emojiChoices)
                ChoiceChip(
                  label: Text(emoji),
                  selected: _emoji == emoji,
                  onSelected: (_) => setState(() => _emoji = emoji),
                ),
            ],
          ),
        ],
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
}
