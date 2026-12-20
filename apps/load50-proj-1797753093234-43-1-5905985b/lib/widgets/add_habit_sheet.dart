import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/habit_store.dart';

class AddHabitSheet extends StatefulWidget {
  AddHabitSheet({
    super.key,
    required this.store,
    required this.scrollController,
  });

  final HabitStore store;
  final ScrollController scrollController;

  static Future<void> show(BuildContext context, HabitStore store) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (BuildContext sheetContext) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
          ),
          child: DraggableScrollableSheet(
            expand: false,
            initialChildSize: 0.72,
            minChildSize: 0.5,
            maxChildSize: 0.92,
            snap: true,
            snapSizes: const <double>[0.72, 0.92],
            builder: (
              BuildContext context,
              ScrollController scrollController,
            ) {
              return AddHabitSheet(
                store: store,
                scrollController: scrollController,
              );
            },
          ),
        );
      },
    );
  }

  @override
  State<AddHabitSheet> createState() => _AddHabitSheetState();
}

class _AddHabitSheetState extends State<AddHabitSheet> {
  static const List<_EmojiChoice> _choices = <_EmojiChoice>[
    _EmojiChoice('💧', 'Drink water'),
    _EmojiChoice('📖', 'Read'),
    _EmojiChoice('🏃', 'Move'),
    _EmojiChoice('🧘', 'Meditate'),
    _EmojiChoice('🌿', 'Go outside'),
    _EmojiChoice('🎯', 'Practice'),
    _EmojiChoice('🥗', 'Eat well'),
    _EmojiChoice('😴', 'Sleep early'),
  ];

  final TextEditingController _nameController = TextEditingController();
  int _selectedEmoji = 0;

  bool get _canSubmit => _nameController.text.trim().isNotEmpty;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _submit() {
    final String name = _nameController.text.trim();
    if (name.isEmpty) {
      return;
    }
    final NavigatorState navigator = Navigator.of(context);
    HapticFeedback.mediumImpact();
    widget.store.addHabit(
      name: name,
      emoji: _choices[_selectedEmoji].emoji,
    );
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;

    return ListView(
      controller: widget.scrollController,
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 28),
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                'New habit',
                style: text.headlineSmall?.copyWith(color: scheme.onSurface),
              ),
            ),
            IconButton(
              onPressed: () => Navigator.of(context).pop(),
              tooltip: 'Close',
              icon: const Icon(Icons.close_rounded),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          'Pick a symbol and give it a short, clear name.',
          style: text.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 24),
        Text(
          'Symbol',
          style: text.labelLarge?.copyWith(color: scheme.onSurface),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            for (var i = 0; i < _choices.length; i++)
              ChoiceChip(
                label: Text(
                  _choices[i].emoji,
                  style: const TextStyle(fontSize: 22, height: 1.15),
                ),
                tooltip: _choices[i].label,
                selected: _selectedEmoji == i,
                showCheckmark: false,
                onSelected: (_) {
                  HapticFeedback.selectionClick();
                  setState(() => _selectedEmoji = i);
                },
                selectedColor: scheme.primaryContainer,
                backgroundColor: scheme.surfaceContainerHigh,
                side: BorderSide(
                  color: _selectedEmoji == i
                      ? scheme.primary
                      : scheme.outlineVariant,
                  width: _selectedEmoji == i ? 1.6 : 1,
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 6,
                  vertical: 8,
                ),
              ),
          ],
        ),
        const SizedBox(height: 24),
        TextField(
          controller: _nameController,
          autofocus: true,
          maxLength: 40,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.done,
          onChanged: (_) => setState(() {}),
          onSubmitted: (_) => _submit(),
          decoration: const InputDecoration(
            labelText: 'Habit name',
            hintText: 'e.g. Read 10 minutes',
            counterText: '',
            prefixIcon: Icon(Icons.edit_outlined),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'Small and specific habits are easier to keep.',
          style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: _canSubmit ? _submit : null,
            icon: const Icon(Icons.check_rounded),
            label: const Text('Add habit'),
          ),
        ),
      ],
    );
  }
}

class _EmojiChoice {
  const _EmojiChoice(this.emoji, this.label);

  final String emoji;
  final String label;
}
