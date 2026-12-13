import 'package:flutter/material.dart';

import 'package:stress_stress094/models/recipe.dart';
import 'package:stress_stress094/recipe_box.dart';
import 'package:stress_stress094/screens/recipe_detail_screen.dart';

class RecipeListScreen extends StatelessWidget {
  const RecipeListScreen({super.key, required this.box});

  final RecipeBox box;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Recipe Box'),
        centerTitle: false,
      ),
      body: ListenableBuilder(
        listenable: box,
        builder: (context, _) {
          final recipes = box.recipes;
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                child: TextField(
                  onChanged: box.setQuery,
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search),
                    hintText: 'Search recipes',
                    border: const OutlineInputBorder(),
                    suffixIcon: box.query.isEmpty
                        ? null
                        : IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () => box.setQuery(''),
                          ),
                  ),
                ),
              ),
              Expanded(
                child: recipes.isEmpty
                    ? const _EmptyState()
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
                        itemCount: recipes.length,
                        itemBuilder: (context, index) =>
                            _RecipeCard(box: box, recipe: recipes[index]),
                      ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddRecipeSheet(context),
        icon: const Icon(Icons.add),
        label: const Text('Add recipe'),
      ),
    );
  }

  Future<void> _showAddRecipeSheet(BuildContext context) async {
    final titleController = TextEditingController();
    final descriptionController = TextEditingController();
    final ingredientsController = TextEditingController();
    final stepsController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            16,
            16,
            16,
            16 + MediaQuery.of(sheetContext).viewInsets.bottom,
          ),
          child: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'New recipe',
                    style: Theme.of(sheetContext).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: titleController,
                    decoration: const InputDecoration(
                      labelText: 'Title',
                      prefixIcon: Icon(Icons.title),
                    ),
                    validator: (value) =>
                        (value == null || value.trim().isEmpty)
                            ? 'Give the recipe a title'
                            : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: descriptionController,
                    decoration: const InputDecoration(
                      labelText: 'Description',
                      prefixIcon: Icon(Icons.notes),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: ingredientsController,
                    minLines: 2,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      labelText: 'Ingredients (one per line)',
                      prefixIcon: Icon(Icons.checklist),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: stepsController,
                    minLines: 2,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      labelText: 'Steps (one per line)',
                      prefixIcon: Icon(Icons.format_list_numbered),
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: () {
                      if (!(formKey.currentState?.validate() ?? false)) return;
                      Navigator.of(sheetContext).pop();
                      box.addRecipe(
                        emoji: '🍲',
                        title: titleController.text,
                        description: descriptionController.text,
                        ingredients: _splitLines(ingredientsController.text),
                        steps: _splitLines(stepsController.text),
                      );
                    },
                    icon: const Icon(Icons.save),
                    label: const Text('Save recipe'),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );

    titleController.dispose();
    descriptionController.dispose();
    ingredientsController.dispose();
    stepsController.dispose();
  }

  static List<String> _splitLines(String text) => text
      .split('\n')
      .map((line) => line.trim())
      .where((line) => line.isNotEmpty)
      .toList();
}

class _RecipeCard extends StatelessWidget {
  const _RecipeCard({required this.box, required this.recipe});

  final RecipeBox box;
  final Recipe recipe;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => RecipeDetailScreen(box: box, recipeId: recipe.id),
            ),
          );
        },
        leading: CircleAvatar(
          backgroundColor: Theme.of(context).colorScheme.primaryContainer,
          child: Text(recipe.emoji, style: const TextStyle(fontSize: 22)),
        ),
        title: Text(recipe.title),
        subtitle: Text(
          recipe.description,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: recipe.isFavorite
            ? Icon(
                Icons.favorite,
                color: Theme.of(context).colorScheme.primary,
              )
            : const Icon(Icons.chevron_right),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('🍳', style: TextStyle(fontSize: 48)),
          const SizedBox(height: 12),
          Text(
            'No recipes found',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 4),
          Text(
            'Try a different search or add a new recipe.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
