import 'package:flutter/material.dart';

import '../models/recipe.dart';
import '../state/recipe_box.dart';
import '../widgets/meta_chip.dart';
import 'add_recipe_sheet.dart';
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

  Future<void> _openAddRecipe() async {
    final Recipe? recipe = await showModalBottomSheet<Recipe>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (BuildContext context) => const AddRecipeSheet(),
    );
    if (recipe == null || !mounted) {
      return;
    }
    _searchController.clear();
    widget.box
      ..resetFilters()
      ..addRecipe(recipe);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Added "${recipe.title}" to your recipe box')),
    );
  }

  void _openRecipe(Recipe recipe) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) =>
            RecipeDetailScreen(box: widget.box, recipe: recipe),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return ListenableBuilder(
      listenable: widget.box,
      builder: (BuildContext context, Widget? child) {
        final List<Recipe> visible = widget.box.visibleRecipes;
        final List<String> categories = widget.box.categories;
        return Scaffold(
          appBar: AppBar(
            title: const Text('Recipe Box'),
            actions: <Widget>[
              IconButton(
                tooltip: widget.box.favoritesOnly
                    ? 'Show all recipes'
                    : 'Show favorites only',
                isSelected: widget.box.favoritesOnly,
                icon: const Icon(Icons.favorite_border),
                selectedIcon: Icon(Icons.favorite, color: scheme.primary),
                onPressed: () =>
                    widget.box.setFavoritesOnly(!widget.box.favoritesOnly),
              ),
              const SizedBox(width: 4),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: _openAddRecipe,
            icon: const Icon(Icons.add),
            label: const Text('New recipe'),
          ),
          body: Column(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
                child: TextField(
                  controller: _searchController,
                  textInputAction: TextInputAction.search,
                  onChanged: widget.box.setQuery,
                  decoration: InputDecoration(
                    hintText: 'Search recipes or ingredients',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: widget.box.query.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'Clear search',
                            icon: const Icon(Icons.close),
                            onPressed: () {
                              _searchController.clear();
                              widget.box.setQuery('');
                            },
                          ),
                    filled: true,
                    fillColor: scheme.surfaceContainerHighest,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(28),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                  ),
                ),
              ),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: <Widget>[
                    ChoiceChip(
                      label: const Text('All'),
                      showCheckmark: false,
                      selected: widget.box.category == null,
                      onSelected: (bool selected) =>
                          widget.box.setCategory(null),
                    ),
                    for (final String category in categories) ...<Widget>[
                      const SizedBox(width: 8),
                      ChoiceChip(
                        label: Text(category),
                        showCheckmark: false,
                        selected: widget.box.category == category,
                        onSelected: (bool selected) =>
                            widget.box.setCategory(selected ? category : null),
                      ),
                    ],
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        _summaryLabel(visible.length),
                        style: Theme.of(context)
                            .textTheme
                            .labelLarge
                            ?.copyWith(color: scheme.onSurfaceVariant),
                      ),
                    ),
                    if (widget.box.favoritesOnly)
                      Icon(Icons.favorite, size: 16, color: scheme.primary),
                  ],
                ),
              ),
              Expanded(
                child: visible.isEmpty
                    ? _EmptyState(
                        boxIsEmpty: widget.box.recipes.isEmpty,
                        favoritesOnly: widget.box.favoritesOnly,
                        onReset: () {
                          _searchController.clear();
                          widget.box.resetFilters();
                        },
                        onAdd: _openAddRecipe,
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                        itemCount: visible.length,
                        separatorBuilder: (BuildContext context, int index) =>
                            const SizedBox(height: 12),
                        itemBuilder: (BuildContext context, int index) {
                          final Recipe recipe = visible[index];
                          return _RecipeCard(
                            recipe: recipe,
                            isFavorite: widget.box.isFavorite(recipe.id),
                            onTap: () => _openRecipe(recipe),
                            onFavorite: () =>
                                widget.box.toggleFavorite(recipe.id),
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

  String _summaryLabel(int count) {
    final String noun = count == 1 ? 'recipe' : 'recipes';
    if (widget.box.favoritesOnly) {
      return '$count favorite $noun';
    }
    return '$count $noun';
  }
}

class _RecipeCard extends StatelessWidget {
  const _RecipeCard({
    required this.recipe,
    required this.isFavorite,
    required this.onTap,
    required this.onFavorite,
  });

  final Recipe recipe;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback onFavorite;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: scheme.surfaceContainerLow,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Hero(
                tag: 'recipe-emoji-${recipe.id}',
                child: Container(
                  width: 64,
                  height: 64,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: scheme.primaryContainer,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Text(
                    recipe.emoji,
                    style: const TextStyle(fontSize: 32),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        recipe.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      recipe.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodySmall
                          ?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: <Widget>[
                        MetaChip(
                          icon: Icons.schedule,
                          label: '${recipe.minutes} min',
                        ),
                        MetaChip(
                          icon: Icons.people_outline,
                          label: '${recipe.servings}',
                        ),
                        MetaChip(
                          icon: Icons.local_dining_outlined,
                          label: recipe.category,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: isFavorite ? 'Remove from favorites' : 'Save favorite',
                onPressed: onFavorite,
                isSelected: isFavorite,
                icon: const Icon(Icons.favorite_border),
                selectedIcon: Icon(Icons.favorite, color: scheme.primary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.boxIsEmpty,
    required this.favoritesOnly,
    required this.onReset,
    required this.onAdd,
  });

  final bool boxIsEmpty;
  final bool favoritesOnly;
  final VoidCallback onReset;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final String title;
    final String message;
    if (boxIsEmpty) {
      title = 'Your recipe box is empty';
      message = 'Add your first recipe and it will live here for this session.';
    } else if (favoritesOnly) {
      title = 'No favorites yet';
      message = 'Tap the heart on a recipe to keep it close at hand.';
    } else {
      title = 'No recipes match';
      message = 'Try a different search term or clear your filters.';
    }
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(32, 8, 32, 80),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(
              boxIsEmpty ? Icons.menu_book_outlined : Icons.search_off,
              size: 56,
              color: scheme.primary,
            ),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 20),
            if (boxIsEmpty)
              FilledButton.icon(
                onPressed: onAdd,
                icon: const Icon(Icons.add),
                label: const Text('Add a recipe'),
              )
            else
              OutlinedButton.icon(
                onPressed: onReset,
                icon: const Icon(Icons.filter_alt_off_outlined),
                label: const Text('Clear filters'),
              ),
          ],
        ),
      ),
    );
  }
}
