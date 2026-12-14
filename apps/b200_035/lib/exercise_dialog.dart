import 'package:flutter/material.dart';

import 'workout_log.dart';

class ExerciseDraft {
  const ExerciseDraft({
    required this.name,
    required this.sets,
    required this.reps,
  });

  final String name;
  final int sets;
  final int reps;
}

Future<ExerciseDraft?> showExerciseDialog(
  BuildContext context, {
  Exercise? initial,
}) {
  return showDialog<ExerciseDraft>(
    context: context,
    builder: (context) => _ExerciseDialog(initial: initial),
  );
}

class _ExerciseDialog extends StatefulWidget {
  const _ExerciseDialog({this.initial});

  final Exercise? initial;

  @override
  State<_ExerciseDialog> createState() => _ExerciseDialogState();
}

class _ExerciseDialogState extends State<_ExerciseDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late int _sets;
  late int _reps;

  static const List<String> _suggestions = <String>[
    'Back squat',
    'Bench press',
    'Deadlift',
    'Pull-up',
    'Overhead press',
  ];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initial?.name ?? '');
    _sets = widget.initial?.sets ?? 3;
    _reps = widget.initial?.reps ?? 10;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    Navigator.of(context).pop(
      ExerciseDraft(
        name: _nameController.text.trim(),
        sets: _sets,
        reps: _reps,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isEditing = widget.initial != null;

    return AlertDialog(
      title: Text(isEditing ? 'Edit exercise' : 'Add exercise'),
      content: SizedBox(
        width: 340,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                TextFormField(
                  controller: _nameController,
                  autofocus: true,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.done,
                  decoration: const InputDecoration(
                    labelText: 'Exercise name',
                    hintText: 'e.g. Back squat',
                  ),
                  validator: (String? value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Enter an exercise name';
                    }
                    return null;
                  },
                  onFieldSubmitted: (_) => _save(),
                ),
                if (!isEditing) ...<Widget>[
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: _suggestions.map((String name) {
                      return ActionChip(
                        label: Text(name),
                        onPressed: () {
                          _nameController.text = name;
                          _nameController.selection = TextSelection.collapsed(
                            offset: name.length,
                          );
                        },
                      );
                    }).toList(),
                  ),
                ],
                const SizedBox(height: 20),
                _CountStepper(
                  label: 'Sets',
                  value: _sets,
                  min: 1,
                  max: 20,
                  onChanged: (int value) => setState(() => _sets = value),
                ),
                const SizedBox(height: 8),
                _CountStepper(
                  label: 'Reps per set',
                  value: _reps,
                  min: 1,
                  max: 100,
                  onChanged: (int value) => setState(() => _reps = value),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _save,
          child: Text(isEditing ? 'Save' : 'Add'),
        ),
      ],
    );
  }
}

class _CountStepper extends StatelessWidget {
  const _CountStepper({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final String label;
  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Row(
      children: <Widget>[
        Expanded(child: Text(label, style: textTheme.titleMedium)),
        IconButton(
          tooltip: 'Decrease $label',
          onPressed: value > min ? () => onChanged(value - 1) : null,
          icon: const Icon(Icons.remove_circle_outline),
        ),
        SizedBox(
          width: 40,
          child: Text(
            '$value',
            textAlign: TextAlign.center,
            style: textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        IconButton(
          tooltip: 'Increase $label',
          onPressed: value < max ? () => onChanged(value + 1) : null,
          icon: const Icon(Icons.add_circle_outline),
        ),
      ],
    );
  }
}
