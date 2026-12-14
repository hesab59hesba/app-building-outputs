import 'package:flutter/material.dart';

import '../state/habit_store.dart';

class AddHabitSheet extends StatefulWidget {
  const AddHabitSheet({super.key, required this.store});

  final HabitStore store;

  @override
  State<AddHabitSheet> createState() => _AddHabitSheetState();
}

class _AddHabitSheetState extends State<AddHabitSheet> {
  static const List<String> _emojis = <String>[
    '🎯',
    '💧',
    '📚',
    '🏃',
    '🧘',
    '🥗',
    '💤',
    '✍️',
    '🎸',
    '🧹',
  ];

  static const List<int> _colors = <int>[
    0xFF2196F3,
    0xFF4CAF50,
    0xFFFF9800,
    0xFFE91E63,
    0xFF7E57C2,
    0xFF00897B,
  ];

  final TextEditingController _controller = TextEditingController();
  String _emoji = '🎯';
  int _colorValue = 0xFF2196F3;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _controller.text.trim();
    if (name.isEmpty) {
      setState(() => _error = 'Please enter a habit name');
      return;
    }
    widget.store.addHabit(
      name: name,
      emoji: _emoji,
      colorValue: _colorValue,
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final media = MediaQuery.of(context);

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 4, 20, 20 + media.viewInsets.bottom),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'New habit',
              style: theme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(
              'Pick an icon and a color, then give it a name.',
              style: theme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _controller,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              maxLength: 40,
              onSubmitted: (_) => _submit(),
              decoration: InputDecoration(
                labelText: 'Habit name',
                hintText: 'e.g. Stretch for 5 minutes',
                errorText: _error,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 4),
            Text('Icon', style: theme.labelLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _emojis.map((emoji) {
                return ChoiceChip(
                  label: Text(emoji, style: const TextStyle(fontSize: 20)),
                  selected: _emoji == emoji,
                  onSelected: (_) => setState(() => _emoji = emoji),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            Text('Color', style: theme.labelLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 14,
              runSpacing: 10,
              children: _colors.map((value) {
                final selected = _colorValue == value;
                return InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => setState(() => _colorValue = value),
                  child: Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: Color(value),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: selected ? scheme.onSurface : Colors.transparent,
                        width: 3,
                      ),
                    ),
                    child: selected
                        ? const Icon(Icons.check, color: Colors.white, size: 18)
                        : null,
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 22),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _submit,
                icon: const Icon(Icons.add),
                label: const Text('Add habit'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
