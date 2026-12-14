import 'package:flutter/material.dart';

/// Dialog for creating a new habit with a name and an emoji icon.
class AddHabitDialog extends StatefulWidget {
  const AddHabitDialog({super.key, required this.onAdd});

  final void Function(String name, String emoji) onAdd;

  @override
  State<AddHabitDialog> createState() => _AddHabitDialogState();
}

class _AddHabitDialogState extends State<AddHabitDialog> {
  static const List<String> _emojis = <String>[
    '\u{1F4A7}', // water
    '\u{1F4D6}', // book
    '\u{1F3C3}', // run
    '\u{1F9D8}', // meditate
    '\u{1F957}', // salad
    '\u{1F634}', // sleep
    '\u{1F9B7}', // tooth
    '\u{270D}\u{FE0F}', // writing
    '\u{1F3B8}', // guitar
    '\u{1F331}', // seedling
    '\u{1F9F9}', // clean
    '\u{1F6B6}', // walk
  ];

  final TextEditingController _controller = TextEditingController();
  String _selectedEmoji = _emojis.first;

  bool get _canSubmit => _controller.text.trim().isNotEmpty;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _controller.text.trim();
    if (name.isEmpty) {
      return;
    }
    widget.onAdd(name, _selectedEmoji);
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
              textInputAction: TextInputAction.done,
              decoration: const InputDecoration(
                labelText: 'Habit name',
                hintText: 'e.g. Walk 10,000 steps',
                border: OutlineInputBorder(),
              ),
              onChanged: (_) => setState(() {}),
              onSubmitted: (_) => _submit(),
            ),
            const SizedBox(height: 20),
            Text('Pick an icon', style: theme.textTheme.labelLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                for (final emoji in _emojis)
                  _EmojiChoice(
                    emoji: emoji,
                    selected: emoji == _selectedEmoji,
                    onTap: () => setState(() => _selectedEmoji = emoji),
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

class _EmojiChoice extends StatelessWidget {
  const _EmojiChoice({
    required this.emoji,
    required this.selected,
    required this.onTap,
  });

  final String emoji;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: selected ? colors.primaryContainer : colors.surfaceContainerHighest,
          border: Border.all(
            color: selected ? colors.primary : colors.outlineVariant,
            width: selected ? 2 : 1,
          ),
        ),
        child: Text(emoji, style: const TextStyle(fontSize: 22)),
      ),
    );
  }
}
