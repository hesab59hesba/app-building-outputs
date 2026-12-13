import 'package:flutter/material.dart';

import '../state/recipe_box.dart';

class AddRecipeSheet extends StatefulWidget {
  const AddRecipeSheet({super.key, required this.box});

  final RecipeBox box;

  static Future<void> show(BuildContext context, RecipeBox box) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: AddRecipeSheet(box: box),
      ),
    );
  }

  @override
  State<AddRecipeSheet> createState() => _AddRecipeSheetState();
}

class _AddRecipeSheetState extends State<AddRecipeSheet> {
  static const _emojiChoices = [
    '🍳', '🥗', '🍜', '🍰', '🥘', '🍲', '🥑', '🍕',
  ];
  static const _categoryChoices = [
    'Breakfast', 'Lunch', 'Dinner', 'Dessert', 'Snack', 'Drink',
  ];

  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _ingredientsController = TextEditingController();
  final _stepsController = TextEditingController();
  final _minutesController = TextEditingController(text: '30');

  String _emoji = _emojiChoices.first;
  String _category = _categoryChoices.first;

  @override
  void dispose() {
    _titleController.dispose();
    _ingredientsController.dispose();
    _stepsController.dispose();
    _minutesController.dispose();
    super.dispose();
  }

  static List<String> _lines(String text) => text
      .split('\n')
      .map((line) => line.trim())
      .where((line) => line.isNotEmpty)
      .toList();

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    widget.box.addRecipe(
      title: _titleController.text.trim(),
      emoji: _emoji,
      category: _category,
      minutes: int.tryParse(_minutesController.text.trim()) ?? 30,
      ingredients: _lines(_ingredientsController.text),
      steps: _lines(_stepsController.text),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'New recipe',
                style: Theme.of(context).textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _titleController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Title',
                  hintText: 'e.g. Sunday Pancakes',
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                    value == null || value.trim().isEmpty
                        ? 'Give the recipe a title'
                        : null,
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  for (final emoji in _emojiChoices)
                    ChoiceChip(
                      label: Text(emoji),
                      selected: _emoji == emoji,
                      onSelected: (_) => setState(() => _emoji = emoji),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _category,
                decoration: const InputDecoration(
                  labelText: 'Category',
                  border: OutlineInputBorder(),
                ),
                items: [
                  for (final category in _categoryChoices)
                    DropdownMenuItem(value: category, child: Text(category)),
                ],
                onChanged: (value) {
                  if (value != null) setState(() => _category = value);
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _minutesController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Minutes',
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                    int.tryParse(value?.trim() ?? '') == null
                        ? 'Enter a number'
                        : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _ingredientsController,
                minLines: 3,
                maxLines: 6,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Ingredients (one per line)',
                  alignLabelWithHint: true,
                  hintText: '2 cups flour\n1 tsp salt',
                  border: OutlineInputBorder(),
                ),
                validator: (value) => _lines(value ?? '').length < 2
                    ? 'Add at least 2 ingredients, one per line'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _stepsController,
                minLines: 3,
                maxLines: 8,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Steps (one per line)',
                  alignLabelWithHint: true,
                  hintText: 'Mix the batter\nRest for 10 minutes',
                  border: OutlineInputBorder(),
                ),
                validator: (value) => _lines(value ?? '').isEmpty
                    ? 'Add at least 1 step'
                    : null,
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _submit,
                icon: const Icon(Icons.save_outlined),
                label: const Text('Save recipe'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
