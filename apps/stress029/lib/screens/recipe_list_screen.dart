import 'package:flutter/material.dart';

import '../models/recipe.dart';
import '../state/recipe_box.dart';
import 'add_recipe_sheet.dart';
import 'recipe_detail_screen.dart';

class RecipeListScreen extends StatefulWidget {
  const RecipeListScreen({super.key, required this.box});

  final RecipeBox box;

  @override
  State<RecipeListScreen> createState() => _RecipeListScreenState();
}

class _RecipeListScreenState extends State<RecipeListScreen> {
  String _query = '';
  bool _favoritesOnly = false;
  String? _category;

  List<Recipe> _filtered() {
    final q = _query.trim().toLowerCase();
    return widget.box.recipes.where((r) {
      if (_favoritesOnly && !r.isFavorite) return false;
      if (_category != null && r.category != _category) return false;
      if (q.isEmpty) return true;
      return r.title.toLowerCase().contains(q) ||
          r.category.toLowerCase().contains(q) ||
          r.ingredients.any((i) => i.toLowerCase().contains(q));
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final box = widget.box;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Recipe Box'),
        centerTitle: false,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => AddRecipeSheet.show(context, box),
        icon: const Icon(Icons.add),
        label: const Text('New recipe'),
      ),
      body: ListenableBuilder(
        listenable: box,
        builder: (context, _) {
          final recipes = _filtered();
          return CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${box.recipes.length} recipes in your box',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        onChanged: (value) => setState(() => _query = value),
                        decoration: InputDecoration(
                          hintText: 'Search recipes or ingredients…',
                          prefixIcon: const Icon(Icons.search),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          isDense: true,
                        ),
                      ),
                      const SizedBox(height: 12),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            FilterChip(
                              selected: _favoritesOnly,
                              label: const Text('Favorites'),
                              onSelected: (selected) => setState(
                                  () => _favoritesOnly = selected),
                            ),
                            const SizedBox(width: 8),
                            _CategoryChip(
                              label: 'All',
                              selected: _category == null,
                              onSelected: () =>
                                  setState(() => _category = null),
                            ),
                            for (final category in box.categories) ...[
                              const SizedBox(width: 8),
                              _CategoryChip(
                                label: category,
                                selected: _category == category,
                                onSelected: () =>
                                    setState(() => _category = category),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (recipes.isEmpty)
                const _EmptyState()
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                  sliver: SliverList.separated(
                    itemCount: recipes.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final recipe = recipes[index];
                      return Card(
                        margin: EdgeInsets.zero,
                        child: ListTile(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          leading: CircleAvatar(
                            backgroundColor:
                                colorScheme.secondaryContainer,
                            child: Text(
                              recipe.emoji,
                              style: const TextStyle(fontSize: 20),
                            ),
                          ),
                          title: Text(recipe.title),
                          subtitle: Text(
                            '${recipe.category} • ${recipe.minutes} min • '
                            '${recipe.ingredients.length} ingredients',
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
                                  ? colorScheme.error
                                  : null,
                            ),
                            onPressed: () => box.toggleFavorite(recipe.id),
                          ),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => RecipeDetailScreen(
                                  box: box,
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
          );
        },
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onSelected(),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SliverFillRemaining(
      hasScrollBody: false,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('🍽️', style: theme.textTheme.displayLarge),
            const SizedBox(height: 12),
            Text(
              'No recipes match',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              'Try clearing the search or filters,\nor add a new recipe with the button below.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
