import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/recipe.dart';
import '../state/recipe_box.dart';

class AddRecipeScreen extends StatefulWidget {
  const AddRecipeScreen({super.key, required this.box});

  final RecipeBox box;

  @override
  State<AddRecipeScreen> createState() => _AddRecipeScreenState();
}

class _AddRecipeScreenState extends State<AddRecipeScreen> {
  static const List<String> _emojiChoices = [
    '🍽️',
    '🥞',
    '🥗',
    '🍝',
    '🍗',
    '🍰',
    '🍜',
    '🥤',
    '🍲',
    '🌮',
  ];

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _title = TextEditingController();
  final TextEditingController _emoji = TextEditingController(text: '🍽️');
  final TextEditingController _category = TextEditingController(text: 'Dinner');
  final TextEditingController _minutes = TextEditingController(text: '30');
  final TextEditingController _servings = TextEditingController(text: '4');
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

  List<String> _parseLines(String value) {
    return value
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();
  }

  String? _required(String? value, String message) {
    if (value == null || value.trim().isEmpty) {
      return message;
    }
    return null;
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final recipe = Recipe(
      id: 'recipe-${DateTime.now().microsecondsSinceEpoch}',
      title: _title.text.trim(),
      emoji: _emoji.text.trim().isEmpty ? '🍽️' : _emoji.text.trim(),
      category: _category.text.trim().isEmpty
          ? 'Dinner'
          : _category.text.trim(),
      minutes: int.tryParse(_minutes.text.trim()) ?? 30,
      servings: int.tryParse(_servings.text.trim()) ?? 4,
      description: _description.text.trim().isEmpty
          ? 'A homemade favorite.'
          : _description.text.trim(),
      ingredients: _parseLines(_ingredients.text),
      steps: _parseLines(_steps.text),
    );

    widget.box.addRecipe(recipe);
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('New recipe')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            Text(
              'Add a recipe',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Everything stays in memory for this session.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _title,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Recipe name',
                hintText: 'e.g. Sunday Roast',
              ),
              validator: (value) => _required(value, 'Give your recipe a name'),
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 90,
                  child: TextFormField(
                    controller: _emoji,
                    textAlign: TextAlign.center,
                    decoration: const InputDecoration(labelText: 'Emoji'),
                    validator: (value) => _required(value, 'Pick an emoji'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _category,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: 'Category',
                      hintText: 'Breakfast, Dinner, Dessert...',
                    ),
                    validator: (value) => _required(value, 'Add a category'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              children: [
                for (final emoji in _emojiChoices)
                  ActionChip(
                    label: Text(emoji),
                    onPressed: () => _emoji.text = emoji,
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _minutes,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: const InputDecoration(
                      labelText: 'Minutes',
                      suffixText: 'min',
                    ),
                    validator: (value) {
                      final parsed = int.tryParse(value?.trim() ?? '');
                      if (parsed == null || parsed <= 0) {
                        return 'Enter a time';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _servings,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: const InputDecoration(labelText: 'Servings'),
                    validator: (value) {
                      final parsed = int.tryParse(value?.trim() ?? '');
                      if (parsed == null || parsed <= 0) {
                        return 'Enter servings';
                      }
                      return null;
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _description,
              maxLines: 2,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Short description',
                hintText: 'What makes this recipe special?',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _ingredients,
              maxLines: 5,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Ingredients',
                hintText: 'One ingredient per line',
                alignLabelWithHint: true,
              ),
              validator: (value) {
                if (_parseLines(value ?? '').isEmpty) {
                  return 'Add at least one ingredient';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _steps,
              maxLines: 6,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Method',
                hintText: 'One step per line',
                alignLabelWithHint: true,
              ),
              validator: (value) {
                if (_parseLines(value ?? '').isEmpty) {
                  return 'Add at least one step';
                }
                return null;
              },
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.check),
              label: const Text('Save recipe'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
