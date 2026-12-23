import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme.dart';

const List<String> kEmojiChoices = [
  '💧',
  '🏃',
  '📚',
  '🧘',
  '🥗',
  '😴',
  '🧹',
  '💊',
  '✍️',
  '🌱',
];

/// Opens the add/edit habit sheet. One sheet, one detent, never nested.
Future<void> showHabitSheet(
  BuildContext context,
  HabitStore store, {
  Habit? habit,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: Theme.of(context).colorScheme.surfaceContainerHigh,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (sheetContext) {
      final media = MediaQuery.of(sheetContext);
      return Padding(
        padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: media.size.height * 0.9),
          child: HabitForm(store: store, habit: habit),
        ),
      );
    },
  );
}

class HabitForm extends StatefulWidget {
  const HabitForm({super.key, required this.store, this.habit});

  final HabitStore store;
  final Habit? habit;

  @override
  State<HabitForm> createState() => _HabitFormState();
}

class _HabitFormState extends State<HabitForm> {
  late final TextEditingController _nameController;
  late String _emoji;
  late int _colorValue;
  late Set<int> _days;
  bool _showNameError = false;
  bool _showDaysError = false;

  bool get _isEditing => widget.habit != null;

  @override
  void initState() {
    super.initState();
    final habit = widget.habit;
    _nameController = TextEditingController(text: habit?.name ?? '');
    _emoji = habit?.emoji ?? kEmojiChoices.first;
    _colorValue = habit?.colorValue ?? kHabitPalette.first;
    _days = habit == null
        ? {for (var day = 1; day <= 7; day++) day}
        : Set<int>.from(habit.days);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _save() {
    final name = _nameController.text.trim();
    final nameInvalid = name.isEmpty;
    final daysInvalid = _days.isEmpty;
    setState(() {
      _showNameError = nameInvalid;
      _showDaysError = daysInvalid;
    });
    if (nameInvalid || daysInvalid) {
      HapticFeedback.selectionClick();
      return;
    }

    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final sortedDays = _days.toList()..sort();
    final String confirmation;

    if (_isEditing) {
      widget.store.updateHabit(
        widget.habit!.id,
        name: name,
        emoji: _emoji,
        colorValue: _colorValue,
        days: sortedDays.toSet(),
      );
      confirmation = 'Updated "$name"';
    } else {
      widget.store.addHabit(
        name: name,
        emoji: _emoji,
        colorValue: _colorValue,
        days: sortedDays.toSet(),
      );
      confirmation = 'Added "$name" to your checklist';
    }

    HapticFeedback.lightImpact();
    navigator.pop();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(confirmation)));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            _isEditing ? 'Edit habit' : 'New habit',
            style: theme.textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(
            'Give it a short name, pick a symbol, then choose the days it repeats.',
            style: theme.textTheme.bodyMedium
                ?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 20),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 56,
                height: 56,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: habitTint(Color(_colorValue), scheme),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Text(
                  _emoji,
                  style: const TextStyle(fontSize: 28),
                  textScaler: TextScaler.noScaling,
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: TextField(
                  controller: _nameController,
                  autofocus: !_isEditing,
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.done,
                  maxLength: 40,
                  onChanged: (_) {
                    if (_showNameError) {
                      setState(() => _showNameError = false);
                    }
                  },
                  onSubmitted: (_) => _save(),
                  decoration: InputDecoration(
                    labelText: 'Habit name',
                    hintText: 'e.g. Drink water',
                    counterText: '',
                    errorText: _showNameError
                        ? 'Give your habit a name'
                        : null,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text('Symbol', style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final emoji in kEmojiChoices)
                _EmojiChoice(
                  emoji: emoji,
                  selected: emoji == _emoji,
                  accent: habitAccent(Color(_colorValue), scheme),
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() => _emoji = emoji);
                  },
                ),
            ],
          ),
          const SizedBox(height: 20),
          Text('Color', style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var i = 0; i < kHabitPalette.length; i++)
                _ColorChoice(
                  value: kHabitPalette[i],
                  label: kHabitColorNames[i],
                  selected: kHabitPalette[i] == _colorValue,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() => _colorValue = kHabitPalette[i]);
                  },
                ),
            ],
          ),
          const SizedBox(height: 20),
          Text('Repeat', style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var day = 1; day <= 7; day++)
                FilterChip(
                  label: Text(kWeekdayShort[day - 1]),
                  selected: _days.contains(day),
                  onSelected: (selected) {
                    HapticFeedback.selectionClick();
                    setState(() {
                      if (selected) {
                        _days.add(day);
                      } else {
                        _days.remove(day);
                      }
                      if (_days.isNotEmpty) _showDaysError = false;
                    });
                  },
                ),
            ],
          ),
          if (_showDaysError) ...[
            const SizedBox(height: 8),
            Text(
              'Pick at least one day',
              style: theme.textTheme.bodySmall?.copyWith(color: scheme.error),
            ),
          ],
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
                flex: 2,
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
  }
}

class _EmojiChoice extends StatelessWidget {
  const _EmojiChoice({
    required this.emoji,
    required this.selected,
    required this.accent,
    required this.onTap,
  });

  final String emoji;
  final bool selected;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      label: 'Symbol $emoji',
      child: Material(
        color: selected
            ? Color.alphaBlend(accent.withValues(alpha: 0.18),
                scheme.surfaceContainerHighest)
            : scheme.surfaceContainerHighest,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: selected ? accent : Colors.transparent,
            width: 2,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            width: 48,
            height: 48,
            child: Center(
              child: Text(
                emoji,
                style: const TextStyle(fontSize: 22),
                textScaler: TextScaler.noScaling,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ColorChoice extends StatelessWidget {
  const _ColorChoice({
    required this.value,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final int value;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final accent = habitAccent(Color(value), scheme);
    return Semantics(
      button: true,
      selected: selected,
      label: '$label color',
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 48,
          height: 48,
          child: Center(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOut,
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: accent,
                shape: BoxShape.circle,
                boxShadow: selected
                    ? [
                        BoxShadow(
                          color: scheme.onSurface,
                          blurRadius: 0,
                          spreadRadius: 3,
                        ),
                      ]
                    : null,
              ),
              child: selected
                  ? Icon(Icons.check_rounded,
                      size: 20, color: onHabitAccent(accent))
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}
