import 'package:flutter/material.dart';

import '../models/recipe.dart';
import '../state/recipe_store.dart';
import 'recipe_detail_screen.dart';

class RecipeListScreen extends StatefulWidget {
  const RecipeListScreen({super.key, required this.store});

  final RecipeStore store;

  @override
  State<RecipeListScreen> createState() => _RecipeListScreenState();
}

class _RecipeListScreenState extends State<RecipeListScreen> {
  String _selectedCategory = 'All';
  bool _favoritesOnly = false;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.store,
      builder: (context, _) {
        final recipes = widget.store.recipes.where((recipe) {
          if (_favoritesOnly && !recipe.isFavorite) return false;
          if (_selectedCategory != 'All' &&
              recipe.category != _selectedCategory) {
            return false;
          }
          return true;
        }).toList();

        return Scaffold(
          appBar: AppBar(
            title: const Text('Recipe Box'),
            actions: [
              IconButton(
                tooltip:
                    _favoritesOnly ? 'Show all recipes' : 'Show favorites only',
                icon: Icon(
                  _favoritesOnly ? Icons.favorite : Icons.favorite_border,
                ),
                onPressed: () =>
                    setState(() => _favoritesOnly = !_favoritesOnly),
              ),
            ],
          ),
          body: Column(
            children: [
              _CategoryFilter(
                categories: ['All', ...widget.store.categories],
                selected: _selectedCategory,
                onSelected: (category) =>
                    setState(() => _selectedCategory = category),
              ),
              Expanded(
                child: recipes.isEmpty
                    ? const _EmptyState()
                    : ListView.builder(
                        padding: const EdgeInsets.only(bottom: 16),
                        itemCount: recipes.length,
                        itemBuilder: (context, index) {
                          final recipe = recipes[index];
                          return _RecipeCard(
                            recipe: recipe,
                            onOpen: () => _openRecipe(recipe.id),
                            onToggleFavorite: () =>
                                widget.store.toggleFavorite(recipe.id),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _openRecipe(String id) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            RecipeDetailScreen(store: widget.store, recipeId: id),
      ),
    );
  }
}

class _CategoryFilter extends StatelessWidget {
  const _CategoryFilter({
    required this.categories,
    required this.selected,
    required this.onSelected,
  });

  final List<String> categories;
  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        children: [
          for (final category in categories)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(category),
                selected: selected == category,
                onSelected: (_) => onSelected(category),
              ),
            ),
        ],
      ),
    );
  }
}

class _RecipeCard extends StatelessWidget {
  const _RecipeCard({
    required this.recipe,
    required this.onOpen,
    required this.onToggleFavorite,
  });

  final Recipe recipe;
  final VoidCallback onOpen;
  final VoidCallback onToggleFavorite;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        leading: Hero(
          tag: 'recipe-emoji-${recipe.id}',
          child: Text(recipe.emoji, style: const TextStyle(fontSize: 28)),
        ),
        title: Text(
          recipe.title,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        subtitle: Text('${recipe.category} · ${recipe.minutes} min'),
        trailing: IconButton(
          tooltip: recipe.isFavorite
              ? 'Remove from favorites'
              : 'Add to favorites',
          icon: Icon(
            recipe.isFavorite ? Icons.favorite : Icons.favorite_border,
            color: recipe.isFavorite ? colorScheme.primary : null,
          ),
          onPressed: onToggleFavorite,
        ),
        onTap: onOpen,
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('🍽️', style: TextStyle(fontSize: 48)),
          const SizedBox(height: 12),
          Text('No recipes here', style: textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(
            'Try another category or clear the favorites filter.',
            style: textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
