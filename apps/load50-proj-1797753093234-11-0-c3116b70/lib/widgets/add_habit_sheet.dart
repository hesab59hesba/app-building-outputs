import 'package:flutter/material.dart';

import '../habit_store.dart';

const List<IconData> habitIconChoices = <IconData>[
  Icons.water_drop_outlined,
  Icons.menu_book_outlined,
  Icons.directions_run,
  Icons.self_improvement,
  Icons.bedtime_outlined,
  Icons.brush_outlined,
  Icons.music_note_outlined,
  Icons.savings_outlined,
];

Future<void> showAddHabitSheet(BuildContext context, HabitStore store) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (context) => _AddHabitSheet(store: store),
  );
}

class _AddHabitSheet extends StatefulWidget {
  const _AddHabitSheet({required this.store});

  final HabitStore store;

  @override
  State<_AddHabitSheet> createState() => _AddHabitSheetState();
}

class _AddHabitSheetState extends State<_AddHabitSheet> {
  final TextEditingController _controller = TextEditingController();
  int _iconIndex = 0;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onTextChanged);
  }

  void _onTextChanged() {
    setState(() {});
  }

  @override
  void dispose() {
    _controller.removeListener(_onTextChanged);
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final String name = _controller.text.trim();
    if (name.isEmpty) {
      return;
    }
    widget.store.addHabit(name: name, icon: habitIconChoices[_iconIndex]);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool canSubmit = _controller.text.trim().isNotEmpty;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'New habit',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Pick something small enough to do today.',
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
              onSubmitted: (_) => _submit(),
              decoration: const InputDecoration(
                hintText: 'Habit name',
                counterText: '',
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Choose an icon',
              style: theme.textTheme.labelLarge?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var i = 0; i < habitIconChoices.length; i++)
                  Tooltip(
                    message: 'Habit icon ${i + 1}',
                    child: ChoiceChip(
                      label: Icon(habitIconChoices[i], size: 22),
                      selected: _iconIndex == i,
                      showCheckmark: false,
                      onSelected: (_) => setState(() => _iconIndex = i),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: canSubmit ? _submit : null,
              icon: const Icon(Icons.add),
              label: const Text('Add habit'),
            ),
          ],
        ),
      ),
    );
  }
}
