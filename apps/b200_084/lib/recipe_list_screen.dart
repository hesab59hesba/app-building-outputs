import 'package:flutter/material.dart';

import 'recipe.dart';
import 'recipe_detail_screen.dart';
import 'recipe_store.dart';

class RecipeListScreen extends StatefulWidget {
  const RecipeListScreen({super.key, required this.store});

  final RecipeStore store;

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

  void _clearFilters() {
    _searchController.clear();
    widget.store.setQuery('');
    widget.store.setCategory('All');
  }

  void _openRecipe(Recipe recipe) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (BuildContext context) => RecipeDetailScreen(
          store: widget.store,
          recipeId: recipe.id,
        ),
      ),
    );
  }

  Future<void> _showAddRecipe() async {
    final List<String> categories = widget.store.categories
        .where((String category) => category != 'All')
        .toList(growable: false);
    final Recipe? recipe = await showDialog<Recipe>(
      context: context,
      builder: (BuildContext context) => _AddRecipeDialog(
        categories: categories.isEmpty ? const <String>['Dinner'] : categories,
      ),
    );
    if (recipe == null || !mounted) {
      return;
    }
    widget.store.addRecipe(recipe);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${recipe.title} added to your recipe box.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Recipe Box'),
        actions: <Widget>[
          ListenableBuilder(
            listenable: widget.store,
            builder: (BuildContext context, Widget? child) {
              return Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Center(
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Icon(Icons.favorite, size: 16, color: scheme.primary),
                        const SizedBox(width: 4),
                        Text(
                          '${widget.store.favoriteCount}',
                          style: text.labelLarge,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: widget.store,
        builder: (BuildContext context, Widget? child) {
          final List<Recipe> recipes = widget.store.recipes;
          final bool hasFilters = widget.store.query.trim().isNotEmpty ||
              widget.store.selectedCategory != 'All';

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 104),
            children: <Widget>[
              TextField(
                controller: _searchController,
                onChanged: widget.store.setQuery,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: 'Search recipes or ingredients',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: widget.store.query.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Clear search',
                          onPressed: () {
                            _searchController.clear();
                            widget.store.setQuery('');
                          },
                          icon: const Icon(Icons.close),
                        ),
                  filled: true,
                  fillColor: scheme.surfaceContainerHighest.withValues(alpha: 0.6),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                height: 40,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: widget.store.categories.length,
                  separatorBuilder: (BuildContext context, int index) =>
                      const SizedBox(width: 8),
                  itemBuilder: (BuildContext context, int index) {
                    final String category = widget.store.categories[index];
                    return ChoiceChip(
                      label: Text(category),
                      selected: widget.store.selectedCategory == category,
                      showCheckmark: false,
                      onSelected: (bool selected) {
                        widget.store.setCategory(category);
                      },
                    );
                  },
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: <Widget>[
                  Text(
                    '${recipes.length} ${recipes.length == 1 ? 'recipe' : 'recipes'}',
                    style: text.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Spacer(),
                  if (hasFilters)
                    TextButton(
                      onPressed: _clearFilters,
                      child: const Text('Clear filters'),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              if (recipes.isEmpty)
                _EmptyState(
                  hasFilters: hasFilters,
                  onReset: _clearFilters,
                  onAdd: _showAddRecipe,
                )
              else
                ...recipes.map(
                  (Recipe recipe) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _RecipeCard(
                      recipe: recipe,
                      store: widget.store,
                      onTap: () => _openRecipe(recipe),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddRecipe,
        icon: const Icon(Icons.add),
        label: const Text('Add recipe'),
      ),
    );
  }
}

class _RecipeCard extends StatelessWidget {
  const _RecipeCard({
    required this.recipe,
    required this.store,
    required this.onTap,
  });

  final Recipe recipe;
  final RecipeStore store;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final bool isFavorite = store.isFavorite(recipe.id);

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: scheme.surfaceContainerLow,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: scheme.outlineVariant.withValues(alpha: 0.5),
        ),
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
                child: Material(
                  color: Colors.transparent,
                  child: Container(
                    width: 82,
                    height: 82,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: recipe.accent.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      recipe.emoji,
                      style: const TextStyle(fontSize: 42),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            recipe.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: text.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: isFavorite
                              ? 'Remove from favorites'
                              : 'Add to favorites',
                          visualDensity: VisualDensity.compact,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(
                            minWidth: 36,
                            minHeight: 36,
                          ),
                          onPressed: () => store.toggleFavorite(recipe.id),
                          icon: Icon(
                            isFavorite
                                ? Icons.favorite
                                : Icons.favorite_border,
                            size: 21,
                            color: isFavorite ? scheme.primary : null,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      recipe.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 9),
                    Wrap(
                      spacing: 12,
                      runSpacing: 6,
                      children: <Widget>[
                        _RecipeMeta(
                          icon: Icons.schedule,
                          label: '${recipe.minutes} min',
                        ),
                        _RecipeMeta(
                          icon: Icons.people_outline,
                          label: '${recipe.servings} servings',
                        ),
                        _RecipeMeta(
                          icon: Icons.local_dining,
                          label: recipe.category,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RecipeMeta extends StatelessWidget {
  const _RecipeMeta({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(icon, size: 14, color: scheme.onSurfaceVariant),
        const SizedBox(width: 4),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
        ),
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.hasFilters,
    required this.onReset,
    required this.onAdd,
  });

  final bool hasFilters;
  final VoidCallback onReset;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 24),
      child: Column(
        children: <Widget>[
          Text(
            hasFilters ? '🔍' : '🍳',
            style: const TextStyle(fontSize: 56),
          ),
          const SizedBox(height: 12),
          Text(
            hasFilters ? 'No recipes found' : 'Your recipe box is empty',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 6),
          Text(
            hasFilters
                ? 'Try another search or category.'
                : 'Add your first favorite recipe to get started.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
          ),
          const SizedBox(height: 18),
          if (hasFilters)
            OutlinedButton.icon(
              onPressed: onReset,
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
    );
  }
}

class _AddRecipeDialog extends StatefulWidget {
  const _AddRecipeDialog({required this.categories});

  final List<String> categories;

  @override
  State<_AddRecipeDialog> createState() => _AddRecipeDialogState();
}

class _AddRecipeDialogState extends State<_AddRecipeDialog> {
  static const List<String> _emojiOptions = <String>[
    '🍳',
    '🥗',
    '🍝',
    '🍲',
    '🥞',
    '🍰',
    '🍪',
    '🥑',
    '🌮',
    '🍜',
  ];

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _minutesController =
      TextEditingController(text: '30');
  final TextEditingController _servingsController =
      TextEditingController(text: '2');
  final TextEditingController _ingredientsController = TextEditingController();
  final TextEditingController _stepsController = TextEditingController();

  late String _category = widget.categories.contains('Dinner')
      ? 'Dinner'
      : widget.categories.first;
  String _emoji = '🍳';

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _minutesController.dispose();
    _servingsController.dispose();
    _ingredientsController.dispose();
    _stepsController.dispose();
    super.dispose();
  }

  String? _required(String? value, String message) {
    return (value ?? '').trim().isEmpty ? message : null;
  }

  String? _positiveNumber(String? value, String message) {
    final int? parsed = int.tryParse((value ?? '').trim());
    return parsed == null || parsed <= 0 ? message : null;
  }

  List<String> _lines(TextEditingController controller) {
    return controller.text
        .split('\n')
        .map((String line) => line.trim())
        .where((String line) => line.isNotEmpty)
        .toList(growable: false);
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    final String description = _descriptionController.text.trim();
    final List<String> ingredients = _lines(_ingredientsController);
    final List<String> steps = _lines(_stepsController);
    Navigator.of(context).pop(
      Recipe(
        id: 'custom-${DateTime.now().microsecondsSinceEpoch}',
        title: _titleController.text.trim(),
        description: description.isEmpty
            ? 'A recipe from my personal collection.'
            : description,
        category: _category,
        emoji: _emoji,
        minutes: int.parse(_minutesController.text.trim()),
        servings: int.parse(_servingsController.text.trim()),
        ingredients: ingredients,
        steps: steps,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('New recipe'),
      content: SizedBox(
        width: 520,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                TextFormField(
                  controller: _titleController,
                  autofocus: true,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(labelText: 'Recipe name'),
                  validator: (String? value) =>
                      _required(value, 'Give your recipe a name'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _descriptionController,
                  textCapitalization: TextCapitalization.sentences,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Short description (optional)',
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(
                      child: TextFormField(
                        controller: _minutesController,
                        keyboardType: TextInputType.number,
                        decoration:
                            const InputDecoration(labelText: 'Minutes'),
                        validator: (String? value) =>
                            _positiveNumber(value, 'Enter minutes'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _servingsController,
                        keyboardType: TextInputType.number,
                        decoration:
                            const InputDecoration(labelText: 'Servings'),
                        validator: (String? value) =>
                            _positiveNumber(value, 'Enter servings'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _category,
                  decoration: const InputDecoration(labelText: 'Category'),
                  items: widget.categories
                      .map(
                        (String category) => DropdownMenuItem<String>(
                          value: category,
                          child: Text(category),
                        ),
                      )
                      .toList(growable: false),
                  onChanged: (String? value) {
                    if (value != null) {
                      setState(() => _category = value);
                    }
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _emoji,
                  decoration: const InputDecoration(labelText: 'Recipe icon'),
                  items: _emojiOptions
                      .map(
                        (String emoji) => DropdownMenuItem<String>(
                          value: emoji,
                          child: Text('$emoji  Recipe icon'),
                        ),
                      )
                      .toList(growable: false),
                  onChanged: (String? value) {
                    if (value != null) {
                      setState(() => _emoji = value);
                    }
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _ingredientsController,
                  maxLines: 4,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Ingredients',
                    hintText: 'One ingredient per line',
                    alignLabelWithHint: true,
                  ),
                  validator: (String? value) =>
                      _required(value, 'Add at least one ingredient'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _stepsController,
                  maxLines: 4,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Method',
                    hintText: 'One step per line',
                    alignLabelWithHint: true,
                  ),
                  validator: (String? value) =>
                      _required(value, 'Add at least one step'),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _submit,
          child: const Text('Save recipe'),
        ),
      ],
    );
  }
}
