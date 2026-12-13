import 'package:flutter/material.dart';

import '../models/recipe.dart';
import '../store/recipe_store.dart';
import 'add_recipe_sheet.dart';
import 'recipe_detail_screen.dart';

class RecipeListScreen extends StatefulWidget {
  const RecipeListScreen({super.key, required this.store});

  final RecipeStore store;

  @override
  State<RecipeListScreen> createState() => _RecipeListScreenState();
}

class _RecipeListScreenState extends State<RecipeListScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Recipe Box'),
        backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
        actions: [
          ListenableBuilder(
            listenable: widget.store,
            builder: (context, _) {
              return Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Center(
                  child: Text(
                    '♥ ${widget.store.favoriteCount}',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: TextField(
              onChanged: (value) => setState(() => _query = value),
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: 'Search recipes or ingredients',
                border: const OutlineInputBorder(),
                isDense: true,
              ),
            ),
          ),
          Expanded(
            child: ListenableBuilder(
              listenable: widget.store,
              builder: (context, _) {
                final recipes = widget.store.search(_query);
                if (recipes.isEmpty) {
                  return const _EmptyState();
                }
                return ListView.builder(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: recipes.length,
                  itemBuilder: (context, index) {
                    return _RecipeCard(
                      recipe: recipes[index],
                      store: widget.store,
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showAddRecipeSheet(context, widget.store),
        icon: const Icon(Icons.add),
        label: const Text('Add recipe'),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.no_meals_outlined,
            size: 56,
            color: Theme.of(context).colorScheme.outline,
          ),
          const SizedBox(height: 12),
          const Text('No recipes match your search.'),
        ],
      ),
    );
  }
}

class _RecipeCard extends StatelessWidget {
  const _RecipeCard({required this.recipe, required this.store});

  final Recipe recipe;
  final RecipeStore store;

  @override
  Widget build(BuildContext context) {
    final favorite = store.isFavorite(recipe.id);
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: ListTile(
        leading: Hero(
          tag: 'recipe-${recipe.id}',
          child: Text(recipe.emoji, style: const TextStyle(fontSize: 32)),
        ),
        title: Text(
          recipe.title,
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          '${recipe.minutes} min • ${recipe.servings} servings • ${recipe.ingredients.length} ingredients',
        ),
        trailing: IconButton(
          tooltip: favorite ? 'Remove from favorites' : 'Add to favorites',
          icon: Icon(
            favorite ? Icons.favorite : Icons.favorite_border,
            color: favorite
                ? Theme.of(context).colorScheme.primary
                : null,
          ),
          onPressed: () => store.toggleFavorite(recipe.id),
        ),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) =>
                  RecipeDetailScreen(store: store, recipeId: recipe.id),
            ),
          );
        },
      ),
    );
  }
}
