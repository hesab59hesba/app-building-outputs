import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme.dart';

const List<String> emojiChoices = [
  '💧',
  '📚',
  '🏃',
  '🧘',
  '🥗',
  '🌙',
  '✍️',
  '🎧',
  '☀️',
  '💪',
  '🧹',
  '🫧',
];

class HabitDraft {
  const HabitDraft({
    required this.name,
    required this.emoji,
    required this.colorIndex,
  });

  final String name;
  final String emoji;
  final int colorIndex;
}

Future<void> showHabitEditor(
  BuildContext context, {
  required HabitStore store,
  Habit? habit,
}) async {
  final draft = await showModalBottomSheet<HabitDraft>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (sheetContext) => HabitEditorSheet(habit: habit),
  );
  if (draft == null) return;

  HapticFeedback.mediumImpact();
  if (habit == null) {
    store.addHabit(
      name: draft.name,
      emoji: draft.emoji,
      colorIndex: draft.colorIndex,
    );
  } else {
    store.updateHabit(
      habit,
      name: draft.name,
      emoji: draft.emoji,
      colorIndex: draft.colorIndex,
    );
  }
}

class HabitEditorSheet extends StatefulWidget {
  const HabitEditorSheet({super.key, this.habit});

  final Habit? habit;

  @override
  State<HabitEditorSheet> createState() => _HabitEditorSheetState();
}

class _HabitEditorSheetState extends State<HabitEditorSheet> {
  late final TextEditingController _nameController =
      TextEditingController(text: widget.habit?.name ?? '');
  late String _emoji = widget.habit?.emoji ?? emojiChoices.first;
  late int _colorIndex = widget.habit?.colorIndex ?? 0;

  bool get _isEditing => widget.habit != null;
  bool get _canSave => _nameController.text.trim().isNotEmpty;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_canSave) return;
    Navigator.of(context).pop(
      HabitDraft(
        name: _nameController.text.trim(),
        emoji: _emoji,
        colorIndex: _colorIndex,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final viewInsets = MediaQuery.viewInsetsOf(context);

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.only(bottom: viewInsets.bottom),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                _isEditing ? 'Edit habit' : 'New habit',
                style: textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                _isEditing
                    ? 'Adjust the name, symbol, or color.'
                    : 'Pick something small you can repeat each day.',
                style: textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _nameController,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.done,
                maxLength: 40,
                onChanged: (_) => setState(() {}),
                onSubmitted: (_) => _save(),
                decoration: const InputDecoration(
                  labelText: 'Habit name',
                  hintText: 'e.g. Drink a glass of water',
                  counterText: '',
                  prefixIcon: Icon(Icons.edit_outlined),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Symbol',
                style: textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final emoji in emojiChoices)
                    ChoiceChip(
                      label: Text(
                        emoji,
                        textScaler: TextScaler.noScaling,
                        style: const TextStyle(fontSize: 20, height: 1.2),
                      ),
                      tooltip: 'Choose $emoji',
                      selected: _emoji == emoji,
                      showCheckmark: false,
                      selectedColor: scheme.secondaryContainer,
                      backgroundColor: scheme.surfaceContainerHighest,
                      labelPadding: const EdgeInsets.symmetric(horizontal: 4),
                      side: BorderSide(
                        color: _emoji == emoji
                            ? scheme.primary
                            : Colors.transparent,
                        width: 2,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      onSelected: (_) {
                        HapticFeedback.selectionClick();
                        setState(() => _emoji = emoji);
                      },
                    ),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                'Color',
                style: textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 4,
                runSpacing: 8,
                children: [
                  for (var i = 0; i < habitPalette.length; i++)
                    Semantics(
                      button: true,
                      selected: _colorIndex == i,
                      label: 'Color ${i + 1}',
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setState(() => _colorIndex = i);
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: habitPalette[i],
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: _colorIndex == i
                                  ? scheme.onSurface
                                  : Colors.transparent,
                              width: 3,
                            ),
                          ),
                          child: _colorIndex == i
                              ? const Icon(
                                  Icons.check_rounded,
                                  color: Colors.white,
                                  size: 22,
                                )
                              : null,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: _canSave ? _save : null,
                      child: Text(_isEditing ? 'Save' : 'Add habit'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
