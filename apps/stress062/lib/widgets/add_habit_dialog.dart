import 'package:flutter/material.dart';

class AddHabitDialog extends StatefulWidget {
  const AddHabitDialog({super.key});

  @override
  State<AddHabitDialog> createState() => _AddHabitDialogState();
}

class _AddHabitDialogState extends State<AddHabitDialog> {
  static const _emojiChoices = ['✅', '💧', '🏃', '📚', '🧘', '🥗', '💪', '🛏️'];

  final TextEditingController _controller = TextEditingController();
  String _emoji = _emojiChoices.first;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('New habit'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _controller,
            autofocus: true,
            decoration: const InputDecoration(
              labelText: 'Habit name',
              hintText: 'e.g. Meditate for 10 minutes',
            ),
            onSubmitted: (_) => _submit(),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 4,
            children: [
              for (final choice in _emojiChoices)
                ChoiceChip(
                  label: Text(choice, style: const TextStyle(fontSize: 18)),
                  selected: _emoji == choice,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _emoji = choice),
                ),
            ],
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Add')),
      ],
    );
  }

  void _submit() {
    final name = _controller.text.trim();
    if (name.isEmpty) return;
    Navigator.pop(context, (name, _emoji));
  }
}
