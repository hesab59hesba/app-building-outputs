import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../theme/habit_palette.dart';

class HabitEditorSheet extends StatefulWidget {
  final Habit? existing;
  final int suggestedColorIndex;

  const HabitEditorSheet({
    super.key,
    this.existing,
    this.suggestedColorIndex = 0,
  });

  @override
  State<HabitEditorSheet> createState() => _HabitEditorSheetState();
}

class _HabitEditorSheetState extends State<HabitEditorSheet> {
  late final TextEditingController _titleController;
  late int _iconIndex;
  late int _colorIndex;
  late DayPart _dayPart;
  String? _errorText;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _titleController = TextEditingController(text: existing?.title ?? '');
    if (existing == null) {
      _iconIndex = 0;
      _colorIndex = widget.suggestedColorIndex % HabitPalette.count;
      _dayPart = DayPart.morning;
    } else {
      final iconIndex = habitIconChoices.indexWhere(
        (choice) => choice.icon == existing.icon,
      );
      _iconIndex = iconIndex < 0 ? 0 : iconIndex;
      _colorIndex = existing.colorIndex % HabitPalette.count;
      _dayPart = existing.dayPart;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  void _save() {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      HapticFeedback.selectionClick();
      setState(() => _errorText = 'Give this habit a short name');
      return;
    }
    HapticFeedback.lightImpact();
    Navigator.of(context).pop(
      HabitEditorResult.save(
        HabitDraft(
          title: title,
          icon: habitIconChoices[_iconIndex].icon,
          colorIndex: _colorIndex,
          dayPart: _dayPart,
        ),
      ),
    );
  }

  void _delete() {
    HapticFeedback.mediumImpact();
    Navigator.of(context).pop(const HabitEditorResult.delete());
  }

  void _cancel() {
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Material(
      color: scheme.surfaceContainerLow,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      clipBehavior: Clip.antiAlias,
      child: AnimatedPadding(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        padding:
            EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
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
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _isEditing ? 'Edit habit' : 'New habit',
                            style: text.headlineSmall?.copyWith(
                              color: scheme.onSurface,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _isEditing
                                ? 'Adjust the details so it fits your day.'
                                : 'Pick one small action to repeat each day.',
                            style: text.bodyMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      tooltip: 'Close',
                      onPressed: _cancel,
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: _titleController,
                  autofocus: !_isEditing,
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.done,
                  maxLength: 40,
                  onChanged: (_) {
                    if (_errorText != null) {
                      setState(() => _errorText = null);
                    }
                  },
                  onSubmitted: (_) => _save(),
                  decoration: InputDecoration(
                    labelText: 'Habit name',
                    hintText: 'e.g. Read before bed',
                    prefixIcon: const Icon(Icons.edit_outlined),
                    counterText: '',
                    errorText: _errorText,
                  ),
                ),
                const SizedBox(height: 20),
                _FieldLabel(
                  label: 'Icon',
                  hint: habitIconChoices[_iconIndex].label,
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (var i = 0; i < habitIconChoices.length; i++)
                      _IconOption(
                        choice: habitIconChoices[i],
                        selected: i == _iconIndex,
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setState(() => _iconIndex = i);
                        },
                      ),
                  ],
                ),
                const SizedBox(height: 22),
                _FieldLabel(
                  label: 'Color',
                  hint: HabitPalette.nameAt(_colorIndex),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 4,
                  runSpacing: 4,
                  children: [
                    for (var i = 0; i < HabitPalette.count; i++)
                      _ColorOption(
                        index: i,
                        selected: i == _colorIndex,
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setState(() => _colorIndex = i);
                        },
                      ),
                  ],
                ),
                const SizedBox(height: 22),
                const _FieldLabel(label: 'When', hint: 'Every day'),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final part in DayPart.values)
                      ChoiceChip(
                        label: Text(
                          part.label,
                          style: text.labelLarge?.copyWith(
                            color: _dayPart == part
                                ? scheme.onSecondaryContainer
                                : scheme.onSurface,
                            fontWeight: _dayPart == part
                                ? FontWeight.w700
                                : FontWeight.w600,
                          ),
                        ),
                        avatar: Icon(
                          part.icon,
                          size: 18,
                          color: _dayPart == part
                              ? scheme.onSecondaryContainer
                              : scheme.onSurfaceVariant,
                        ),
                        selected: _dayPart == part,
                        showCheckmark: false,
                        selectedColor: scheme.secondaryContainer,
                        backgroundColor: scheme.surfaceContainerHighest
                            .withValues(alpha: 0.55),
                        side: BorderSide(
                          color: _dayPart == part
                              ? Colors.transparent
                              : scheme.outlineVariant.withValues(alpha: 0.7),
                        ),
                        onSelected: (_) {
                          HapticFeedback.selectionClick();
                          setState(() => _dayPart = part);
                        },
                      ),
                  ],
                ),
                const SizedBox(height: 24),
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
                const SizedBox(height: 6),
                if (_isEditing)
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      TextButton.icon(
                        onPressed: _delete,
                        style: TextButton.styleFrom(
                          foregroundColor: scheme.error,
                        ),
                        icon:
                            const Icon(Icons.delete_outline_rounded, size: 20),
                        label: const Text('Delete habit'),
                      ),
                      TextButton(
                          onPressed: _cancel, child: const Text('Cancel')),
                    ],
                  )
                else
                  Center(
                    child: TextButton(
                      onPressed: _cancel,
                      child: const Text('Cancel'),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String label;
  final String? hint;

  const _FieldLabel({required this.label, this.hint});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Wrap(
      spacing: 8,
      runSpacing: 2,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          label,
          style: text.titleSmall?.copyWith(color: scheme.onSurface),
        ),
        if (hint != null)
          Text(
            hint!,
            style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
      ],
    );
  }
}

