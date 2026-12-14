import 'package:flutter/material.dart';

import '../state/habit_store.dart';

class AddHabitDialog extends StatefulWidget {
  const AddHabitDialog({super.key, required this.store});

  final HabitStore store;

  @override
  State<AddHabitDialog> createState() => _AddHabitDialogState();
}

class _AddHabitDialogState extends State<AddHabitDialog> {
  static const List<String> _emojis = <String>[
    '💧',
    '📚',
    '🏃',
    '🧘',
    '🥗',
    '😴',
    '✍️',
    '🎸',
    '🌱',
    '🦷',
    '💊',
    '🚴',
  ];

  final TextEditingController _controller = TextEditingController();
  String _emoji = '💧';
  bool _canSubmit = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_onTextChanged)
      ..dispose();
    super.dispose();
  }

  void _onTextChanged() {
    final canSubmit = _controller.text.trim().isNotEmpty;
    if (canSubmit != _canSubmit) {
      setState(() => _canSubmit = canSubmit);
    }
  }

  void _submit() {
    if (!_canSubmit) {
      return;
    }
    widget.store.addHabit(name: _controller.text, emoji: _emoji);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AlertDialog(
      title: const Text('New habit'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            TextField(
              controller: _controller,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              maxLength: 40,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _submit(),
              decoration: const InputDecoration(
                labelText: 'Habit name',
                hintText: 'e.g. Stretch for 10 minutes',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            Text('Pick an icon', style: theme.textTheme.labelLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                for (final emoji in _emojis)
                  ChoiceChip(
                    label: Text(emoji, style: const TextStyle(fontSize: 18)),
                    selected: _emoji == emoji,
                    showCheckmark: false,
                    onSelected: (_) => setState(() => _emoji = emoji),
                  ),
              ],
            ),
          ],
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _canSubmit ? _submit : null,
          child: const Text('Add habit'),
        ),
      ],
    );
  }
}
