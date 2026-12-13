import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../main.dart';
import '../models/recipe.dart';
import '../state/recipe_store.dart';

class RecipeListScreen extends StatelessWidget {
  const RecipeListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Recipe Box'),
        centerTitle: false,
      ),
      body: Consumer<RecipeStore>(
        builder: (context, store, _) {
          final recipes = store.recipes;
          return ListView.separated(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: recipes.length,
            separatorBuilder: (context, index) =>
                const Divider(height: 1, indent: 88),
            itemBuilder: (context, index) {
              final recipe = recipes[index];
              return _RecipeTile(recipe: recipe);
            },
          );
        },
      ),
    );
  }
}

class _RecipeTile extends StatelessWidget {
  const _RecipeTile({required this.recipe});

  final Recipe recipe;

  @override
  Widget build(BuildContext context) {
    final store = context.watch<RecipeStore>();
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: Theme.of(
          context,
        ).colorScheme.secondaryContainer,
        child: Text(recipe.emoji, style: const TextStyle(fontSize: 22)),
      ),
      title: Text(recipe.title),
      subtitle: Text(
        '${recipe.minutes} min · ${recipe.servings} servings',
      ),
      trailing: store.isFavorite(recipe.id)
          ? const Icon(Icons.favorite, color: Colors.redAccent)
          : const Icon(Icons.favorite_border),
      onTap: () => openRecipe(context, recipe),
    );
  }
}
