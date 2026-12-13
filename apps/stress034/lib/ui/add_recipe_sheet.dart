import 'package:flutter/material.dart';

import '../store/recipe_store.dart';

Future<void> showAddRecipeSheet(BuildContext context, RecipeStore store) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (_) => _AddRecipeSheet(store: store),
  );
}

class _AddRecipeSheet extends StatefulWidget {
  const _AddRecipeSheet({required this.store});

  final RecipeStore store;

  @override
  State<_AddRecipeSheet> createState() => _AddRecipeSheetState();
}

class _AddRecipeSheetState extends State<_AddRecipeSheet> {
  final _title = TextEditingController();
  final _description = TextEditingController();
  final _ingredients = TextEditingController();
  final _steps = TextEditingController();

  static const _emojis = ['🍽️', '🍝', '🥗', '🍲', '🥘', '🧁', '🥤'];

  String _emoji = '🍽️';
  int _minutes = 30;
  int _servings = 2;

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _ingredients.dispose();
    _steps.dispose();
    super.dispose();
  }

  List<String> _split(String raw) {
    return raw
        .split(RegExp(r'[\n,;]'))
        .map((part) => part.trim())
        .where((part) => part.isNotEmpty)
        .toList();
  }

  void _save() {
    final title = _title.text.trim();
    if (title.isEmpty) return;
    final ingredients = _split(_ingredients.text);
    final steps = _split(_steps.text);
    widget.store.addRecipe(
      title: title,
      description: _description.text.trim().isEmpty
          ? 'A homemade recipe added to your box.'
          : _description.text.trim(),
      ingredients: ingredients.isEmpty
          ? const <String>['Add your ingredients later.']
          : ingredients,
      steps: steps.isEmpty
          ? const <String>['Combine, cook, and enjoy.']
          : steps,
      minutes: _minutes,
      servings: _servings,
      emoji: _emoji,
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
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'New recipe',
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _title,
              autofocus: true,
              decoration: const InputDecoration(
                labelText: 'Title',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _description,
              decoration: const InputDecoration(
                labelText: 'Description',
                border: OutlineInputBorder(),
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _ingredients,
              decoration: const InputDecoration(
                labelText: 'Ingredients (comma-separated)',
                border: OutlineInputBorder(),
              ),
              minLines: 2,
              maxLines: 4,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _steps,
              decoration: const InputDecoration(
                labelText: 'Steps (comma-separated)',
                border: OutlineInputBorder(),
              ),
              minLines: 2,
              maxLines: 4,
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              children: _emojis
                  .map(
                    (emoji) => ChoiceChip(
                      label: Text(emoji, style: const TextStyle(fontSize: 20)),
                      selected: _emoji == emoji,
                      onSelected: (_) => setState(() => _emoji = emoji),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _Stepper(
                  label: '$_minutes min',
                  icon: Icons.timer_outlined,
                  onDecrease: _minutes > 5
                      ? () => setState(() => _minutes -= 5)
                      : null,
                  onIncrease: () => setState(() => _minutes += 5),
                ),
                _Stepper(
                  label: '$_servings servings',
                  icon: Icons.restaurant_outlined,
                  onDecrease: _servings > 1
                      ? () => setState(() => _servings -= 1)
                      : null,
                  onIncrease: () => setState(() => _servings += 1),
                ),
              ],
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _title.text.trim().isEmpty ? null : _save,
              child: const Text('Save recipe'),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

class _Stepper extends StatelessWidget {
  const _Stepper({
    required this.label,
    required this.icon,
    required this.onDecrease,
    required this.onIncrease,
  });

  final String label;
  final IconData icon;
  final VoidCallback? onDecrease;
  final VoidCallback onIncrease;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          onPressed: onDecrease,
          icon: const Icon(Icons.remove_circle_outline),
        ),
        Text(label),
        IconButton(
          onPressed: onIncrease,
          icon: const Icon(Icons.add_circle_outline),
        ),
      ],
    );
  }
}
