import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/habit_store.dart';

Future<void> showAddHabitSheet(BuildContext context, HabitStore store) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) {
      final scheme = Theme.of(sheetContext).colorScheme;
      return DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.72,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        builder: (context, scrollController) {
          return Container(
            decoration: BoxDecoration(
              color: scheme.surfaceContainerLow,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(28),
              ),
            ),
            child: AddHabitSheet(
              store: store,
              scrollController: scrollController,
            ),
          );
        },
      );
    },
  );
}

class AddHabitSheet extends StatefulWidget {
  const AddHabitSheet({
    super.key,
    required this.store,
    this.scrollController,
  });

  final HabitStore store;
  final ScrollController? scrollController;

  @override
  State<AddHabitSheet> createState() => _AddHabitSheetState();
}

class _AddHabitSheetState extends State<AddHabitSheet> {
  static const List<String> _emojis = <String>[
    '💧',
    '🚶',
    '📖',
    '🌿',
    '🧘',
    '🏃',
    '🥗',
    '😴',
    '✍️',
    '🎯',
    '🎵',
    '☀️',
  ];

  final TextEditingController _controller = TextEditingController();
  String _selectedEmoji = '💧';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _controller.text.trim();
    if (name.isEmpty) return;
    HapticFeedback.mediumImpact();
    widget.store.addHabit(name, _selectedEmoji);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final canSubmit = _controller.text.trim().isNotEmpty;
    final keyboardInset = MediaQuery.viewInsetsOf(context).bottom;

    return ListView(
      controller: widget.scrollController,
      padding: EdgeInsets.fromLTRB(24, 12, 24, 24 + keyboardInset),
      children: <Widget>[
        Center(
          child: Container(
            width: 32,
            height: 4,
            decoration: BoxDecoration(
              color: scheme.onSurfaceVariant.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text('New habit', style: theme.textTheme.headlineSmall),
        const SizedBox(height: 6),
        Text(
          'Small steps count. Give it a clear name.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 20),
        TextField(
          controller: _controller,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.done,
          maxLength: 40,
          onChanged: (_) => setState(() {}),
          onSubmitted: (_) => _submit(),
          decoration: const InputDecoration(
            labelText: 'Habit name',
            hintText: 'e.g. Drink a glass of water',
            counterText: '',
          ),
        ),
        const SizedBox(height: 20),
        Text('Pick an icon', style: theme.textTheme.titleSmall),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _emojis.map((emoji) {
            final selected = emoji == _selectedEmoji;
            return ChoiceChip(
              label: Text(emoji, style: const TextStyle(fontSize: 20)),
              selected: selected,
              onSelected: (_) {
                HapticFeedback.selectionClick();
                setState(() => _selectedEmoji = emoji);
              },
            );
          }).toList(),
        ),
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: canSubmit ? _submit : null,
          icon: const Icon(Icons.add_rounded),
          label: const Text('Add habit'),
        ),
        const SizedBox(height: 10),
        Text(
          'You can check it off right away on the Today tab.',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
