import 'package:flutter/material.dart';

import '../models/recipe.dart';
import '../state/recipe_box.dart';

class AddRecipeScreen extends StatefulWidget {
  const AddRecipeScreen({super.key, required this.box});

  final RecipeBox box;

  @override
  State<AddRecipeScreen> createState() => _AddRecipeScreenState();
}

class _AddRecipeScreenState extends State<AddRecipeScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _title = TextEditingController();
  final TextEditingController _emoji = TextEditingController();
  final TextEditingController _category = TextEditingController();
  final TextEditingController _minutes = TextEditingController();
  final TextEditingController _servings = TextEditingController();
  final TextEditingController _description = TextEditingController();
  final TextEditingController _ingredients = TextEditingController();
  final TextEditingController _steps = TextEditingController();

  @override
  void dispose() {
    _title.dispose();
    _emoji.dispose();
    _category.dispose();
    _minutes.dispose();
    _servings.dispose();
    _description.dispose();
    _ingredients.dispose();
    _steps.dispose();
    super.dispose();
  }

  List<String> _toLines(String value) {
    return value
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final title = _title.text.trim();
    final recipe = Recipe(
      id: 'custom-${DateTime.now().microsecondsSinceEpoch}',
      title: title,
      emoji: _emoji.text.trim().isEmpty ? '🍽️' : _emoji.text.trim(),
      category:
          _category.text.trim().isEmpty ? 'Other' : _category.text.trim(),
      minutes: int.tryParse(_minutes.text.trim()) ?? 30,
      servings: int.tryParse(_servings.text.trim()) ?? 2,
      description: _description.text.trim().isEmpty
          ? 'A new recipe added to your box.'
          : _description.text.trim(),
      ingredients: _toLines(_ingredients.text),
      steps: _toLines(_steps.text),
    );

    final messenger = ScaffoldMessenger.of(context);
    widget.box.addRecipe(recipe);
    Navigator.of(context).pop();
    messenger.showSnackBar(
      SnackBar(content: Text('$title added to your recipe box')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('New recipe')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 3,
                  child: _field(
                    controller: _title,
                    label: 'Recipe name',
                    hint: 'e.g. Sunday pancakes',
                    validator: (value) => (value == null || value.trim().isEmpty)
                        ? 'Give your recipe a name'
                        : null,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _field(
                    controller: _emoji,
                    label: 'Emoji',
                    hint: '🍳',
                    maxLength: 4,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _field(
                    controller: _category,
                    label: 'Category',
                    hint: 'Dinner',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _field(
                    controller: _minutes,
                    label: 'Minutes',
                    hint: '30',
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _field(
                    controller: _servings,
                    label: 'Servings',
                    hint: '2',
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            _field(
              controller: _description,
              label: 'Short description',
              hint: 'What makes this recipe special?',
              maxLines: 3,
            ),
            const SizedBox(height: 8),
            _field(
              controller: _ingredients,
              label: 'Ingredients',
              hint: 'One ingredient per line',
              maxLines: 5,
              validator: (value) =>
                  _toLines(value ?? '').isEmpty
                      ? 'Add at least one ingredient'
                      : null,
            ),
            const SizedBox(height: 8),
            _field(
              controller: _steps,
              label: 'Method',
              hint: 'One step per line',
              maxLines: 6,
              validator: (value) => _toLines(value ?? '').isEmpty
                  ? 'Add at least one step'
                  : null,
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: FilledButton.icon(
          onPressed: _save,
          icon: const Icon(Icons.check),
          label: const Text('Add to recipe box'),
        ),
      ),
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    String? hint,
    int maxLines = 1,
    int? maxLength,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      maxLength: maxLength,
      keyboardType: keyboardType,
      validator: validator,
      textCapitalization: TextCapitalization.sentences,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        counterText: '',
        border: const OutlineInputBorder(),
      ),
    );
  }
}
