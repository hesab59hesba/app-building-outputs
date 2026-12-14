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

  void _openRecipe(Recipe recipe) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) =>
            RecipeDetailScreen(box: widget.box, recipeId: recipe.id),
      ),
    );
  }

  Future<void> _addRecipe() async {
    final added = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (context) => AddRecipeScreen(box: widget.box),
      ),
    );
    if (!mounted || added != true) {
      return;
    }
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Recipe added to your box.')));
  }

  void _clearSearch() {
    _searchController.clear();
    widget.box.setQuery('');
  }

  @override
  Widget build(BuildContext context) {
    final box = widget.box;
    final colors = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: box,
      builder: (context, _) {
        final visible = box.visibleRecipes;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Recipe Box'),
            actions: [
              IconButton(
                onPressed: box.toggleFavoritesOnly,
                tooltip: box.favoritesOnly
                    ? 'Show all recipes'
                    : 'Show favorites only',
                icon: Icon(
                  box.favoritesOnly ? Icons.favorite : Icons.favorite_border,
                ),
                color: box.favoritesOnly ? colors.primary : null,
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: _addRecipe,
            icon: const Icon(Icons.add),
            label: const Text('Add recipe'),
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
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
                            onPressed: _clearSearch,
                            tooltip: 'Clear search',
                            icon: const Icon(Icons.clear),
                          ),
                    filled: true,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 40,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: const Text('All'),
                        selected: box.category == null,
                        onSelected: (_) => box.setCategory(null),
                      ),
                    ),
                    for (final category in box.categories)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(category),
                          selected: box.category == category,
                          onSelected: (selected) =>
                              box.setCategory(selected ? category : null),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 4),
              Expanded(
                child: visible.isEmpty
                    ? _EmptyState(
                        filtered: box.hasActiveFilters,
                        onClear: box.clearFilters,
                        onAdd: _addRecipe,
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                        itemCount: visible.length,
                        itemBuilder: (context, index) {
                          final recipe = visible[index];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: RecipeCard(
                              recipe: recipe,
                              onTap: () => _openRecipe(recipe),
                              onToggleFavorite: () =>
                                  box.toggleFavorite(recipe.id),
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
  const _EmptyState({
    required this.filtered,
    required this.onClear,
    required this.onAdd,
  });

  final bool filtered;
  final VoidCallback onClear;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              filtered ? Icons.search_off : Icons.menu_book_outlined,
              size: 56,
              color: colors.onSurfaceVariant,
            ),
            const SizedBox(height: 16),
            Text(
              filtered
                  ? 'No recipes match your filters.'
                  : 'Your recipe box is empty.',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              filtered
                  ? 'Try a different search or category.'
                  : 'Add your first recipe to get started.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            if (filtered)
              OutlinedButton.icon(
                onPressed: onClear,
                icon: const Icon(Icons.filter_alt_off),
                label: const Text('Clear filters'),
              )
            else
              FilledButton.icon(
                onPressed: onAdd,
                icon: const Icon(Icons.add),
                label: const Text('Add a recipe'),
              ),
          ],
        ),
      ),
    );
  }
}
