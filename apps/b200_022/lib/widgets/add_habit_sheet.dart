import 'package:flutter/material.dart';

class AddHabitSheet extends StatefulWidget {
  const AddHabitSheet({super.key, required this.onSubmit});

  final void Function(String name, String emoji, int colorValue) onSubmit;

  @override
  State<AddHabitSheet> createState() => _AddHabitSheetState();
}

class _AddHabitSheetState extends State<AddHabitSheet> {
  static const List<String> _emojis = <String>[
    '💧',
    '📚',
    '🏋️',
    '🧘',
    '✍️',
    '🥗',
    '😴',
    '🎯',
    '🎸',
    '🌱',
    '🚶',
    '🧹',
  ];
  static const List<int> _colors = <int>[
    0xFF6C63FF,
    0xFF4FC3F7,
    0xFF81C784,
    0xFFFFB74D,
    0xFFE57373,
    0xFF9575CD,
    0xFF4DB6AC,
    0xFFF06292,
  ];

  final TextEditingController _controller = TextEditingController();
  String _emoji = _emojis.first;
  int _color = _colors.first;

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
    widget.onSubmit(name, _emoji, _color);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + bottomInset),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'New habit',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Pick an icon, choose a color, and name your habit.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _controller,
            autofocus: true,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _submit(),
            decoration: InputDecoration(
              labelText: 'Habit name',
              hintText: 'e.g. Stretch for 5 minutes',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text('Icon', style: theme.textTheme.labelLarge),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              for (final emoji in _emojis)
                ChoiceChip(
                  label: Text(emoji, style: const TextStyle(fontSize: 20)),
                  selected: emoji == _emoji,
                  showCheckmark: false,
                  selectedColor: Color(_color).withValues(alpha: 0.3),
                  onSelected: (_) => setState(() => _emoji = emoji),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Text('Color', style: theme.textTheme.labelLarge),
          const SizedBox(height: 8),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: <Widget>[
              for (final color in _colors)
                GestureDetector(
                  onTap: () => setState(() => _color = color),
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: Color(color),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: color == _color
                            ? scheme.onSurface
                            : Colors.transparent,
                        width: 2,
                      ),
                    ),
                    child: color == _color
                        ? const Icon(Icons.check, size: 18, color: Colors.white)
                        : null,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _submit,
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: const Text('Add habit'),
            ),
          ),
        ],
      ),
    );
  }
}
