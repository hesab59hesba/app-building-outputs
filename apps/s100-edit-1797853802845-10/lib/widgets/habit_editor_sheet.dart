import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme/app_theme.dart';

const List<IconData> habitIconChoices = <IconData>[
  Icons.self_improvement,
  Icons.directions_walk,
  Icons.water_drop_outlined,
  Icons.bedtime_outlined,
  Icons.menu_book_outlined,
  Icons.fitness_center,
  Icons.spa_outlined,
  Icons.edit_note_outlined,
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
    backgroundColor: Theme.of(context).colorScheme.surfaceContainerLow,
    builder: (BuildContext sheetContext) {
      final double keyboardInset = MediaQuery.viewInsetsOf(sheetContext).bottom;
      return Padding(
        padding: EdgeInsets.only(bottom: keyboardInset),
        child: DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.84,
          minChildSize: 0.58,
          maxChildSize: 0.96,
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

class HabitEditorSheet extends StatefulWidget {
  const HabitEditorSheet({
    super.key,
    required this.store,
    required this.scrollController,
    this.habit,
  });

  final HabitStore store;
  final ScrollController scrollController;
  final Habit? habit;

  @override
  State<HabitEditorSheet> createState() => _HabitEditorSheetState();
}

class _HabitEditorSheetState extends State<HabitEditorSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late IconData _selectedIcon;
  late int _selectedTone;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.habit?.name ?? '');
    _selectedIcon = widget.habit?.icon ?? habitIconChoices.first;
    _selectedTone = widget.habit?.toneIndex ?? 0;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    final String name = _nameController.text.trim();
    HapticFeedback.mediumImpact();
    if (widget.habit == null) {
      widget.store.addHabit(
        name: name,
        icon: _selectedIcon,
        toneIndex: _selectedTone,
      );
    } else {
      widget.store.updateHabit(
        widget.habit!,
        name: name,
        icon: _selectedIcon,
        toneIndex: _selectedTone,
      );
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool editing = widget.habit != null;

    return ListView(
      controller: widget.scrollController,
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      children: <Widget>[
        Text(
          editing ? 'Edit habit' : 'New habit',
          style: textTheme.headlineSmall,
        ),
        const SizedBox(height: 8),
        Text(
          'Choose one small action you can repeat tomorrow.',
          style: textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 24),
        Form(
          key: _formKey,
          child: TextFormField(
            controller: _nameController,
            autofocus: !editing,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.done,
            maxLength: 48,
            decoration: const InputDecoration(
              labelText: 'Habit name',
              hintText: 'e.g. Take a 10-minute walk',
            ),
            validator: (String? value) {
              if (value == null || value.trim().isEmpty) {
                return 'Give your habit a short name';
              }
              return null;
            },
            onFieldSubmitted: (String _) => _save(),
          ),
        ),
        const SizedBox(height: 20),
        Text('Pick an icon', style: textTheme.titleSmall),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: List<Widget>.generate(habitIconChoices.length, (int index) {
            final IconData icon = habitIconChoices[index];
            return _IconChoice(
              icon: icon,
              selected: _selectedIcon == icon,
              index: index,
              onTap: () {
                HapticFeedback.selectionClick();
                setState(() => _selectedIcon = icon);
              },
            );
          }),
        ),
        const SizedBox(height: 24),
        Text('Pick a color', style: textTheme.titleSmall),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: List<Widget>.generate(4, (int index) {
            return _ColorChoice(
              index: index,
              selected: _selectedTone == index,
              onTap: () {
                HapticFeedback.selectionClick();
                setState(() => _selectedTone = index);
              },
            );
          }),
        ),
        const SizedBox(height: 28),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: _save,
            icon: Icon(
              editing ? Icons.check_rounded : Icons.add_rounded,
            ),
            label: Text(editing ? 'Save changes' : 'Add habit'),
          ),
        ),
      ],
    );
  }
}

class _IconChoice extends StatelessWidget {
  const _IconChoice({
    required this.icon,
    required this.selected,
    required this.index,
    required this.onTap,
  });

  final IconData icon;
  final bool selected;
  final int index;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return Semantics(
      button: true,
      selected: selected,
      label: 'Habit icon ${index + 1}',
      child: Material(
        color: selected ? scheme.primary : scheme.surfaceContainerHighest,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: 50,
            height: 50,
            child: Icon(
              icon,
              color: selected ? scheme.onPrimary : scheme.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}

class _ColorChoice extends StatelessWidget {
  const _ColorChoice({
    required this.index,
    required this.selected,
    required this.onTap,
  });

  final int index;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final Color tone = AppColors.habitTone(scheme, index);
    final Color onTone = AppColors.habitOnTone(scheme, index);

    return Semantics(
      button: true,
      selected: selected,
      label: 'Habit color ${index + 1}',
      child: Material(
        color: tone,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: selected ? scheme.primary : scheme.outlineVariant,
                width: selected ? 3 : 1,
              ),
            ),
            child: selected
                ? Icon(Icons.check_rounded, color: onTone)
                : const SizedBox.shrink(),
          ),
        ),
      ),
    );
  }
}
