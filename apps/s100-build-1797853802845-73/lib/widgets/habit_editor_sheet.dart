import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';

class _IconOption {
  const _IconOption(this.label, this.icon);

  final String label;
  final IconData icon;
}

class _ColorOption {
  const _ColorOption(this.label, this.color);

  final String label;
  final Color color;
}

const List<_IconOption> _iconOptions = <_IconOption>[
  _IconOption('Walk', Icons.directions_walk_rounded),
  _IconOption('Water', Icons.water_drop_rounded),
  _IconOption('Read', Icons.menu_book_rounded),
  _IconOption('Stretch', Icons.self_improvement_rounded),
  _IconOption('Journal', Icons.edit_note_rounded),
  _IconOption('Sleep', Icons.bedtime_rounded),
  _IconOption('Workout', Icons.fitness_center_rounded),
  _IconOption('Garden', Icons.local_florist_rounded),
  _IconOption('Music', Icons.music_note_rounded),
  _IconOption('Coffee', Icons.coffee_rounded),
  _IconOption('Pet care', Icons.pets_rounded),
  _IconOption('Focus', Icons.center_focus_strong_rounded),
];

const List<_ColorOption> _colorOptions = <_ColorOption>[
  _ColorOption('Teal', Color(0xFF3D8B7D)),
  _ColorOption('Blue', Color(0xFF3A7CA5)),
  _ColorOption('Purple', Color(0xFF7A5BA6)),
  _ColorOption('Amber', Color(0xFFC77D2E)),
  _ColorOption('Rose', Color(0xFFB65A5A)),
  _ColorOption('Green', Color(0xFF4E7D45)),
];

Future<void> showHabitEditor(
  BuildContext context,
  HabitStore store, {
  Habit? habit,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: false,
    backgroundColor: Colors.transparent,
    builder: (BuildContext sheetContext) {
      final double keyboardInset = MediaQuery.viewInsetsOf(sheetContext).bottom;
      return Padding(
        padding: EdgeInsets.only(bottom: keyboardInset),
        child: DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.9,
          minChildSize: 0.55,
          maxChildSize: 0.96,
          builder: (BuildContext context, ScrollController scrollController) {
            return HabitEditorSheet(
              store: store,
              habit: habit,
              scrollController: scrollController,
            );
          },
        ),
      );
    },
  );
}

class HabitEditorSheet extends StatefulWidget {
  const HabitEditorSheet({
    super.key,
    required this.store,
    required this.scrollController,
    this.habit,
  });

  final HabitStore store;
  final Habit? habit;
  final ScrollController scrollController;

  @override
  State<HabitEditorSheet> createState() => _HabitEditorSheetState();
}

class _HabitEditorSheetState extends State<HabitEditorSheet> {
  late final TextEditingController _nameController;
  late IconData _icon;
  late Color _color;
  late HabitSchedule _schedule;
  String? _nameError;

  bool get _isEditing => widget.habit != null;

  @override
  void initState() {
    super.initState();
    final Habit? habit = widget.habit;
    _nameController = TextEditingController(text: habit?.name ?? '');
    _icon = habit?.icon ?? _iconOptions.first.icon;
    _color = habit?.color ?? _colorOptions.first.color;
    _schedule = habit?.schedule ?? HabitSchedule.everyDay;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _save() {
    final String name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _nameError = 'Give this habit a name');
      return;
    }

    HapticFeedback.mediumImpact();
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    if (_isEditing) {
      widget.store.updateHabit(
        widget.habit!,
        name: name,
        icon: _icon,
        color: _color,
        schedule: _schedule,
      );
    } else {
      widget.store.addHabit(
        name: name,
        icon: _icon,
        color: _color,
        schedule: _schedule,
      );
    }

