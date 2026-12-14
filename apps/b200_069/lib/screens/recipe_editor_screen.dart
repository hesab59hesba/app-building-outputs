import 'package:flutter/material.dart';

import '../models/recipe.dart';

class RecipeEditorScreen extends StatefulWidget {
  const RecipeEditorScreen({super.key});

  @override
  State<RecipeEditorScreen> createState() => _RecipeEditorScreenState();
}

class _RecipeEditorScreenState extends State<RecipeEditorScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _emojiController = TextEditingController();
  final TextEditingController _minutesController = TextEditingController();
  final TextEditingController _servingsController = TextEditingController();
  final TextEditingController _ingredientsController = TextEditingController();
  final TextEditingController _stepsController = TextEditingController();
  String _category = 'Dinner';

  static const List<String> _categories = [
    'Breakfast',
    'Lunch',
    'Dinner',
    'Dessert',
    'Snack',
  ];

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _emojiController.dispose();
    _minutesController.dispose();
    _servingsController.dispose();
    _ingredientsController.dispose();
    _stepsController.dispose();
    super.dispose();
  }

  List<String> _lines(String text) {
    return text
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();
  }

  String? _validatePositiveNumber(String? value, String label) {
    final number = int.tryParse((value ?? '').trim());
    if (number == null || number <= 0) {
      return 'Enter a valid $label';
    }
    return null;
  }

  String? _validateLines(String? value, String label) {
    if (_lines(value ?? '').isEmpty) {
      return 'Add at least one $label';
    }
    return null;
  }

  void _save() {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    final description = _descriptionController.text.trim();
    final emoji = _emojiController.text.trim();
    final recipe = Recipe(
      id: 'recipe-${DateTime.now().microsecondsSinceEpoch}',
      title: _titleController.text.trim(),
      description:
          description.isEmpty ? 'A new addition to the recipe box.' : description,
      category: _category,
      emoji: emoji.isEmpty ? '🍲' : emoji,
      minutes: int.parse(_minutesController.text.trim()),
      servings: int.parse(_servingsController.text.trim()),
      ingredients: _lines(_ingredientsController.text),
      steps: _lines(_stepsController.text),
    );
    Navigator.of(context).pop(recipe);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('New recipe'),
        actions: [
          TextButton(
            onPressed: _save,
            child: const Text('Save'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            Text(
              'Add something worth cooking again.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _titleController,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Recipe name',
                hintText: 'Sunday tomato soup',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if ((value ?? '').trim().length < 2) {
                  return 'Give your recipe a name';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _descriptionController,
              textCapitalization: TextCapitalization.sentences,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Short description',
                hintText: 'What makes this recipe special?',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _category,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'Category',
                border: OutlineInputBorder(),
              ),
              items: [
                for (final category in _categories)
                  DropdownMenuItem<String>(
                    value: category,
                    child: Text(category),
                  ),
              ],
              onChanged: (value) {
                if (value != null) {
                  setState(() => _category = value);
                }
              },
            ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 2,
                  child: TextFormField(
                    controller: _emojiController,
                    maxLength: 4,
                    textAlign: TextAlign.center,
                    decoration: const InputDecoration(
                      labelText: 'Emoji',
                      hintText: '🍲',
                      counterText: '',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 3,
                  child: TextFormField(
                    controller: _minutesController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Minutes',
                      hintText: '30',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) =>
                        _validatePositiveNumber(value, 'number of minutes'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 3,
                  child: TextFormField(
                    controller: _servingsController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Servings',
                      hintText: '4',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) =>
                        _validatePositiveNumber(value, 'number of servings'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _ingredientsController,
              textCapitalization: TextCapitalization.sentences,
              minLines: 4,
              maxLines: 8,
              decoration: const InputDecoration(
                labelText: 'Ingredients',
                hintText: '2 tomatoes\n1 garlic clove\nA glug of olive oil',
                helperText: 'One ingredient per line',
                alignLabelWithHint: true,
                border: OutlineInputBorder(),
              ),
              validator: (value) => _validateLines(value, 'ingredient'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _stepsController,
              textCapitalization: TextCapitalization.sentences,
              minLines: 4,
              maxLines: 10,
              decoration: const InputDecoration(
                labelText: 'Method',
                hintText: 'Chop the tomatoes.\nSimmer until sweet.',
                helperText: 'One step per line',
                alignLabelWithHint: true,
                border: OutlineInputBorder(),
              ),
              validator: (value) => _validateLines(value, 'step'),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.check),
              label: const Text('Add to recipe box'),
            ),
          ],
        ),
      ),
    );
  }
}
