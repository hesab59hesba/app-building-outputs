import 'package:flutter/material.dart';

import '../models/recipe.dart';
import '../state/recipe_box.dart';

class RecipeDetailScreen extends StatefulWidget {
  const RecipeDetailScreen({
    super.key,
    required this.box,
    required this.recipeId,
  });

  final RecipeBox box;
  final String recipeId;

  @override
  State<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends State<RecipeDetailScreen> {
  final Set<int> _checkedIngredients = {};

  Future<void> _confirmDelete(Recipe recipe) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete recipe?'),
        content: Text('"${recipe.title}" will be removed from your box.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      widget.box.deleteRecipe(recipe.id);
      if (mounted) Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: ListenableBuilder(
        listenable: widget.box,
        builder: (context, _) {
          final recipe = widget.box.byId(widget.recipeId);
          if (recipe == null) {
            return const Scaffold(
              body: Center(child: Text('Recipe not found')),
            );
          }
          return CustomScrollView(
            slivers: [
              SliverAppBar(
                pinned: true,
                expandedHeight: 180,
                title: Text(recipe.title),
                actions: [
                  IconButton(
                    tooltip: recipe.isFavorite
                        ? 'Remove from favorites'
                        : 'Add to favorites',
                    icon: Icon(
                      recipe.isFavorite
                          ? Icons.favorite
                          : Icons.favorite_border,
                      color:
                          recipe.isFavorite ? colorScheme.error : null,
                    ),
                    onPressed: () =>
                        widget.box.toggleFavorite(recipe.id),
                  ),
                  IconButton(
                    tooltip: 'Delete recipe',
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => _confirmDelete(recipe),
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: ColoredBox(
                    color: colorScheme.primaryContainer,
                    child: Center(
                      child: Text(
                        recipe.emoji,
                        style: const TextStyle(fontSize: 72),
                      ),
                    ),
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                sliver: SliverList.list(
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        Chip(
                          avatar: const Icon(Icons.restaurant, size: 18),
                          label: Text(recipe.category),
                        ),
                        Chip(
                          avatar: const Icon(Icons.schedule, size: 18),
                          label: Text('${recipe.minutes} min'),
                        ),
                        Chip(
                          avatar: const Icon(Icons.format_list_numbered,
                              size: 18),
                          label: Text('${recipe.steps.length} steps'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Ingredients',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    Text(
                      _checkedIngredients.isEmpty
                          ? 'Tap items as you gather them'
                          : '${_checkedIngredients.length} of '
                              '${recipe.ingredients.length} gathered',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                    ),
                    for (final entry in recipe.ingredients.indexed)
                      CheckboxListTile(
                        value: _checkedIngredients.contains(entry.$1),
                        onChanged: (checked) => setState(() {
                          checked == true
                              ? _checkedIngredients.add(entry.$1)
                              : _checkedIngredients.remove(entry.$1);
                        }),
                        controlAffinity: ListTileControlAffinity.leading,
                        contentPadding: EdgeInsets.zero,
                        dense: true,
                        title: Text(entry.$2),
                      ),
                    const SizedBox(height: 16),
                    Text(
                      'Steps',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    for (final entry in recipe.steps.indexed) ...[
                      _StepTile(
                        number: entry.$1 + 1,
                        text: entry.$2,
                      ),
                      const SizedBox(height: 8),
                    ],
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _StepTile extends StatelessWidget {
  const _StepTile({required this.number, required this.text});

  final int number;
  final String text;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(
          radius: 14,
          backgroundColor: colorScheme.primaryContainer,
          child: Text(
            '$number',
            style: TextStyle(
              fontSize: 13,
              color: colorScheme.onPrimaryContainer,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(child: Text(text)),
      ],
    );
  }
}
