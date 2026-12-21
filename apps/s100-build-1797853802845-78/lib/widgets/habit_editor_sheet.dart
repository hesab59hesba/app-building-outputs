import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme/app_theme.dart';

Future<void> showHabitEditor(
  BuildContext context,
  HabitStore store, {
  Habit? habit,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: Theme.of(context).colorScheme.surfaceContainerLow,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (_) => HabitEditorSheet(store: store, habit: habit),
  );
}

class HabitEditorSheet extends StatefulWidget {
  const HabitEditorSheet({super.key, required this.store, this.habit});

  final HabitStore store;
  final Habit? habit;

  @override
  State<HabitEditorSheet> createState() => _HabitEditorSheetState();
}

class _HabitEditorSheetState extends State<HabitEditorSheet> {
  static const Map<String, String> _emojiChoices = {
    '💧': 'Water',
    '🚶': 'Walk',
    '📖': 'Read',
    '🧘': 'Meditate',
    '🏃': 'Run',
    '🥗': 'Eat well',
    '😴': 'Sleep',
    '✍️': 'Journal',
    '🎸': 'Practice',
    '🧹': 'Tidy up',
    '☀️': 'Morning light',
    '🙏': 'Gratitude',
  };

  late final TextEditingController _nameController;
  late String _emoji;
  late Color _color;
  bool _nameError = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.habit?.name ?? '');
    _emoji = widget.habit?.emoji ?? _emojiChoices.keys.first;
    _color = widget.habit?.color ?? kHabitColors.first;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _save() {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _nameError = true);
      return;
    }
    HapticFeedback.mediumImpact();
    if (widget.habit == null) {
      widget.store.addHabit(name: name, emoji: _emoji, color: _color);
    } else {
      widget.store.updateHabit(
        widget.habit!,
        name: name,
        emoji: _emoji,
        color: _color,
      );
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isEditing = widget.habit != null;

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.68,
        minChildSize: 0.45,
        maxChildSize: 0.92,
        builder: (context, scrollController) {
          return ListView(
            controller: scrollController,
            padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
            children: [
              Text(
                isEditing ? 'Edit habit' : 'New habit',
                style: textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Keep it small and specific so it is easy to repeat.',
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
                onChanged: (_) {
                  if (_nameError) setState(() => _nameError = false);
                },
                onSubmitted: (_) => _save(),
                decoration: InputDecoration(
                  labelText: 'Habit name',
                  hintText: 'e.g. Drink a glass of water',
                  counterText: '',
                  errorText: _nameError ? 'Give your habit a name' : null,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Pick an icon',
                style: textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final entry in _emojiChoices.entries)
                    ChoiceChip(
                      label: Text(
                        entry.key,
                        textScaler: TextScaler.noScaling,
                        style: const TextStyle(fontSize: 20),
                      ),
                      tooltip: entry.value,
                      selected: _emoji == entry.key,
                      showCheckmark: false,
                      selectedColor: scheme.primaryContainer,
                      onSelected: (_) {
                        HapticFeedback.selectionClick();
                        setState(() => _emoji = entry.key);
                      },
                    ),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                'Accent color',
                style: textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final color in kHabitColors)
                    Semantics(
                      button: true,
                      selected: color == _color,
                      label: 'Accent color ${kHabitColors.indexOf(color) + 1}',
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setState(() => _color = color);
                        },
                        child: Container(
                          width: 48,
                          height: 48,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: color == _color
                                  ? scheme.onSurface
                                  : Colors.transparent,
                              width: 2,
                            ),
                          ),
                          child: Container(
                            width: 36,
                            height: 36,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: color,
                              shape: BoxShape.circle,
                            ),
                            child: color == _color
                                ? Icon(
                                    Icons.check_rounded,
                                    size: 20,
                                    color: color.computeLuminance() > 0.5
                                        ? Colors.black87
                                        : Colors.white,
                                  )
                                : null,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: _save,
                icon: Icon(
                  isEditing ? Icons.check_rounded : Icons.add_rounded,
                ),
                label: Text(isEditing ? 'Save changes' : 'Add habit'),
              ),
              const SizedBox(height: 4),
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancel'),
              ),
            ],
          );
        },
      ),
    );
  }
}
