import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class SetInput {
  const SetInput({required this.reps, this.weight});
  final int reps;
  final double? weight;
}

Future<String?> promptText(
  BuildContext context, {
  required String title,
  String? hint,
  String initialValue = '',
  String confirmLabel = 'Save',
}) {
  final controller = TextEditingController(text: initialValue);
  return showDialog<String>(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: Text(title),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(hintText: hint, border: const OutlineInputBorder()),
          onSubmitted: (value) => Navigator.of(context).pop(value),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(controller.text),
            child: Text(confirmLabel),
          ),
        ],
      );
    },
  );
}

Future<SetInput?> promptSet(
  BuildContext context, {
  required String title,
  int initialReps = 8,
  String initialWeight = '',
}) {
  final repsController = TextEditingController(text: '$initialReps');
  final weightController = TextEditingController(text: initialWeight);
  final formKey = GlobalKey<FormState>();

  return showDialog<SetInput>(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: Text(title),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: repsController,
                autofocus: true,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                  labelText: 'Reps',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  final reps = int.tryParse(value ?? '');
                  if (reps == null || reps < 1) return 'Enter 1 or more reps';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: weightController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                ],
                decoration: const InputDecoration(
                  labelText: 'Weight (kg, optional)',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (!(formKey.currentState?.validate() ?? false)) return;
              final reps = int.parse(repsController.text);
              final weight = double.tryParse(weightController.text.trim());
              Navigator.of(context).pop(SetInput(reps: reps, weight: weight));
            },
            child: const Text('Add set'),
          ),
        ],
      );
    },
  );
}
