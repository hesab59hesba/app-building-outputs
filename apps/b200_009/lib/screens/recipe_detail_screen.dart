import 'package:flutter/material.dart';

import '../data/recipe_store.dart';
import '../models/recipe.dart';

class RecipeDetailScreen extends StatefulWidget {
  const RecipeDetailScreen({
    super.key,
    required this.recipe,
    required this.store,
  });

  final Recipe recipe;
  final RecipeStore store;

  @override
  State<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends State<RecipeDetailScreen> {
  final Set<int> _checkedIngredients = <int>{};

  void _toggleIngredient(int index, bool? checked) {
    setState(() {
      if (checked == true) {
        _checkedIngredients.add(index);
      } else {
        _checkedIngredients.remove(index);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final recipe = widget.recipe;
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        final isFavorite = widget.store.isFavorite(recipe.id);
        return Scaffold(
          appBar: AppBar(
            title: Text(recipe.title, overflow: TextOverflow.ellipsis),
            actions: [
              IconButton(
                tooltip: isFavorite
                    ? 'Remove from favorites'
                    : 'Add to favorites',
                onPressed: () => widget.store.toggleFavorite(recipe.id),
                icon: Icon(
                  isFavorite ? Icons.favorite : Icons.favorite_border,
                  color: isFavorite ? colors.primary : null,
                ),
              ),
            ],
          ),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              children: [
                Center(
                  child: Hero(
                    tag: 'recipe-emoji-${recipe.id}',
                    child: Container(
                      width: 120,
                      height: 120,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: colors.primaryContainer,
                        borderRadius: BorderRadius.circular(32),
                      ),
                      child: Text(
                        recipe.emoji,
                        style: const TextStyle(fontSize: 64),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  recipe.title,
                  textAlign: TextAlign.center,
                  style: textTheme.headlineSmall
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _InfoChip(
                      icon: Icons.schedule,
                      label: '${recipe.minutes} min',
                    ),
                    _InfoChip(
                      icon: Icons.restaurant,
                      label: '${recipe.servings} servings',
                    ),
                    _InfoChip(
                      icon: Icons.local_dining,
                      label: recipe.category,
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Text(
                  recipe.description,
                  textAlign: TextAlign.center,
                  style: textTheme.bodyLarge?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 28),
                Row(
                  children: [
                    Text(
                      'Ingredients',
                      style: textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const Spacer(),
                    Text(
                      'Tap to check off',
                      style: textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                ...List.generate(recipe.ingredients.length, (index) {
                  final ingredient = recipe.ingredients[index];
                  final checked = _checkedIngredients.contains(index);
                  return CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    controlAffinity: ListTileControlAffinity.leading,
                    value: checked,
                    onChanged: (value) => _toggleIngredient(index, value),
                    title: Text(
                      ingredient,
                      style: TextStyle(
                        decoration:
                            checked ? TextDecoration.lineThrough : null,
                        color: checked ? colors.onSurfaceVariant : null,
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 20),
                Text(
                  'Steps',
                  style: textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                ...List.generate(recipe.steps.length, (index) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CircleAvatar(
                          radius: 14,
                          backgroundColor: colors.primaryContainer,
                          foregroundColor: colors.onPrimaryContainer,
                          child: Text(
                            '${index + 1}',
                            style: const TextStyle(fontSize: 13),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              recipe.steps[index],
                              style: textTheme.bodyMedium,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
                const SizedBox(height: 8),
                FilledButton.tonalIcon(
                  onPressed: () => widget.store.toggleFavorite(recipe.id),
                  icon: Icon(
                    isFavorite ? Icons.favorite : Icons.favorite_border,
                  ),
                  label: Text(
                    isFavorite ? 'Saved to favorites' : 'Save to favorites',
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: Icon(icon, size: 18),
      label: Text(label),
      visualDensity: VisualDensity.compact,
    );
  }
}