class _IconOption extends StatelessWidget {
  final HabitIconChoice choice;
  final bool selected;
  final VoidCallback onTap;

  const _IconOption({
    required this.choice,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Semantics(
      button: true,
      selected: selected,
      label: '${choice.label} icon',
      child: Tooltip(
        message: choice.label,
        excludeFromSemantics: true,
        child: Material(
          color: selected
              ? scheme.primary
              : scheme.surfaceContainerHighest.withValues(alpha: 0.7),
          shape: CircleBorder(
            side: BorderSide(
              color: selected
                  ? scheme.primary
                  : scheme.outlineVariant.withValues(alpha: 0.6),
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            customBorder: const CircleBorder(),
            child: SizedBox(
              width: 48,
              height: 48,
              child: Icon(
                choice.icon,
                size: 24,
                color: selected ? scheme.onPrimary : scheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ColorOption extends StatelessWidget {
  final int index;
  final bool selected;
  final VoidCallback onTap;

  const _ColorOption({
    required this.index,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final accent = HabitPalette.accentFor(context, index);
    final checkColor =
        ThemeData.estimateBrightnessForColor(accent) == Brightness.dark
            ? Colors.white
            : Colors.black;

    return Semantics(
      button: true,
      selected: selected,
      label: '${HabitPalette.nameAt(index)} color',
      child: Tooltip(
        message: HabitPalette.nameAt(index),
        excludeFromSemantics: true,
        child: Material(
          color: Colors.transparent,
          shape: const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            customBorder: const CircleBorder(),
            child: SizedBox(
              width: 48,
              height: 48,
              child: Center(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  width: 36,
                  height: 36,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: accent,
                    border: selected
                        ? Border.all(color: scheme.onSurface, width: 3)
                        : Border.all(
                            color: scheme.outlineVariant.withValues(alpha: 0.6),
                          ),
                  ),
                  child: selected
                      ? Icon(Icons.check_rounded, size: 20, color: checkColor)
                      : null,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
