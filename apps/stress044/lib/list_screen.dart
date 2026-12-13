import 'package:flutter/material.dart';

import 'detail_screen.dart';
import 'recipe.dart';
import 'recipe_box.dart';

class ListScreen extends StatelessWidget {
  const ListScreen({super.key, required this.box});

  final RecipeBox box;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Recipe Box'),
        centerTitle: false,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Center(
              child: ListenableBuilder(
                listenable: box,
                builder: (context, _) {
                  final count = box.favoriteCount;
                  return Badge(
                    isLabelVisible: count > 0,
                    label: Text('$count'),
                    child: const Icon(Icons.favorite_border),
                  );
                },
              ),
            ),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: box,
        builder: (context, _) {
          final recipes = box.recipes;
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: SegmentedButton<bool>(
                    segments: const [
                      ButtonSegment(
                        value: false,
                        icon: Icon(Icons.menu_book),
                        label: Text('All'),
                      ),
                      ButtonSegment(
                        value: true,
                        icon: Icon(Icons.star),
                        label: Text('Favorites'),
                      ),
                    ],
                    selected: {box.showFavoritesOnly},
                    onSelectionChanged: (selection) =>
                        box.setFavoritesOnly(selection.first),
                  ),
                ),
              ),
              Expanded(
                child: recipes.isEmpty
                    ? const _EmptyState(favoritesOnly: true)
                    : ListView.builder(
                        padding: const EdgeInsets.only(bottom: 24),
                        itemCount: recipes.length,
                        itemBuilder: (context, index) {
                          return _RecipeCard(
                            recipe: recipes[index],
                            onTap: () => _openDetail(context, recipes[index]),
                            onToggleFavorite: () =>
                                box.toggleFavorite(recipes[index].id),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _openDetail(BuildContext context, Recipe recipe) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => DetailScreen(box: box, recipeId: recipe.id)),
    );
  }
}

class _RecipeCard extends StatelessWidget {
  const _RecipeCard({
    required this.recipe,
    required this.onTap,
    required this.onToggleFavorite,
  });

  final Recipe recipe;
  final VoidCallback onTap;
  final VoidCallback onToggleFavorite;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: theme.colorScheme.primaryContainer,
          child: Text(
            recipe.emoji,
            style: const TextStyle(fontSize: 24),
          ),
        ),
        title: Text(
          recipe.title,
          style: theme.textTheme.titleMedium,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text('${recipe.timeMinutes} min · ${recipe.servings} servings'),
        trailing: IconButton(
          tooltip: recipe.isFavorite ? 'Remove from favorites' : 'Add to favorites',
          icon: Icon(
            recipe.isFavorite ? Icons.star : Icons.star_border,
            color: recipe.isFavorite
                ? theme.colorScheme.primary
                : theme.colorScheme.outline,
          ),
          onPressed: onToggleFavorite,
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.favoritesOnly});

  final bool favoritesOnly;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('🍽️', style: TextStyle(fontSize: 44)),
          const SizedBox(height: 12),
          Text(
            favoritesOnly ? 'No favorites yet' : 'The recipe box is empty',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 4),
          Text(
            'Tap the star on a recipe to save it here.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
