import 'package:flutter/material.dart';

import 'package:stress_stress094/recipe_box.dart';

class RecipeDetailScreen extends StatelessWidget {
  const RecipeDetailScreen({super.key, required this.box, required this.recipeId});

  final RecipeBox box;
  final String recipeId;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: box,
      builder: (context, _) {
        final recipe = box.byId(recipeId);
        if (recipe == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: Text('This recipe is no longer available.')),
          );
        }
        return Scaffold(
          appBar: AppBar(
            title: Text(recipe.title),
            actions: [
              IconButton(
                tooltip:
                    recipe.isFavorite ? 'Remove from favorites' : 'Add to favorites',
                icon: Icon(
                  recipe.isFavorite ? Icons.favorite : Icons.favorite_border,
                ),
                onPressed: () => box.toggleFavorite(recipe.id),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Center(
                child: Text(recipe.emoji, style: const TextStyle(fontSize: 72)),
              ),
              const SizedBox(height: 12),
              Text(
                recipe.description,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 24),
              _SectionHeader(
                icon: Icons.checklist,
                label: 'Ingredients',
              ),
              const SizedBox(height: 8),
              Card(
                child: Column(
                  children: [
                    for (int i = 0; i < recipe.ingredients.length; i++)
                      ListTile(
                        dense: true,
                        leading: Icon(
                          Icons.circle,
                          size: 8,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        title: Text(recipe.ingredients[i]),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              _SectionHeader(
                icon: Icons.format_list_numbered,
                label: 'Steps',
              ),
              const SizedBox(height: 8),
              Card(
                child: Column(
                  children: [
                    for (int i = 0; i < recipe.steps.length; i++)
                      ListTile(
                        dense: true,
                        leading: CircleAvatar(
                          radius: 12,
                          backgroundColor:
                              Theme.of(context).colorScheme.primaryContainer,
                          child: Text(
                            '${i + 1}',
                            style: Theme.of(context).textTheme.labelSmall,
                          ),
                        ),
                        title: Text(recipe.steps[i]),
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 8),
        Text(label, style: Theme.of(context).textTheme.titleMedium),
      ],
    );
  }
}
