import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../utils/formatters.dart';
import 'habit_visuals.dart';

/// Icons offered in the habit editor.
const List<({IconData icon, String label})> habitIconOptions =
    <({IconData icon, String label})>[
  (icon: Icons.self_improvement_rounded, label: 'Mindfulness'),
  (icon: Icons.water_drop_rounded, label: 'Water'),
  (icon: Icons.menu_book_rounded, label: 'Reading'),
  (icon: Icons.directions_walk_rounded, label: 'Walking'),
  (icon: Icons.fitness_center_rounded, label: 'Fitness'),
  (icon: Icons.bedtime_rounded, label: 'Sleep'),
  (icon: Icons.restaurant_rounded, label: 'Meals'),
  (icon: Icons.brush_rounded, label: 'Creative'),
  (icon: Icons.music_note_rounded, label: 'Music'),
  (icon: Icons.spa_rounded, label: 'Calm'),
];

/// Tonal accent colors that stay legible on light and dark surfaces.
const List<({Color color, String label})> habitColorOptions =
    <({Color color, String label})>[
  (color: Color(0xFF00796B), label: 'Teal'),
  (color: Color(0xFF2F6BB3), label: 'Blue'),
  (color: Color(0xFF6750A4), label: 'Violet'),
  (color: Color(0xFFA86400), label: 'Amber'),
  (color: Color(0xFFA23F7A), label: 'Berry'),
];

