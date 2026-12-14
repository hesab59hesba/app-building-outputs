import 'package:flutter/material.dart';

import '../models/recipe.dart';
import '../state/recipe_box.dart';
import '../widgets/meta_chip.dart';

class RecipeDetailScreen extends StatelessWidget {
  const RecipeDetailScreen({
    super.key,
    required this.box,
    required this.recipe,
  });

  final RecipeBox box;
  final Recipe recipe;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    return ListenableBuilder(
      listenable: box,
      builder: (BuildContext context, Widget? child) {
        final bool isFavorite = box.isFavorite(recipe.id);
        final int prepared = box.preparedCount(recipe.id);
        return Scaffold(
          appBar: AppBar(
            actions: <Widget>[
              IconButton(
                tooltip:
                    isFavorite ? 'Remove from favorites' : 'Save to favorites',
                isSelected: isFavorite,
                icon: const Icon(Icons.favorite_border),
                selectedIcon: Icon(Icons.favorite, color: scheme.primary),
                onPressed: () => box.toggleFavorite(recipe.id),
              ),
              const SizedBox(width: 4),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 40),
            children: <Widget>[
              Center(
                child: Hero(
                  tag: 'recipe-emoji-${recipe.id}',
                  child: Container(
                    width: 128,
                    height: 128,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer,
                      borderRadius: BorderRadius.circular(36),
                    ),
                    child: Text(
                      recipe.emoji,
                      style: const TextStyle(fontSize: 68),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                recipe.title,
                textAlign: TextAlign.center,
                style: text.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.4,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                recipe.description,
                textAlign: TextAlign.center,
                style: text.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  MetaChip(
                    icon: Icons.schedule,
                    label: '${recipe.minutes} min',
                  ),
                  MetaChip(
                    icon: Icons.people_outline,
                    label: 'Serves ${recipe.servings}',
                  ),
                  MetaChip(
                    icon: Icons.local_dining_outlined,
                    label: recipe.category,
                  ),
                  MetaChip(
                    icon: Icons.signal_cellular_alt,
                    label: recipe.difficulty,
                  ),
                ],
              ),
              const SizedBox(height: 28),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Ingredients',
                          style: text.titleLarge
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '$prepared of ${recipe.ingredients.length} prepared',
                          style: text.bodySmall
                              ?.copyWith(color: scheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                  if (prepared > 0)
                    TextButton(
                      onPressed: () => box.resetPrepared(recipe.id),
                      child: const Text('Reset'),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              Material(
                color: scheme.surfaceContainerLow,
                borderRadius: BorderRadius.circular(22),
                clipBehavior: Clip.antiAlias,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Column(
                    children: <Widget>[
                      for (int i = 0; i < recipe.ingredients.length; i++)
                        CheckboxListTile(
                          value: box.isIngredientChecked(recipe.id, i),
                          onChanged: (_) => box.toggleIngredient(recipe.id, i),
                          controlAffinity: ListTileControlAffinity.leading,
                          contentPadding:
                              const EdgeInsets.symmetric(horizontal: 6),
                          visualDensity: VisualDensity.compact,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          checkboxShape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(5),
                          ),
                          title: Text(
                            recipe.ingredients[i],
                            style: text.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w500,
                              color: box.isIngredientChecked(recipe.id, i)
                                  ? scheme.onSurfaceVariant
                                  : null,
                              decoration: box.isIngredientChecked(recipe.id, i)
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 28),
              Text(
                'Steps',
                style: text.titleLarge?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              for (int i = 0; i < recipe.steps.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        CircleAvatar(
                          radius: 14,
                          backgroundColor: scheme.primaryContainer,
                          child: Text(
                            '${i + 1}',
                            style: text.labelMedium?.copyWith(
                              color: scheme.onPrimaryContainer,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              recipe.steps[i],
                              style: text.bodyMedium?.copyWith(height: 1.45),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              if (recipe.tip != null && recipe.tip!.isNotEmpty) ...<Widget>[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: scheme.secondaryContainer,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Icon(
                        Icons.lightbulb_outline,
                        color: scheme.onSecondaryContainer,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              "Cook's tip",
                              style: text.labelLarge?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: scheme.onSecondaryContainer,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              recipe.tip!,
                              style: text.bodyMedium?.copyWith(
                                color: scheme.onSecondaryContainer,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
