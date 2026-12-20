import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_tracker.dart';
import '../utils/dates.dart';

Future<bool?> showHabitEditorSheet({
  required BuildContext context,
  required HabitTracker tracker,
  Habit? habit,
}) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (sheetContext) {
      final bottomInset = MediaQuery.viewInsetsOf(sheetContext).bottom;
      return Padding(
        padding: EdgeInsets.only(bottom: bottomInset),
        child: DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.9,
          minChildSize: 0.6,
          maxChildSize: 0.95,
          snap: true,
          builder: (context, scrollController) => HabitEditorSheet(
            tracker: tracker,
            habit: habit,
            scrollController: scrollController,
          ),
        ),
      );
    },
  );
}

class HabitEditorSheet extends StatefulWidget {
  const HabitEditorSheet({
    super.key,
    required this.tracker,
    required this.scrollController,
    this.habit,
  });

  final HabitTracker tracker;
  final Habit? habit;
  final ScrollController scrollController;

  @override
  State<HabitEditorSheet> createState() => _HabitEditorSheetState();
}

class _HabitEditorSheetState extends State<HabitEditorSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _noteController;
  late HabitCategory _category;
  late Set<int> _days;
  bool _showDayError = false;

  bool get _isEditing => widget.habit != null;

  @override
  void initState() {
    super.initState();
    final habit = widget.habit;
    _titleController = TextEditingController(text: habit?.title ?? '');
    _noteController = TextEditingController(text: habit?.note ?? '');
    _category = habit?.category ?? HabitCategory.mindfulness;
    _days = habit == null
        ? <int>{1, 2, 3, 4, 5, 6, 7}
        : Set<int>.of(habit.weekdays);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _toggleDay(int day) {
    HapticFeedback.selectionClick();
    setState(() {
      if (_days.contains(day)) {
        _days.remove(day);
      } else {
        _days.add(day);
      }
      if (_days.isNotEmpty) {
        _showDayError = false;
      }
    });
  }

  void _setEveryDay() {
    HapticFeedback.selectionClick();
    setState(() {
      _days = <int>{1, 2, 3, 4, 5, 6, 7};
      _showDayError = false;
    });
  }

  void _save() {
    final form = _formKey.currentState;
    final validTitle = form?.validate() ?? false;
    if (!validTitle || _days.isEmpty) {
      setState(() {
        _showDayError = _days.isEmpty;
      });
      if (_days.isEmpty) {
        HapticFeedback.lightImpact();
      }
      return;
    }

    final title = _titleController.text.trim();
    final note = _noteController.text.trim();
    final existing = widget.habit;
    if (existing == null) {
      widget.tracker.addHabit(
        title: title,
        note: note,
        category: _category,
        weekdays: _days,
      );
    } else {
      widget.tracker.updateHabit(
        existing.copyWith(
          title: title,
          note: note,
          category: _category,
          weekdays: _days,
        ),
      );
    }
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final bottomPadding = MediaQuery.paddingOf(context).bottom;

    return ListView(
      controller: widget.scrollController,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: EdgeInsets.fromLTRB(24, 4, 24, 24 + bottomPadding),
      children: <Widget>[
        Text(
          _isEditing ? 'Edit habit' : 'New habit',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          _isEditing
              ? 'Adjust the details or change when it appears.'
              : 'Choose one small action you can repeat.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
            height: 1.35,
          ),
        ),
        const SizedBox(height: 20),
        Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              TextFormField(
                controller: _titleController,
                autofocus: !_isEditing,
                maxLength: 32,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Habit name',
                  hintText: 'e.g. Walk after lunch',
                  counterText: '',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Give this habit a name.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _noteController,
                maxLength: 60,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _save(),
                decoration: const InputDecoration(
                  labelText: 'Note (optional)',
                  hintText: 'A small reminder or why it matters',
                  counterText: '',
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Category',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: HabitCategory.values.map((category) {
                  final selected = _category == category;
                  return ChoiceChip(
                    label: Text(category.label),
                    avatar: Icon(
                      category.icon,
                      size: 18,
                      color: selected
                          ? scheme.onSecondaryContainer
                          : scheme.onSurfaceVariant,
                    ),
                    showCheckmark: false,
                    selected: selected,
                    onSelected: (_) {
                      HapticFeedback.selectionClick();
                      setState(() {
                        _category = category;
                      });
                    },
                  );
                }).toList(growable: false),
              ),
              const SizedBox(height: 24),
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      'Repeat',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: _setEveryDay,
                    child: const Text('Every day'),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: List<Widget>.generate(7, (index) {
                  final day = index + 1;
                  final selected = _days.contains(day);
                  return FilterChip(
                    label: Text(weekdayShortName(day)),
                    selected: selected,
                    onSelected: (_) => _toggleDay(day),
                    tooltip: weekdayNames[index],
                  );
                }),
              ),
              if (_showDayError) ...<Widget>[
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Icon(Icons.error_outline_rounded, size: 18, color: scheme.error),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Pick at least one day.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.error,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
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
              const SizedBox(height: 8),
              TextButton(
                onPressed: () {
                  HapticFeedback.selectionClick();
                  Navigator.of(context).pop(false);
                },
                child: const Text('Cancel'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