    Navigator.of(context).pop();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(_isEditing ? 'Habit updated' : 'Habit added'),
        ),
      );
  }

  void _delete() {
    final Habit? habit = widget.habit;
    if (habit == null) {
      return;
    }

    HapticFeedback.mediumImpact();
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final ({Habit habit, int index})? removed =
        widget.store.removeHabit(habit.id);
    Navigator.of(context).pop();

    if (removed != null) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text('${habit.name} removed'),
            action: SnackBarAction(
              label: 'Undo',
              onPressed: () {
                widget.store.insertHabit(removed.habit, removed.index);
              },
            ),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return Material(
      color: scheme.surfaceContainerLow,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      clipBehavior: Clip.antiAlias,
      child: SingleChildScrollView(
        controller: widget.scrollController,
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: scheme.onSurfaceVariant.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        _isEditing ? 'Edit habit' : 'New habit',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _isEditing
                            ? 'Adjust the details and keep going.'
                            : 'Choose one small action you can repeat.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  tooltip: 'Close',
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Text(
              'Habit name',
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _nameController,
              autofocus: false,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              maxLength: 40,
              decoration: InputDecoration(
                hintText: 'e.g. Morning walk',
                errorText: _nameError,
                counterText: '',
              ),
              onChanged: (_) {
                if (_nameError != null) {
                  setState(() => _nameError = null);
                }
              },
              onSubmitted: (_) => _save(),
            ),
            const SizedBox(height: 22),
            Text(
              'Icon',
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: _iconOptions.map((_IconOption option) {
                return _IconChoice(
                  option: option,
                  selected: _icon == option.icon,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() => _icon = option.icon);
                  },
                );
              }).toList(growable: false),
            ),
            const SizedBox(height: 22),
            Text(
              'Repeat',
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: HabitSchedule.values.map((HabitSchedule schedule) {
                return ChoiceChip(
                  label: Text(schedule.label),
                  selected: _schedule == schedule,
                  onSelected: (_) {
                    HapticFeedback.selectionClick();
                    setState(() => _schedule = schedule);
                  },
                );
              }).toList(growable: false),
            ),
            const SizedBox(height: 22),
            Text(
              'Color',
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: _colorOptions.map((_ColorOption option) {
                return _ColorChoice(
                  option: option,
                  selected: _color == option.color,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() => _color = option.color);
                  },
                );
              }).toList(growable: false),
            ),
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _save,
                icon: Icon(
                  _isEditing ? Icons.check_rounded : Icons.add_rounded,
                ),
                label: Text(_isEditing ? 'Save changes' : 'Add habit'),
              ),
            ),
            if (_isEditing) ...<Widget>[
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: TextButton.icon(
                  onPressed: _delete,
                  style: TextButton.styleFrom(
                    foregroundColor: scheme.error,
                  ),
                  icon: const Icon(Icons.delete_outline_rounded),
                  label: const Text('Delete habit'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _IconChoice extends StatelessWidget {
  const _IconChoice({
    required this.option,
    required this.selected,
    required this.onTap,
  });

  final _IconOption option;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Tooltip(
      message: option.label,
      child: Semantics(
        button: true,
        selected: selected,
        label: option.label,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: selected
                  ? scheme.primaryContainer
                  : scheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: selected ? scheme.primary : Colors.transparent,
                width: 2,
              ),
            ),
            alignment: Alignment.center,
            child: Icon(
              option.icon,
              color: selected
                  ? scheme.onPrimaryContainer
                  : scheme.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}

class _ColorChoice extends StatelessWidget {
  const _ColorChoice({
    required this.option,
    required this.selected,
    required this.onTap,
  });

  final _ColorOption option;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final Color checkColor =
        ThemeData.estimateBrightnessForColor(option.color) == Brightness.dark
            ? Colors.white
            : Colors.black87;

    return Semantics(
      button: true,
      selected: selected,
      label: option.label,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: option.color,
            shape: BoxShape.circle,
            border: Border.all(
              color: selected ? scheme.onSurface : Colors.transparent,
              width: 3,
            ),
          ),
          alignment: Alignment.center,
          child: selected
              ? Icon(Icons.check_rounded, color: checkColor, size: 22)
              : null,
        ),
      ),
    );
  }
}
