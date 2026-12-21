import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/app_state_scope.dart';

const List<String> habitEmojis = [
  '💧',
  '🏃',
  '📖',
  '🧘',
  '😴',
  '🥗',
  '💪',
  '✍️',
  '🎯',
  '🌿',
];

const List<Color> habitColors = [
  Color(0xFF3C7A8C),
  Color(0xFF7B6BA8),
  Color(0xFF5C8A5A),
  Color(0xFFB06A4E),
  Color(0xFF8A6D3B),
  Color(0xFF9C5A7A),
];

Future<void> openHabitEditor(BuildContext context, {Habit? habit}) {
  final scheme = Theme.of(context).colorScheme;
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: scheme.surfaceContainerLow,
    clipBehavior: Clip.antiAlias,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (sheetContext) => Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
      ),
      child: HabitEditorSheet(habit: habit),
    ),
  );
}

class HabitEditorSheet extends StatefulWidget {
  const HabitEditorSheet({super.key, this.habit});

  final Habit? habit;

  @override
  State<HabitEditorSheet> createState() => _HabitEditorSheetState();
}

class _HabitEditorSheetState extends State<HabitEditorSheet> {
  late final TextEditingController _nameController;
  late String _emoji;
  late int _colorValue;
  String? _error;

  bool get _isEditing => widget.habit != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.habit?.name ?? '');
    _emoji = widget.habit?.emoji ?? habitEmojis.first;
    _colorValue = widget.habit?.colorValue ?? habitColors.first.toARGB32();
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _save() {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _error = 'Give this habit a short name.');
      return;
    }
    final state = AppStateScope.of(context);
    if (_isEditing) {
      state.updateHabit(
        widget.habit!,
        name: name,
        emoji: _emoji,
        colorValue: _colorValue,
      );
    } else {
      state.addHabit(name: name, emoji: _emoji, colorValue: _colorValue);
    }
    HapticFeedback.mediumImpact();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.82,
      minChildSize: 0.5,
      maxChildSize: 0.94,
      builder: (context, scrollController) {
        return SingleChildScrollView(
          controller: scrollController,
          padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                _isEditing ? 'Edit habit' : 'New habit',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Pick a small action you can repeat every day.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _nameController,
                autofocus: !_isEditing,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.done,
                onChanged: (_) {
                  if (_error != null) {
                    setState(() => _error = null);
                  }
                },
                onSubmitted: (_) => _save(),
                decoration: InputDecoration(
                  labelText: 'Habit name',
                  hintText: 'e.g. Drink a glass of water',
                  errorText: _error,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Icon',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final emoji in habitEmojis)
                    ChoiceChip(
                      label: Text(
                        emoji,
                        textScaler: TextScaler.noScaling,
                        style: const TextStyle(fontSize: 20),
                      ),
                      selected: _emoji == emoji,
                      showCheckmark: false,
                      onSelected: (_) => setState(() => _emoji = emoji),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                'Color',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  for (final color in habitColors)
                    _ColorChoice(
                      color: color,
                      selected: _colorValue == color.toARGB32(),
                      onTap: () =>
                          setState(() => _colorValue = color.toARGB32()),
                    ),
                ],
              ),
              const SizedBox(height: 28),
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
                      onPressed: _save,
                      child: Text(_isEditing ? 'Save changes' : 'Add habit'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ColorChoice extends StatelessWidget {
  const _ColorChoice({
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final onColor =
        ThemeData.estimateBrightnessForColor(color) == Brightness.dark
            ? Colors.white
            : Colors.black87;

    return Semantics(
      button: true,
      selected: selected,
      label: 'Habit color',
      child: InkResponse(
        onTap: onTap,
        radius: 28,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(
              color: selected ? scheme.onSurface : Colors.transparent,
              width: 3,
            ),
          ),
          child: selected
              ? Icon(Icons.check_rounded, color: onColor, size: 24)
              : null,
        ),
      ),
    );
  }
}
