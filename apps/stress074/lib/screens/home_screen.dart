import 'package:flutter/material.dart';

import '../state/recipe_box.dart';
import '../util/category_icons.dart';
import 'add_recipe_sheet.dart';
import 'recipe_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.box});

  final RecipeBox box;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _favoritesOnly = false;
  String _query = '';

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.box,
      builder: (context, _) {
        final query = _query.trim().toLowerCase();
        final recipes = widget.box.recipes.where((recipe) {
          if (_favoritesOnly && !recipe.isFavorite) return false;
          if (query.isNotEmpty &&
              !recipe.title.toLowerCase().contains(query) &&
              !recipe.category.toLowerCase().contains(query)) {
            return false;
          }
          return true;
        }).toList();

        return Scaffold(
          appBar: AppBar(
            title: const Text('Stress stress074'),
            centerTitle: false,
            actions: [
              IconButton(
                tooltip: 'Favorites only',
                onPressed: () => setState(() => _favoritesOnly = !_favoritesOnly),
                icon: Icon(
                  _favoritesOnly ? Icons.favorite : Icons.favorite_border,
                ),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => showAddRecipeSheet(context, widget.box),
            icon: const Icon(Icons.add),
            label: const Text('New recipe'),
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: TextField(
                  onChanged: (value) => setState(() => _query = value),
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _query.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'Clear search',
                            icon: const Icon(Icons.close),
                            onPressed: () => setState(() => _query = ''),
                          ),
                    hintText: 'Search recipes or categories',
                    border: const OutlineInputBorder(),
                  ),
                ),
              ),
              Expanded(
                child: recipes.isEmpty
                    ? _EmptyState(favoritesOnly: _favoritesOnly, searched: query.isNotEmpty)
                    : ListView.builder(
                        padding: const EdgeInsets.only(bottom: 96),
                        itemCount: recipes.length,
                        itemBuilder: (context, index) {
                          final recipe = recipes[index];
                          return Card(
                            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            clipBehavior: Clip.antiAlias,
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: Theme.of(context)
                                    .colorScheme
                                    .primaryContainer,
                                foregroundColor: Theme.of(context)
                                    .colorScheme
                                    .onPrimaryContainer,
                                child: Icon(categoryIcon(recipe.category)),
                              ),
                              title: Text(
                                recipe.title,
                                style: const TextStyle(fontWeight: FontWeight.w600),
                              ),
                              subtitle: Text(
                                '${recipe.category} · ${recipe.minutes} min · serves ${recipe.servings}',
                              ),
                              trailing: IconButton(
                                tooltip: recipe.isFavorite
                                    ? 'Remove from favorites'
                                    : 'Add to favorites',
                                icon: Icon(
                                  recipe.isFavorite
                                      ? Icons.favorite
                                      : Icons.favorite_border,
                                  color: recipe.isFavorite
                                      ? Theme.of(context).colorScheme.primary
                                      : null,
                                ),
                                onPressed: () => widget.box.toggleFavorite(recipe.id),
                              ),
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => RecipeDetailScreen(
                                      box: widget.box,
                                      recipeId: recipe.id,
                                    ),
                                  ),
                                );
                              },
                            ),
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
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.favoritesOnly, required this.searched});

  final bool favoritesOnly;
  final bool searched;

  @override
  Widget build(BuildContext context) {
    final message = searched
        ? 'No recipes match your search.'
        : favoritesOnly
            ? 'No favorites yet. Tap the heart on a recipe to save it.'
            : 'The recipe box is empty. Add your first recipe!';
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            favoritesOnly ? Icons.favorite_border : Icons.menu_book_outlined,
            size: 56,
            color: Theme.of(context).colorScheme.outline,
          ),
          const SizedBox(height: 12),
          Text(
            message,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ],
      ),
    );
  }
}
