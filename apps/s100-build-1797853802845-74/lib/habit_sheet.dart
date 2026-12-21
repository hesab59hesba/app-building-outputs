import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../habit.dart';
import '../habit_store.dart';

Future<void> showHabitSheet(
  BuildContext context,
  HabitStore store, {
  Habit? habit,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    builder: (BuildContext sheetContext) => _HabitSheet(store: store, habit: habit),
  );
}

class _HabitSheet extends StatefulWidget {
  const _HabitSheet({required this.store, this.habit});

  final HabitStore store;
  final Habit? habit;

  @override
  State<_HabitSheet> createState() => _HabitSheetState();
}

class _HabitSheetState extends State<_HabitSheet> {
  late final TextEditingController _controller;
  late IconData _icon;
  late int _color;
  bool _valid = false;

  bool get _isEditing => widget.habit != null;

  @override
  void initState() {
    super.initState();
    final habit = widget.habit;
    _controller = TextEditingController(text: habit?.name ?? '');
    _icon = habit?.icon ?? kHabitIcons.first;
    _color = habit?.colorValue ?? kHabitColors.first;
    _valid = _controller.text.trim().isNotEmpty;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    final name = _controller.text.trim();
    if (name.isEmpty) return;
    if (_isEditing) {
      widget.store.updateHabit(widget.habit!, name, _icon, _color);
    } else {
      widget.store.addHabit(name, _icon, _color);
    }
    HapticFeedback.mediumImpact();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              _isEditing ? 'Edit habit' : 'New habit',
              style: theme.textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              _isEditing
                  ? 'Adjust the name, icon or color.'
                  : 'Small steps, repeated daily.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _controller,
              autofocus: !_isEditing,
              textCapitalization: TextCapitalization.sentences,
              maxLength: 40,
              textInputAction: TextInputAction.done,
              onChanged: (String value) {
                final valid = value.trim().isNotEmpty;
                if (valid != _valid) setState(() => _valid = valid);
              },
              onSubmitted: (_) => _valid ? _save() : null,
              decoration: const InputDecoration(
                labelText: 'Habit name',
                hintText: 'e.g. Stretch for five minutes',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            Text('Pick an icon', style: theme.textTheme.titleSmall),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: kHabitIcons.map((IconData icon) {
                final selected = icon == _icon;
                return Semantics(
                  label: 'Habit icon',
                  selected: selected,
                  button: true,
                  child: InkWell(
                    onTap: () {
                      HapticFeedback.selectionClick();
                      setState(() => _icon = icon);
                    },
                    borderRadius: BorderRadius.circular(16),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: selected
                            ? scheme.primary
                            : scheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Icon(
                        icon,
                        color: selected ? scheme.onPrimary : scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            Text('Accent color', style: theme.textTheme.titleSmall),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              children: kHabitColors.map((int value) {
                final selected = value == _color;
                final color = Color(value);
                return Semantics(
                  label: 'Accent color',
                  selected: selected,
                  button: true,
                  child: InkWell(
                    onTap: () {
                      HapticFeedback.selectionClick();
                      setState(() => _color = value);
                    },
                    customBorder: const CircleBorder(),
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: color,
                        border: Border.all(
                          color: selected ? scheme.onSurface : Colors.transparent,
                          width: 3,
                        ),
                      ),
                      child: selected
                          ? const Icon(Icons.check_rounded, color: Colors.white, size: 20)
                          : null,
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _valid ? _save : null,
                child: Text(_isEditing ? 'Save changes' : 'Add habit'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
