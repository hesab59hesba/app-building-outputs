import 'package:flutter/material.dart';

import '../store/recipe_store.dart';

class RecipeDetailScreen extends StatelessWidget {
  const RecipeDetailScreen({super.key, required this.store, required this.recipeId});

  final RecipeStore store;
  final int recipeId;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final recipe = store.recipeById(recipeId);
        if (recipe == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: Text('Recipe not found.')),
          );
        }
        final favorite = store.isFavorite(recipe.id);
        return Scaffold(
          appBar: AppBar(
            actions: [
              IconButton(
                tooltip: favorite ? 'Remove from favorites' : 'Add to favorites',
                icon: Icon(
                  favorite ? Icons.favorite : Icons.favorite_border,
                  color: favorite ? Theme.of(context).colorScheme.primary : null,
                ),
                onPressed: () => store.toggleFavorite(recipe.id),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
            children: [
              Hero(
                tag: 'recipe-${recipe.id}',
                child: Center(
                  child: Text(recipe.emoji, style: const TextStyle(fontSize: 72)),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                recipe.title,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 12),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                children: [
                  _MetaChip(icon: Icons.timer_outlined, label: '${recipe.minutes} min'),
                  _MetaChip(icon: Icons.restaurant_outlined, label: '${recipe.servings} servings'),
                  _MetaChip(
                    icon: Icons.format_list_bulleted,
                    label: '${recipe.ingredients.length} ingredients',
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                recipe.description,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 24),
              _SectionTitle('Ingredients'),
              ...recipe.ingredients.map(
                (ingredient) => ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    Icons.check_circle_outline,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  title: Text(ingredient),
                ),
              ),
              const SizedBox(height: 16),
              _SectionTitle('Steps'),
              ...List.generate(
                recipe.steps.length,
                (index) => ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                    radius: 14,
                    backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                    child: Text(
                      '${index + 1}',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            color: Theme.of(context).colorScheme.onPrimaryContainer,
                          ),
                    ),
                  ),
                  title: Text(recipe.steps[index]),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: Icon(icon, size: 18),
      label: Text(label),
      visualDensity: VisualDensity.compact,
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: Theme.of(
        context,
      ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
    );
  }
}
