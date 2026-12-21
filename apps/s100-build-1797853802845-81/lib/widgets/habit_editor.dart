import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../habit_store.dart';
import '../models.dart';

Future<void> showHabitEditor(
  BuildContext context,
  HabitStore store, {
  Habit? habit,
}) {
  final Size screen = MediaQuery.sizeOf(context);
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    enableDrag: false,
    showDragHandle: false,
    backgroundColor: Colors.transparent,
    elevation: 0,
    constraints: BoxConstraints(maxWidth: 640, maxHeight: screen.height),
    builder: (BuildContext sheetContext) {
      final double keyboard = MediaQuery.viewInsetsOf(sheetContext).bottom;
      return Padding(
        padding: EdgeInsets.only(bottom: keyboard),
        child: DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.9,
          minChildSize: 0.55,
          maxChildSize: 0.96,
          snap: true,
          snapSizes: const <double>[0.9],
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
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late int _iconIndex;
  late HabitTone _tone;

  bool get _isEditing => widget.habit != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.habit?.name ?? '');
    _iconIndex = widget.habit?.iconIndex ?? 0;
    _tone = widget.habit?.tone ?? HabitTone.indigo;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _save() {
    final FormState? form = _formKey.currentState;
    if (form == null || !form.validate()) {
      HapticFeedback.lightImpact();
      return;
    }

    final String name = _nameController.text.trim();
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final NavigatorState navigator = Navigator.of(context);

    if (_isEditing) {
      widget.store.updateHabit(
        widget.habit!.copyWith(
          name: name,
          iconIndex: _iconIndex,
          tone: _tone,
        ),
      );
    } else {
      widget.store.addHabit(
        name: name,
        iconIndex: _iconIndex,
        tone: _tone,
      );
    }

    HapticFeedback.mediumImpact();
    navigator.pop();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(_isEditing ? 'Habit updated' : 'Habit added'),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  Future<void> _delete() async {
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
            '"${habit.name}" and its check-in history will be removed.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Keep habit'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: scheme.error,
                foregroundColor: scheme.onError,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) {
      return;
    }

    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final NavigatorState navigator = Navigator.of(context);
    widget.store.deleteHabit(habit.id);
    HapticFeedback.mediumImpact();
    navigator.pop();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Habit deleted'),
          duration: Duration(seconds: 2),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final double bottomInset = MediaQuery.viewPaddingOf(context).bottom;

    return Material(
      color: scheme.surfaceContainerLow,
      clipBehavior: Clip.antiAlias,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: ListView(
        controller: widget.scrollController,
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: EdgeInsets.fromLTRB(24, 12, 24, 24 + bottomInset),
        children: <Widget>[
          Center(
            child: ExcludeSemantics(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: scheme.onSurfaceVariant.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  _isEditing ? 'Edit habit' : 'New habit',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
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
          const SizedBox(height: 16),
          Form(
            key: _formKey,
            child: TextFormField(
              key: const Key('habit-name-field'),
              controller: _nameController,
              autofocus: false,
              maxLength: 40,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _save(),
              decoration: const InputDecoration(
                labelText: 'Habit name',
                hintText: 'e.g. Drink 8 glasses',
                prefixIcon: Icon(Icons.edit_outlined),
              ),
              validator: (String? value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Give your habit a short name';
                }
                if (value.trim().length > 40) {
                  return 'Keep it to 40 characters or fewer';
                }
                return null;
              },
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Choose an icon',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children:
                List<Widget>.generate(kHabitIconOptions.length, (int index) {
              final HabitIconOption option = kHabitIconOptions[index];
              return _IconChoice(
                option: option,
                selected: _iconIndex == index,
                onTap: () {
                  HapticFeedback.selectionClick();
                  setState(() => _iconIndex = index);
                },
              );
            }),
          ),
          const SizedBox(height: 24),
          Text(
            'Pick a color',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children:
                List<Widget>.generate(HabitTone.values.length, (int index) {
              final HabitTone tone = HabitTone.values[index];
              return _ToneChoice(
                tone: tone,
                selected: _tone == tone,
                onTap: () {
                  HapticFeedback.selectionClick();
                  setState(() => _tone = tone);
                },
              );
            }),
          ),
          const SizedBox(height: 28),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              key: const Key('save-habit-button'),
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
                key: const Key('delete-habit-button'),
                onPressed: _delete,
                style: TextButton.styleFrom(foregroundColor: scheme.error),
                icon: const Icon(Icons.delete_outline_rounded),
                label: const Text('Delete habit'),
              ),
            ),
          ],
        ],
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

  final HabitIconOption option;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return Tooltip(
      message: option.label,
      excludeFromSemantics: true,
      child: Semantics(
        button: true,
        selected: selected,
        label: '${option.label} icon',
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOut,
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: selected
                  ? scheme.primaryContainer
                  : scheme.surfaceContainerHighest.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: selected ? scheme.primary : Colors.transparent,
                width: 2,
              ),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: <Widget>[
                Icon(
                  option.icon,
                  size: 24,
                  color: selected
                      ? scheme.onPrimaryContainer
                      : scheme.onSurfaceVariant,
                ),
                if (selected)
                  Positioned(
                    right: 4,
                    bottom: 4,
                    child: Container(
                      width: 16,
                      height: 16,
                      decoration: BoxDecoration(
                        color: scheme.primary,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.check_rounded,
                        size: 12,
                        color: scheme.onPrimary,
                      ),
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

class _ToneChoice extends StatelessWidget {
  const _ToneChoice({
    required this.tone,
    required this.selected,
    required this.onTap,
  });

  final HabitTone tone;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final Brightness brightness = theme.brightness;

    return Tooltip(
      message: tone.label,
      excludeFromSemantics: true,
      child: Semantics(
        button: true,
        selected: selected,
        label: '${tone.label} color',
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOut,
            width: 48,
            height: 48,
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: selected ? scheme.onSurface : Colors.transparent,
                width: 2,
              ),
            ),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: tone.container(brightness),
                shape: BoxShape.circle,
                border: Border.all(
                  color: tone.seed,
                  width: 1.5,
                ),
              ),
              child: selected
                  ? Icon(
                      Icons.check_rounded,
                      size: 20,
                      color: tone.onContainer(brightness),
                    )
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}
