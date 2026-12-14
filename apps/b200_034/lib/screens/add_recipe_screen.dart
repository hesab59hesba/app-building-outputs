import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/recipe.dart';

class AddRecipeScreen extends StatefulWidget {
  const AddRecipeScreen({super.key, required this.store});

  final RecipeStore store;

  @override
  State<AddRecipeScreen> createState() => _AddRecipeScreenState();
}

class _AddRecipeScreenState extends State<AddRecipeScreen> {
  static const List<String> _emojiOptions = <String>[
    '🍲',
    '🥘',
    '🍝',
    '🥗',
    '🥪',
    '🍳',
    '🥞',
    '🍰',
    '🍪',
    '🍫',
  ];

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _ingredientsController = TextEditingController();
  final TextEditingController _stepsController = TextEditingController();
  final TextEditingController _minutesController =
      TextEditingController(text: '20');
  final TextEditingController _servingsController =
      TextEditingController(text: '2');

  String _category = 'Dinner';
  String _emoji = '🍲';

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _ingredientsController.dispose();
    _stepsController.dispose();
    _minutesController.dispose();
    _servingsController.dispose();
    super.dispose();
  }

  List<String> _parseLines(String raw) {
    return raw
        .split('\n')
        .map((String line) => line.trim())
        .where((String line) => line.isNotEmpty)
        .toList();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    final int minutes =
        int.tryParse(_minutesController.text.trim()) ?? 20;
    final int servings =
        int.tryParse(_servingsController.text.trim()) ?? 2;
    final String description = _descriptionController.text.trim();
    final Recipe recipe = Recipe(
      id: 'custom-${DateTime.now().microsecondsSinceEpoch}',
      title: _titleController.text.trim(),
      description:
          description.isEmpty ? 'A homemade recipe from my recipe box.' : description,
      category: _category,
      emoji: _emoji,
      minutes: minutes > 0 ? minutes : 20,
      servings: servings > 0 ? servings : 2,
      ingredients: _parseLines(_ingredientsController.text),
      steps: _parseLines(_stepsController.text),
    );
    widget.store.addRecipe(recipe);
    Navigator.of(context).pop();
  }

  InputDecoration _decoration(String label, {String? hint}) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      border: const OutlineInputBorder(),
      alignLabelWithHint: hint != null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Add recipe')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
          children: <Widget>[
            Text(
              'Recipe details',
              style: text.titleMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _titleController,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              decoration: _decoration('Title', hint: 'e.g. Sunday Roast'),
              validator: (String? value) =>
                  (value == null || value.trim().isEmpty)
                      ? 'Please enter a title'
                      : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _descriptionController,
              textCapitalization: TextCapitalization.sentences,
              maxLines: 2,
              decoration: _decoration(
                'Description',
                hint: 'A short description of the dish',
              ),
            ),
            const SizedBox(height: 16),
            Text('Category', style: text.labelLarge),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: _category,
              decoration: _decoration('Category'),
              items: widget.store.categories
                  .where((String category) => category != 'All')
                  .map(
                    (String category) => DropdownMenuItem<String>(
                      value: category,
                      child: Text(category),
                    ),
                  )
                  .toList(),
              onChanged: (String? value) {
                if (value != null) {
                  setState(() => _category = value);
                }
              },
            ),
            const SizedBox(height: 16),
            Text('Icon', style: text.labelLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _emojiOptions.map((String emoji) {
                return ChoiceChip(
                  label: Text(emoji, style: const TextStyle(fontSize: 20)),
                  selected: _emoji == emoji,
                  onSelected: (_) => setState(() => _emoji = emoji),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            Row(
              children: <Widget>[
                Expanded(
                  child: TextFormField(
                    controller: _minutesController,
                    keyboardType: TextInputType.number,
                    inputFormatters: <TextInputFormatter>[
                      FilteringTextInputFormatter.digitsOnly,
                    ],
                    decoration: _decoration('Minutes'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _servingsController,
                    keyboardType: TextInputType.number,
                    inputFormatters: <TextInputFormatter>[
                      FilteringTextInputFormatter.digitsOnly,
                    ],
                    decoration: _decoration('Servings'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _ingredientsController,
              minLines: 4,
              maxLines: 8,
              textCapitalization: TextCapitalization.sentences,
              decoration: _decoration(
                'Ingredients',
                hint: 'One ingredient per line',
              ),
              validator: (String? value) =>
                  _parseLines(value ?? '').isEmpty
                      ? 'Add at least one ingredient'
                      : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _stepsController,
              minLines: 4,
              maxLines: 10,
              textCapitalization: TextCapitalization.sentences,
              decoration: _decoration(
                'Steps',
                hint: 'One step per line',
              ),
              validator: (String? value) =>
                  _parseLines(value ?? '').isEmpty
                      ? 'Add at least one step'
                      : null,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.save_outlined),
              label: const Text('Save recipe'),
            ),
          ],
        ),
      ),
    );
  }
}
