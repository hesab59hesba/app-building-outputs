import 'package:flutter/material.dart';

import 'recipe_box.dart';

class DetailScreen extends StatelessWidget {
  const DetailScreen({super.key, required this.box, required this.recipeId});

  final RecipeBox box;
  final String recipeId;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: ListenableBuilder(
          listenable: box,
          builder: (context, _) =>
              Text(box.byId(recipeId)?.title ?? 'Recipe'),
        ),
        actions: [
          ListenableBuilder(
            listenable: box,
            builder: (context, _) {
              final recipe = box.byId(recipeId);
              final isFavorite = recipe?.isFavorite ?? false;
              return IconButton(
                tooltip: isFavorite ? 'Remove from favorites' : 'Add to favorites',
                icon: Icon(
                  isFavorite ? Icons.star : Icons.star_border,
                  color: isFavorite ? theme.colorScheme.primary : null,
                ),
                onPressed: () => box.toggleFavorite(recipeId),
              );
            },
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: box,
        builder: (context, _) {
          final recipe = box.byId(recipeId);
          if (recipe == null) {
            return const Center(child: Text('Recipe not found.'));
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              Container(
                height: 140,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: theme.colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(recipe.emoji, style: const TextStyle(fontSize: 64)),
              ),
              const SizedBox(height: 16),
              Text(recipe.title, style: theme.textTheme.headlineSmall),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  Chip(
                    avatar: const Icon(Icons.schedule, size: 18),
                    label: Text('${recipe.timeMinutes} min'),
                  ),
                  Chip(
                    avatar: const Icon(Icons.group, size: 18),
                    label: Text('${recipe.servings} servings'),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text('Ingredients', style: theme.textTheme.titleLarge),
              const SizedBox(height: 8),
              Card(
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    for (final ingredient in recipe.ingredients)
                      ListTile(
                        dense: true,
                        leading: Icon(
                          Icons.check_circle_outline,
                          color: theme.colorScheme.primary,
                          size: 20,
                        ),
                        title: Text(ingredient),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Text('Steps', style: theme.textTheme.titleLarge),
              const SizedBox(height: 8),
              for (var i = 0; i < recipe.steps.length; i++)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CircleAvatar(
                        radius: 12,
                        backgroundColor: theme.colorScheme.primaryContainer,
                        child: Text(
                          '${i + 1}',
                          style: theme.textTheme.labelMedium,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(recipe.steps[i]),
                      ),
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
