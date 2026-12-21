import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';

const List<_IconOption> _iconOptions = [
  _IconOption(Icons.water_drop_rounded, 'Hydration'),
  _IconOption(Icons.menu_book_rounded, 'Reading'),
  _IconOption(Icons.directions_walk_rounded, 'Walking'),
  _IconOption(Icons.self_improvement_rounded, 'Mindfulness'),
  _IconOption(Icons.fitness_center_rounded, 'Exercise'),
  _IconOption(Icons.bedtime_rounded, 'Sleep'),
  _IconOption(Icons.brush_rounded, 'Creativity'),
  _IconOption(Icons.eco_rounded, 'Outdoors'),
];

const List<_ColorOption> _colorOptions = [
  _ColorOption(Color(0xFF2F7E6E), 'Teal'),
  _ColorOption(Color(0xFF5B6CB8), 'Indigo'),
  _ColorOption(Color(0xFFC06A3B), 'Amber'),
  _ColorOption(Color(0xFFB85C82), 'Rose'),
  _ColorOption(Color(0xFF8A5AA6), 'Violet'),
  _ColorOption(Color(0xFF4F7D3A), 'Fern'),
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
    showDragHandle: true,
    builder: (context) => HabitEditorSheet(store: store, habit: habit),
  );
}

class HabitEditorSheet extends StatefulWidget {
  const HabitEditorSheet({
    super.key,
    required this.store,
    this.habit,
  });

  final HabitStore store;
  final Habit? habit;

  @override
  State<HabitEditorSheet> createState() => _HabitEditorSheetState();
}

class _HabitEditorSheetState extends State<HabitEditorSheet> {
  late final TextEditingController _nameController = TextEditingController(
    text: widget.habit?.name ?? '',
  );
  late IconData _icon = widget.habit?.icon ?? _iconOptions.first.icon;
  late Color _color = widget.habit?.color ?? _colorOptions.first.color;
  String? _error;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _save() {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _error = 'Give your habit a short name.');
      return;
    }

    final messenger = ScaffoldMessenger.of(context);
    final isNew = widget.habit == null;
    if (isNew) {
      widget.store.addHabit(name: name, icon: _icon, color: _color);
    } else {
      widget.store.updateHabit(
        widget.habit!,
        name: name,
        icon: _icon,
        color: _color,
      );
    }

    HapticFeedback.mediumImpact();
    Navigator.of(context).pop();
    messenger.showSnackBar(
      SnackBar(content: Text(isNew ? 'Habit added' : 'Habit updated')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isNew = widget.habit == null;

    return AnimatedPadding(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOutCubic,
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              isNew ? 'New habit' : 'Edit habit',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Small steps, repeated daily.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _nameController,
              autofocus: isNew,
              maxLength: 40,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _save(),
              onChanged: (_) {
                if (_error != null) {
                  setState(() => _error = null);
                }
              },
              decoration: InputDecoration(
                labelText: 'Habit name',
                hintText: 'e.g. Stretch for five minutes',
                errorText: _error,
                counterText: '',
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Icon',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final option in _iconOptions)
                  _IconChoice(
                    option: option,
                    selected: option.icon == _icon,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      setState(() => _icon = option.icon);
                    },
                  ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              'Color',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final option in _colorOptions)
                  _ColorChoice(
                    option: option,
                    selected: option.color == _color,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      setState(() => _color = option.color);
                    },
                  ),
              ],
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _save,
              icon: Icon(
                isNew ? Icons.add_rounded : Icons.check_rounded,
              ),
              label: Text(isNew ? 'Add habit' : 'Save changes'),
            ),
            const SizedBox(height: 4),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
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
    final scheme = Theme.of(context).colorScheme;

    return Semantics(
      button: true,
      selected: selected,
      label: option.label,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            color: selected
                ? scheme.primaryContainer
                : scheme.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? scheme.primary : Colors.transparent,
              width: 2,
            ),
          ),
          child: Icon(
            option.icon,
            color: selected
                ? scheme.onPrimaryContainer
                : scheme.onSurfaceVariant,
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
    final scheme = Theme.of(context).colorScheme;

    return Semantics(
      button: true,
      selected: selected,
      label: option.label,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: option.color,
            shape: BoxShape.circle,
            border: Border.all(
              color: selected ? scheme.onSurface : Colors.transparent,
              width: 3,
            ),
          ),
          child: selected
              ? const Icon(
                  Icons.check_rounded,
                  size: 24,
                  color: Colors.white,
                )
              : null,
        ),
      ),
    );
  }
}

class _IconOption {
  const _IconOption(this.icon, this.label);

  final IconData icon;
  final String label;
}

class _ColorOption {
  const _ColorOption(this.color, this.label);

  final Color color;
  final String label;
}
