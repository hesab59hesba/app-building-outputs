import 'package:flutter/material.dart';

import '../models/recipe.dart';
import '../state/recipe_box.dart';

Future<void> showAddRecipeSheet(BuildContext context, RecipeBox box) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (_) => AddRecipeSheet(box: box),
  );
}

class AddRecipeSheet extends StatefulWidget {
  const AddRecipeSheet({super.key, required this.box});

  final RecipeBox box;

  @override
  State<AddRecipeSheet> createState() => _AddRecipeSheetState();
}

class _AddRecipeSheetState extends State<AddRecipeSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _category;
  late final TextEditingController _minutes;
  late final TextEditingController _servings;
  late final TextEditingController _ingredients;
  late final TextEditingController _steps;

  @override
  void initState() {
    super.initState();
    _title = TextEditingController();
    _category = TextEditingController();
    _minutes = TextEditingController();
    _servings = TextEditingController();
    _ingredients = TextEditingController();
    _steps = TextEditingController();
  }

  @override
  void dispose() {
    _title.dispose();
    _category.dispose();
    _minutes.dispose();
    _servings.dispose();
    _ingredients.dispose();
    _steps.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final ingredients = _ingredients.text
        .split(RegExp(r'[,\n]'))
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();
    final steps = _steps.text
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();

    widget.box.add(
      Recipe(
        id: RecipeBox.newId(),
        title: _title.text.trim(),
        category: _category.text.trim().isEmpty
            ? 'Other'
            : _category.text.trim(),
        description: 'Added to your recipe box.',
        minutes: int.tryParse(_minutes.text.trim()) ?? 30,
        servings: int.tryParse(_servings.text.trim()) ?? 2,
        ingredients: ingredients,
        steps: steps,
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: 16 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'New recipe',
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _title,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Title *',
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                    value == null || value.trim().isEmpty ? 'Enter a title' : null,
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _category,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'Category',
                        hintText: 'Main, Salad...',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextFormField(
                      controller: _minutes,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Minutes',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextFormField(
                      controller: _servings,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Serves',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _ingredients,
                minLines: 2,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Ingredients *',
                  hintText: 'Separate with commas or new lines',
                  border: OutlineInputBorder(),
                ),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Add at least one ingredient'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _steps,
                minLines: 3,
                maxLines: 6,
                decoration: const InputDecoration(
                  labelText: 'Steps',
                  hintText: 'One step per line',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _save,
                icon: const Icon(Icons.check),
                label: const Text('Save recipe'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
