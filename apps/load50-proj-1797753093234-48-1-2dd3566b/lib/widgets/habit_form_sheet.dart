import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';

Future<void> showHabitFormSheet(
  BuildContext context,
  HabitStore store, {
  Habit? habit,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (sheetContext) {
      final keyboardInset = MediaQuery.viewInsetsOf(sheetContext).bottom;
      return Padding(
        padding: EdgeInsets.only(bottom: keyboardInset),
        child: DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.82,
          minChildSize: 0.55,
          maxChildSize: 0.95,
          snap: true,
          builder: (context, scrollController) {
            return HabitFormSheet(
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

class HabitFormSheet extends StatefulWidget {
  const HabitFormSheet({
    super.key,
    required this.store,
    required this.habit,
    required this.scrollController,
  });

  final HabitStore store;
  final Habit? habit;
  final ScrollController scrollController;

  @override
  State<HabitFormSheet> createState() => _HabitFormSheetState();
}

class _HabitFormSheetState extends State<HabitFormSheet> {
  late final TextEditingController _nameController;
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late IconData _selectedIcon;
  late Color _selectedColor;

  bool get _isEditing => widget.habit != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.habit?.name ?? '');
    _selectedIcon = widget.habit?.icon ?? habitIconChoices.first;
    _selectedColor = widget.habit?.color ?? habitColorChoices.first;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  String? _validateName(String? value) {
    final trimmed = (value ?? '').trim();
    if (trimmed.isEmpty) return 'Give your habit a short name.';
    if (trimmed.length > 40) return 'Keep the name to 40 characters or fewer.';
    if (widget.store.nameExists(trimmed, exceptId: widget.habit?.id)) {
      return 'You already track a habit with this name.';
    }
    return null;
  }

  void _submit() {
    final form = _formKey.currentState;
    if (form == null || !form.validate()) return;

    final name = _nameController.text.trim();
    final habit = widget.habit;
    if (habit == null) {
      widget.store.addHabit(
        name: name,
        icon: _selectedIcon,
        color: _selectedColor,
      );
    } else {
      widget.store.updateHabit(
        habit,
        name: name,
        icon: _selectedIcon,
        color: _selectedColor,
      );
    }

    HapticFeedback.mediumImpact();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Form(
      key: _formKey,
      child: ListView(
        controller: widget.scrollController,
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        children: <Widget>[
          Text(
            _isEditing ? 'Edit habit' : 'New habit',
            style: theme.textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(
            _isEditing
                ? 'Adjust the name, icon or accent. Your check-in history stays with it.'
                : 'Small, repeatable actions add up. Pick one you can do today.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 24),
          TextFormField(
            controller: _nameController,
            autofocus: !_isEditing,
            maxLength: 40,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.done,
            validator: _validateName,
            onFieldSubmitted: (_) => _submit(),
            decoration: const InputDecoration(
              labelText: 'Habit name',
              hintText: 'e.g. Walk after lunch',
              prefixIcon: Icon(Icons.edit_rounded),
            ),
          ),
          const SizedBox(height: 16),
          Text('Pick an icon', style: theme.textTheme.labelLarge),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: <Widget>[
              for (final icon in habitIconChoices)
                _IconChoice(
                  icon: icon,
                  selected: icon == _selectedIcon,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() => _selectedIcon = icon);
                  },
                ),
            ],
          ),
          const SizedBox(height: 24),
          Text('Choose an accent', style: theme.textTheme.labelLarge),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: <Widget>[
              for (var index = 0; index < habitColorChoices.length; index++)
                _ColorChoice(
                  color: habitColorChoices[index],
                  index: index,
                  selected: habitColorChoices[index] == _selectedColor,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(
                      () => _selectedColor = habitColorChoices[index],
                    );
                  },
                ),
            ],
          ),
          const SizedBox(height: 28),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _submit,
              icon: Icon(
                _isEditing ? Icons.check_rounded : Icons.add_rounded,
              ),
              label: Text(_isEditing ? 'Save changes' : 'Add habit'),
            ),
          ),
        ],
      ),
    );
  }
}

class _IconChoice extends StatelessWidget {
  const _IconChoice({
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Semantics(
      button: true,
      selected: selected,
      label: 'Choose icon',
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            color: selected
                ? scheme.primaryContainer
                : scheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? scheme.primary : scheme.outlineVariant,
              width: selected ? 2 : 1,
            ),
          ),
          alignment: Alignment.center,
          child: Icon(
            icon,
            color: selected ? scheme.onPrimaryContainer : scheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

class _ColorChoice extends StatelessWidget {
  const _ColorChoice({
    required this.color,
    required this.index,
    required this.selected,
    required this.onTap,
  });

  final Color color;
  final int index;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final checkColor =
        color.computeLuminance() > 0.55 ? Colors.black : Colors.white;

    return Semantics(
      button: true,
      selected: selected,
      label: 'Accent color ${index + 1}',
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: 48,
          height: 48,
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: selected ? scheme.primary : Colors.transparent,
              width: 3,
            ),
          ),
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color,
            ),
            alignment: Alignment.center,
            child: selected
                ? Icon(Icons.check_rounded, size: 20, color: checkColor)
                : null,
          ),
        ),
      ),
    );
  }
}
