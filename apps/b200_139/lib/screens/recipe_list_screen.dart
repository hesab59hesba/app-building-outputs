import 'package:flutter/material.dart';

import '../models/recipe.dart';
import '../state/recipe_box.dart';
import '../widgets/recipe_card.dart';
import 'add_recipe_screen.dart';
import 'recipe_detail_screen.dart';

class RecipeListScreen extends StatefulWidget {
  const RecipeListScreen({super.key, required this.box});

  final RecipeBox box;

  @override
  State<RecipeListScreen> createState() => _RecipeListScreenState();
}

class _RecipeListScreenState extends State<RecipeListScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openDetail(Recipe recipe) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => RecipeDetailScreen(box: widget.box, recipeId: recipe.id),
      ),
    );
  }

  Future<void> _openAddRecipe() async {
    final Recipe? created = await Navigator.of(context).push<Recipe>(
      MaterialPageRoute<Recipe>(
        builder: (_) => AddRecipeScreen(box: widget.box),
      ),
    );
    if (created != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Saved "${created.title}" to your recipe box')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final RecipeBox box = widget.box;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Recipe Box'),
        centerTitle: false,
        actions: <Widget>[
          ListenableBuilder(
            listenable: box,
            builder: (context, _) {
              return IconButton(
                tooltip: box.favoritesOnly
                    ? 'Show all recipes'
                    : 'Show favourites only',
                onPressed: () => box.setFavoritesOnly(!box.favoritesOnly),
                icon: Icon(
                  box.favoritesOnly ? Icons.favorite : Icons.favorite_border,
                ),
              );
            },
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: ListenableBuilder(
        listenable: box,
        builder: (context, _) {
          final List<Recipe> recipes = box.recipes;

          return Column(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: TextField(
                  controller: _searchController,
                  textInputAction: TextInputAction.search,
                  onChanged: box.setQuery,
                  decoration: InputDecoration(
                    hintText: 'Search recipes or ingredients',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: box.query.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'Clear search',
                            onPressed: () {
                              _searchController.clear();
                              box.setQuery('');
                            },
                            icon: const Icon(Icons.close),
                          ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Row(
                  children: <Widget>[
                    Text(
                      '${recipes.length} recipes',
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    if (box.favoritesOnly) ...<Widget>[
                      const SizedBox(width: 8),
                      Chip(
                        visualDensity: VisualDensity.compact,
                        avatar: const Icon(Icons.favorite, size: 16),
                        label: const Text('Favourites'),
                        onDeleted: () => box.setFavoritesOnly(false),
                      ),
                    ],
                  ],
                ),
              ),
              Expanded(
                child: recipes.isEmpty
                    ? _EmptyState(
                        favoritesOnly: box.favoritesOnly,
                        hasQuery: box.query.isNotEmpty,
                        onReset: () {
                          _searchController.clear();
                          box.setQuery('');
                          box.setFavoritesOnly(false);
                        },
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                        itemCount: recipes.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final Recipe recipe = recipes[index];
                          return RecipeCard(
                            recipe: recipe,
                            onTap: () => _openDetail(recipe),
                            onToggleFavorite: () =>
                                box.toggleFavorite(recipe.id),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddRecipe,
        icon: const Icon(Icons.add),
        label: const Text('Add recipe'),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.favoritesOnly,
    required this.hasQuery,
    required this.onReset,
  });

  final bool favoritesOnly;
  final bool hasQuery;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final String message;
    if (favoritesOnly && !hasQuery) {
      message = 'No favourites yet. Tap the heart on a recipe to save it here.';
    } else if (hasQuery) {
      message = 'No recipes match your search. Try another ingredient or dish.';
    } else {
      message = 'Your recipe box is empty. Add your first recipe to get started.';
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text('🍳', style: theme.textTheme.displayMedium),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            if (favoritesOnly || hasQuery) ...<Widget>[
              const SizedBox(height: 16),
              FilledButton.tonal(
                onPressed: onReset,
                child: const Text('Show all recipes'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
