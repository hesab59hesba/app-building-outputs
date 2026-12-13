import 'package:flutter/material.dart';

import '../main.dart';
import 'recipe_list_screen.dart';

class RecipeDetailScreen extends StatelessWidget {
  const RecipeDetailScreen({super.key, required this.recipeId});

  final String recipeId;

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final recipe = store.byId(recipeId);

    if (recipe == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Recipe')),
        body: const Center(child: Text('This recipe is no longer available.')),
      );
    }

    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(recipe.title),
        actions: [
          IconButton(
            tooltip: recipe.isFavorite ? 'Remove favorite' : 'Add favorite',
            icon: recipe.isFavorite
                ? const Icon(Icons.favorite, color: Colors.redAccent)
                : const Icon(Icons.favorite_border),
            onPressed: () => store.toggleFavorite(recipe.id),
          ),
          IconButton(
            tooltip: 'Delete recipe',
            icon: const Icon(Icons.delete_outline),
            onPressed: () {
              store.remove(recipe.id);
              Navigator.of(context).pop();
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Text(
                recipe.emoji,
                style: const TextStyle(fontSize: 72),
              ),
            ),
            const SizedBox(height: 12),
            Text(recipe.description, style: theme.textTheme.bodyLarge),
            const SizedBox(height: 24),
            if (recipe.ingredients.isNotEmpty) ...[
              Text('Ingredients', style: theme.textTheme.titleLarge),
              const SizedBox(height: 8),
              Card(
                child: Column(
                  children: [
                    for (final ingredient in recipe.ingredients)
                      ListTile(
                        dense: true,
                        leading: const Icon(Icons.circle, size: 8),
                        title: Text(ingredient),
                      ),
                  ],
                ),
              ),
            ],
            if (recipe.steps.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text('Steps', style: theme.textTheme.titleLarge),
              const SizedBox(height: 8),
              Card(
                child: Column(
                  children: [
                    for (var i = 0; i < recipe.steps.length; i++)
                      ListTile(
                        dense: true,
                        leading: CircleAvatar(child: Text('${i + 1}')),
                        title: Text(recipe.steps[i]),
                      ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 24),
            OutlinedButton.icon(
              onPressed: () {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute<void>(
                    builder: (_) => const RecipeListScreen(),
                  ),
                );
              },
              icon: const Icon(Icons.arrow_back),
              label: const Text('Back to recipe box'),
            ),
          ],
        ),
      ),
    );
  }
}
