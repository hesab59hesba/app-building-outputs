import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/habit_store.dart';

Future<void> showAddHabitSheet(BuildContext context, HabitStore store) {
  final ColorScheme scheme = Theme.of(context).colorScheme;
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: scheme.surfaceContainerLow,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (BuildContext sheetContext) {
      return _AddHabitSheet(store: store);
    },
  );
}

class _AddHabitSheet extends StatefulWidget {
  const _AddHabitSheet({required this.store});

  final HabitStore store;

  @override
  State<_AddHabitSheet> createState() => _AddHabitSheetState();
}

class _AddHabitSheetState extends State<_AddHabitSheet> {
  static const List<String> _emojis = <String>[
    '✅',
    '💧',
    '🚶',
    '📖',
    '🏃',
    '🧘',
    '🥗',
    '😴',
  ];

  final TextEditingController _controller = TextEditingController();
  String _selectedEmoji = _emojis.first;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    final String name = _controller.text.trim();
    if (name.isEmpty) {
      return;
    }
    HapticFeedback.lightImpact();
    widget.store.addHabit(name: name, emoji: _selectedEmoji);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final double keyboardInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: keyboardInset),
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.72,
        minChildSize: 0.5,
        maxChildSize: 0.92,
        snap: true,
        snapSizes: const <double>[0.72, 0.92],
        builder: (BuildContext context, ScrollController scrollController) {
          return Column(
            children: <Widget>[
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.fromLTRB(24, 4, 24, 8),
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  children: <Widget>[
                    Text(
                      'New habit',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Choose a symbol and give your habit a short, clear name.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: <Widget>[
                        for (final String emoji in _emojis)
                          ChoiceChip(
                            label: Text(
                              emoji,
                              style: const TextStyle(fontSize: 20),
                            ),
                            selected: _selectedEmoji == emoji,
                            onSelected: (_) {
                              HapticFeedback.selectionClick();
                              setState(() => _selectedEmoji = emoji);
                            },
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _controller,
                      textCapitalization: TextCapitalization.sentences,
                      textInputAction: TextInputAction.done,
                      onChanged: (_) => setState(() {}),
                      onSubmitted: (_) => _save(),
                      decoration: const InputDecoration(
                        labelText: 'Habit name',
                        hintText: 'e.g. Stretch for five minutes',
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _controller.text.trim().isEmpty ? null : _save,
                    icon: const Icon(Icons.check_rounded),
                    label: const Text('Save habit'),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