/// Opens the add or edit habit sheet using draggable detents.
Future<void> showHabitEditor(
  BuildContext context, {
  required HabitStore store,
  Habit? habit,
}) {
  final ThemeData theme = Theme.of(context);
  final ColorScheme scheme = theme.colorScheme;

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: scheme.surfaceContainerLow,
    barrierColor: scheme.scrim.withValues(alpha: 0.45),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    clipBehavior: Clip.antiAlias,
    builder: (BuildContext sheetContext) {
      final double keyboardInset = MediaQuery.viewInsetsOf(sheetContext).bottom;
      return Padding(
        padding: EdgeInsets.only(bottom: keyboardInset),
        child: DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.92,
          minChildSize: 0.56,
          maxChildSize: 0.94,
          snap: true,
          snapSizes: const <double>[0.66, 0.92],
          builder: (
            BuildContext context,
            ScrollController scrollController,
          ) {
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

/// Form contents for adding or editing a habit.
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
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late Set<int> _days;
  late IconData _icon;
  late Color _color;
  bool _daysError = false;

  bool get _isEditing => widget.habit != null;

  @override
  void initState() {
    super.initState();
    final Habit? habit = widget.habit;
    _nameController = TextEditingController(text: habit?.name ?? '');
    _days = <int>{
      ...(habit?.days ?? const <int>{1, 2, 3, 4, 5, 6, 7})
    };
    _icon = habit?.icon ?? habitIconOptions.first.icon;
    _color = habit?.color ?? habitColorOptions.first.color;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _toggleDay(int day, bool selected) {
    HapticFeedback.selectionClick();
    setState(() {
      if (selected) {
        _days.add(day);
      } else {
        _days.remove(day);
      }
      _daysError = _days.isEmpty;
    });
  }

  void _selectIcon(IconData icon) {
    HapticFeedback.selectionClick();
    setState(() => _icon = icon);
  }

  void _selectColor(Color color) {
    HapticFeedback.selectionClick();
    setState(() => _color = color);
  }

  void _submit() {
    final bool formValid = _formKey.currentState?.validate() ?? false;
    final bool daysValid = _days.isNotEmpty;
    if (!daysValid) {
      setState(() => _daysError = true);
    }
    if (!formValid || !daysValid) {
      return;
    }

    final String name = _nameController.text.trim();
    final HabitStore store = widget.store;
    final Habit? habit = widget.habit;
    if (habit == null) {
      store.addHabit(name: name, icon: _icon, color: _color, days: _days);
    } else {
      store.updateHabit(
        habit.id,
        name: name,
        icon: _icon,
        color: _color,
        days: _days,
      );
    }

    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    HapticFeedback.mediumImpact();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(habit == null ? 'Habit added' : 'Changes saved'),
        ),
      );
  }

  Future<void> _confirmDelete() async {
    final Habit? habit = widget.habit;
    if (habit == null) {
      return;
    }
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          icon: Icon(Icons.delete_outline_rounded, color: scheme.error),
          title: const Text('Delete this habit?'),
          content: Text(
            'This removes "${habit.name}" and its check-in history from this session.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Keep habit'),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: TextButton.styleFrom(foregroundColor: scheme.error),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
    if (confirmed != true || !mounted) {
      return;
    }

    final HabitStore store = widget.store;
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final NavigatorState navigator = Navigator.of(context);
    navigator.pop();
    store.deleteHabit(habit.id);
    HapticFeedback.mediumImpact();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: const Text('Habit deleted'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () {
              store.undoDelete();
              HapticFeedback.selectionClick();
            },
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final double bottomInset = MediaQuery.paddingOf(context).bottom;

    return ListView(
      controller: widget.scrollController,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: EdgeInsets.fromLTRB(24, 4, 24, 16 + bottomInset),
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                _isEditing ? 'Edit habit' : 'New habit',
                style: theme.textTheme.headlineSmall,
              ),
            ),
            IconButton(
              tooltip: 'Close',
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.close_rounded),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          _isEditing
              ? 'Adjust the details that help this routine stick.'
              : 'Small, specific habits are easier to keep. What will you practice?',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 24),
        Form(
          key: _formKey,
          child: TextFormField(
            key: const Key('habit-name-field'),
            controller: _nameController,
            maxLength: 40,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.done,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            onFieldSubmitted: (_) => _submit(),
            decoration: const InputDecoration(
              labelText: 'Habit name',
              hintText: 'e.g. Read 10 pages',
              counterText: '',
            ),
            validator: (String? value) {
              if (value == null || value.trim().isEmpty) {
                return 'Give your habit a name';
              }
              return null;
            },
          ),
        ),
        const SizedBox(height: 24),
        _SectionHeading(
          title: 'Repeat',
          trailing: scheduleCountLabel(_days),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            for (var day = 1; day <= 7; day++)
              _DayChip(
                day: day,
                selected: _days.contains(day),
                onSelected: (bool selected) => _toggleDay(day, selected),
              ),
          ],
        ),
        if (_daysError) ...<Widget>[
          const SizedBox(height: 8),
          Row(
            children: <Widget>[
              Icon(Icons.error_outline_rounded, size: 18, color: scheme.error),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Pick at least one day for this habit.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.error,
                  ),
                ),
              ),
            ],
          ),
        ],
        const SizedBox(height: 16),
        const _SectionHeading(title: 'Icon'),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            for (final option in habitIconOptions)
              _IconChoice(
                icon: option.icon,
                label: option.label,
                selected: _icon == option.icon,
                accent: _color,
                onTap: () => _selectIcon(option.icon),
              ),
          ],
        ),
        const SizedBox(height: 16),
        const _SectionHeading(title: 'Accent color'),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            for (final option in habitColorOptions)
              _ColorChoice(
                color: option.color,
                label: option.label,
                selected: _color == option.color,
                onTap: () => _selectColor(option.color),
              ),
          ],
        ),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            key: const Key('save-habit-button'),
            onPressed: _submit,
            icon: Icon(_isEditing ? Icons.check_rounded : Icons.add_rounded),
            label: Text(_isEditing ? 'Save changes' : 'Add habit'),
          ),
        ),
        if (_isEditing) ...<Widget>[
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _confirmDelete,
              style: OutlinedButton.styleFrom(
                foregroundColor: scheme.error,
                side: BorderSide(color: scheme.error.withValues(alpha: 0.55)),
              ),
              icon: const Icon(Icons.delete_outline_rounded),
              label: const Text('Delete habit'),
            ),
          ),
        ],
      ],
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.title, this.trailing});

  final String title;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: <Widget>[
        Text(title, style: theme.textTheme.titleMedium),
        if (trailing != null) ...<Widget>[
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              trailing!,
              textAlign: TextAlign.end,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _DayChip extends StatelessWidget {
  const _DayChip({
    required this.day,
    required this.selected,
    required this.onSelected,
  });

  final int day;
  final bool selected;
  final ValueChanged<bool> onSelected;

  @override
  Widget build(BuildContext context) {
    final String fullName = weekdayNames[day - 1];
    return Semantics(
      button: true,
      selected: selected,
      label: fullName,
      onTap: () => onSelected(!selected),
      child: ExcludeSemantics(
        child: Tooltip(
          message: fullName,
          child: FilterChip(
            label: Text(weekdayInitials[day - 1]),
            selected: selected,
            onSelected: onSelected,
            showCheckmark: true,
            materialTapTargetSize: MaterialTapTargetSize.padded,
          ),
        ),
      ),
    );
  }
}

class _IconChoice extends StatelessWidget {
  const _IconChoice({
    required this.icon,
    required this.label,
    required this.selected,
    required this.accent,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final Color accentForeground = habitAccent(accent, theme.brightness);

    return Semantics(
      button: true,
      selected: selected,
      label: '$label icon',
      onTap: onTap,
      child: ExcludeSemantics(
        child: Tooltip(
          message: label,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(18),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOut,
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: selected
                      ? habitTint(accent, theme.brightness)
                      : scheme.surfaceContainerHighest.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: selected
                        ? accentForeground
                        : scheme.outlineVariant.withValues(alpha: 0.6),
                    width: selected ? 2 : 1,
                  ),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: <Widget>[
                    Icon(
                      icon,
                      size: 26,
                      color:
                          selected ? accentForeground : scheme.onSurfaceVariant,
                    ),
                    if (selected)
                      Positioned(
                        top: 4,
                        right: 4,
                        child: Container(
                          width: 18,
                          height: 18,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: accentForeground,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.check_rounded,
                            size: 13,
                            color: scheme.surface,
                          ),
                        ),
                      ),
                  ],
                ),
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
    required this.color,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final Color color;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return Semantics(
      button: true,
      selected: selected,
      label: '$label accent color',
      onTap: onTap,
      child: ExcludeSemantics(
        child: Tooltip(
          message: label,
          child: Material(
            color: Colors.transparent,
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
                    width: 42,
                    height: 42,
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: selected ? scheme.onSurface : Colors.transparent,
                        width: 2.5,
                      ),
                    ),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: selected
                            ? const Icon(
                                Icons.check_rounded,
                                size: 22,
                                color: Colors.white,
                              )
                            : null,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
