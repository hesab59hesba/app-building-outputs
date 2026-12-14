import 'package:flutter/material.dart';

void main() {
  runApp(const RecipeBoxApp());
}

class Recipe {
  const Recipe({
    required this.id,
    required this.title,
    required this.description,
    required this.emoji,
    required this.category,
    required this.minutes,
    required this.ingredients,
    required this.steps,
  });

  final int id;
  final String title;
  final String description;
  final String emoji;
  final String category;
  final int minutes;
  final List<String> ingredients;
  final List<String> steps;
}

class RecipeStore extends ChangeNotifier {
  RecipeStore() {
    _recipes.addAll(const [
      Recipe(
        id: 1,
        title: 'Creamy Tomato Pasta',
        description:
            'A silky weeknight pasta where sweet tomatoes, garlic and a splash '
            'of cream come together in one pan.',
        emoji: '🍝',
        category: 'Dinner',
        minutes: 25,
        ingredients: [
          '250 g spaghetti',
          '2 tbsp olive oil',
          '3 cloves garlic, minced',
          '400 g crushed tomatoes',
          '100 ml heavy cream',
          'Handful of basil leaves',
          'Salt and black pepper',
          'Parmesan, to serve',
        ],
        steps: [
          'Cook the spaghetti in salted water until al dente.',
          'Warm the olive oil and gently fry the garlic for one minute.',
          'Add the tomatoes, season, and simmer for ten minutes.',
          'Stir in the cream and basil and simmer for two more minutes.',
          'Toss the pasta through the sauce and serve with parmesan.',
        ],
      ),
      Recipe(
        id: 2,
        title: 'Avocado Toast',
        description:
            'Crisp sourdough topped with smashed avocado, lemon and a scatter '
            'of chilli flakes. Breakfast in five minutes.',
        emoji: '🥑',
        category: 'Breakfast',
        minutes: 10,
        ingredients: [
          '2 slices sourdough',
          '1 ripe avocado',
          'Half a lemon',
          'Pinch of chilli flakes',
          'Flaky salt',
        ],
        steps: [
          'Toast the sourdough until golden and crisp.',
          'Mash the avocado with lemon juice and a pinch of salt.',
          'Spread over the toast and finish with chilli flakes.',
        ],
      ),
      Recipe(
        id: 3,
        title: 'Coconut Chicken Curry',
        description:
            'A comforting one-pot curry with tender chicken, warming spices and '
            'a creamy coconut sauce.',
        emoji: '🍛',
        category: 'Dinner',
        minutes: 45,
        ingredients: [
          '600 g chicken thighs, cubed',
          '1 onion, diced',
          '2 tbsp curry powder',
          '400 ml coconut milk',
          '2 tomatoes, chopped',
          '1 tbsp grated ginger',
          'Steamed rice, to serve',
        ],
        steps: [
          'Brown the chicken in a heavy pot, then set aside.',
          'Soften the onion, ginger and curry powder for three minutes.',
          'Add the tomatoes and cook until they break down.',
          'Return the chicken, pour in the coconut milk and simmer for 25 minutes.',
          'Serve over steamed rice.',
        ],
      ),
      Recipe(
        id: 4,
        title: 'Berry Smoothie',
        description:
            'A bright, frosty smoothie packed with berries and banana. Great for '
            'a quick breakfast on the move.',
        emoji: '🫐',
        category: 'Drinks',
        minutes: 5,
        ingredients: [
          '1 cup frozen mixed berries',
          '1 banana',
          '150 ml yoghurt',
          '100 ml milk',
          '1 tsp honey',
        ],
        steps: [
          'Add all ingredients to a blender.',
          'Blend until completely smooth.',
          'Pour into a glass and enjoy immediately.',
        ],
      ),
      Recipe(
        id: 5,
        title: 'Chocolate Chip Cookies',
        description:
            'Chewy in the middle, crisp at the edges, and loaded with chocolate '
            'chips. The classic after-school treat.',
        emoji: '🍪',
        category: 'Dessert',
        minutes: 35,
        ingredients: [
          '115 g soft butter',
          '100 g brown sugar',
          '50 g caster sugar',
          '1 egg',
          '1 tsp vanilla extract',
          '180 g flour',
          '1 tsp baking soda',
          '150 g chocolate chips',
        ],
        steps: [
          'Heat the oven to 180°C and line a baking tray.',
          'Cream the butter and sugars, then beat in the egg and vanilla.',
          'Fold in the flour, baking soda and chocolate chips.',
          'Spoon onto the tray and bake for 10–12 minutes.',
          'Cool on the tray for five minutes before moving.',
        ],
      ),
      Recipe(
        id: 6,
        title: 'Greek Salad',
        description:
            'Crunchy cucumber, ripe tomatoes, olives and feta with a simple '
            'oregano dressing. Summer on a plate.',
        emoji: '🥗',
        category: 'Lunch',
        minutes: 15,
        ingredients: [
          '4 tomatoes, cut into wedges',
          '1 cucumber, sliced',
          '1 red onion, thinly sliced',
          '100 g feta',
          'Handful of Kalamata olives',
          '2 tbsp olive oil',
          '1 tsp dried oregano',
        ],
        steps: [
          'Combine the tomatoes, cucumber and onion in a bowl.',
          'Scatter over the olives and crumble in the feta.',
          'Dress with olive oil and oregano just before serving.',
        ],
      ),
    ]);
    _favorites.addAll(const {1, 5});
  }

  final List<Recipe> _recipes = [];
  final Set<int> _favorites = {};
  int _nextId = 100;

  List<Recipe> get recipes => List.unmodifiable(_recipes);

  bool isFavorite(int id) => _favorites.contains(id);

  void toggleFavorite(int id) {
    if (!_favorites.remove(id)) {
      _favorites.add(id);
    }
    notifyListeners();
  }

  void addRecipe({
    required String title,
    required String description,
    required String emoji,
    required String category,
    required int minutes,
    required List<String> ingredients,
    required List<String> steps,
  }) {
    _recipes.insert(
      0,
      Recipe(
        id: _nextId++,
        title: title,
        description: description,
        emoji: emoji,
        category: category,
        minutes: minutes,
        ingredients: ingredients,
        steps: steps,
      ),
    );
    notifyListeners();
  }

  void removeRecipe(int id) {
    _recipes.removeWhere((recipe) => recipe.id == id);
    _favorites.remove(id);
    notifyListeners();
  }
}

class RecipeBoxApp extends StatelessWidget {
  const RecipeBoxApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Recipe Box',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.system,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepOrange,
          brightness: Brightness.light,
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepOrange,
          brightness: Brightness.dark,
        ),
      ),
      home: const RecipeListScreen(),
    );
  }
}

class RecipeListScreen extends StatefulWidget {
  const RecipeListScreen({super.key});

  @override
  State<RecipeListScreen> createState() => _RecipeListScreenState();
}

class _RecipeListScreenState extends State<RecipeListScreen> {
  final RecipeStore _store = RecipeStore();
  String _query = '';
  bool _onlyFavorites = false;

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  void _openAddRecipe() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AddRecipeScreen(store: _store),
      ),
    );
  }

  void _openRecipe(Recipe recipe) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => RecipeDetailScreen(store: _store, recipe: recipe),
      ),
    );
  }

  List<Recipe> _visibleRecipes() {
    final query = _query.trim().toLowerCase();
    return _store.recipes.where((recipe) {
      if (_onlyFavorites && !_store.isFavorite(recipe.id)) {
        return false;
      }
      if (query.isEmpty) {
        return true;
      }
      final haystack = [
        recipe.title,
        recipe.category,
        recipe.description,
        ...recipe.ingredients,
      ].join(' ').toLowerCase();
      return haystack.contains(query);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Recipe Box'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddRecipe,
        icon: const Icon(Icons.add),
        label: const Text('New recipe'),
      ),
      body: ListenableBuilder(
        listenable: _store,
        builder: (context, _) {
          final recipes = _visibleRecipes();

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: TextField(
                  onChanged: (value) => setState(() => _query = value),
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: 'Search recipes, ingredients...',
                    prefixIcon: const Icon(Icons.search),
                    isDense: true,
                    filled: true,
                    fillColor:
                        colorScheme.surfaceContainerHighest.withValues(alpha: 0.6),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: SegmentedButton<bool>(
                  showSelectedIcon: false,
                  segments: const [
                    ButtonSegment(
                      value: false,
                      label: Text('All'),
                      icon: Icon(Icons.menu_book_outlined),
                    ),
                    ButtonSegment(
                      value: true,
                      label: Text('Favorites'),
                      icon: Icon(Icons.favorite_border),
                    ),
                  ],
                  selected: {_onlyFavorites},
                  onSelectionChanged: (selection) {
                    setState(() => _onlyFavorites = selection.first);
                  },
                ),
              ),
              Expanded(
                child: recipes.isEmpty
                    ? _EmptyState(onlyFavorites: _onlyFavorites)
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                        itemCount: recipes.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final recipe = recipes[index];
                          final favorite = _store.isFavorite(recipe.id);
                          return Card(
                            clipBehavior: Clip.antiAlias,
                            margin: EdgeInsets.zero,
                            child: ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              leading: CircleAvatar(
                                radius: 26,
                                backgroundColor: colorScheme.primaryContainer,
                                child: Text(
                                  recipe.emoji,
                                  style: const TextStyle(fontSize: 26),
                                ),
                              ),
                              title: Text(
                                recipe.title,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              subtitle: Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Text(
                                  '${recipe.category} • ${recipe.minutes} min',
                                ),
                              ),
                              trailing: IconButton(
                                tooltip: favorite
                                    ? 'Remove from favorites'
                                    : 'Add to favorites',
                                onPressed: () =>
                                    _store.toggleFavorite(recipe.id),
                                icon: Icon(
                                  favorite
                                      ? Icons.favorite
                                      : Icons.favorite_border,
                                  color: favorite ? Colors.redAccent : null,
                                ),
                              ),
                              onTap: () => _openRecipe(recipe),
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

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onlyFavorites});

  final bool onlyFavorites;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              onlyFavorites ? '💛' : '🍳',
              style: const TextStyle(fontSize: 56),
            ),
            const SizedBox(height: 12),
            Text(
              onlyFavorites ? 'No favorites yet' : 'No recipes found',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              onlyFavorites
                  ? 'Tap the heart on a recipe to save it here.'
                  : 'Try a different search or add a new recipe.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class RecipeDetailScreen extends StatelessWidget {
  const RecipeDetailScreen({
    super.key,
    required this.store,
    required this.recipe,
  });

  final RecipeStore store;
  final Recipe recipe;

  Future<void> _confirmDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete recipe?'),
          content: Text(
            '“${recipe.title}” will be removed from your recipe box.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed == true && context.mounted) {
      store.removeRecipe(recipe.id);
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final current = store.recipes.firstWhere(
          (item) => item.id == recipe.id,
          orElse: () => recipe,
        );
        final favorite = store.isFavorite(current.id);

        return Scaffold(
          appBar: AppBar(
            title: Text(current.category),
            actions: [
              IconButton(
                tooltip: favorite
                    ? 'Remove from favorites'
                    : 'Add to favorites',
                onPressed: () => store.toggleFavorite(current.id),
                icon: Icon(
                  favorite ? Icons.favorite : Icons.favorite_border,
                  color: favorite ? Colors.redAccent : null,
                ),
              ),
              IconButton(
                tooltip: 'Delete recipe',
                onPressed: () => _confirmDelete(context),
                icon: const Icon(Icons.delete_outline),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 28,
                ),
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(28),
                ),
                child: Column(
                  children: [
                    Text(
                      current.emoji,
                      style: const TextStyle(fontSize: 72),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      current.title,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: colorScheme.onPrimaryContainer,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _MetaChip(
                    icon: Icons.restaurant_menu,
                    label: current.category,
                  ),
                  _MetaChip(
                    icon: Icons.schedule,
                    label: '${current.minutes} min',
                  ),
                  _MetaChip(
                    icon: Icons.format_list_bulleted,
                    label: '${current.ingredients.length} ingredients',
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text(current.description, style: theme.textTheme.bodyLarge),
              const SizedBox(height: 28),
              _SectionTitle(
                icon: Icons.shopping_basket_outlined,
                title: 'Ingredients',
              ),
              const SizedBox(height: 8),
              for (final ingredient in current.ingredients)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.check_circle_outline,
                        size: 18,
                        color: colorScheme.primary,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          ingredient,
                          style: theme.textTheme.bodyMedium,
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 28),
              _SectionTitle(
                icon: Icons.soup_kitchen_outlined,
                title: 'Method',
              ),
              const SizedBox(height: 8),
              for (var index = 0; index < current.steps.length; index++)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CircleAvatar(
                        radius: 13,
                        backgroundColor: colorScheme.secondaryContainer,
                        child: Text(
                          '${index + 1}',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: colorScheme.onSecondaryContainer,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          current.steps[index],
                          style: theme.textTheme.bodyMedium,
                        ),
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
      side: BorderSide.none,
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.icon, required this.title});

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Icon(icon, size: 20, color: theme.colorScheme.primary),
        const SizedBox(width: 8),
        Text(
          title,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}

class AddRecipeScreen extends StatefulWidget {
  const AddRecipeScreen({super.key, required this.store});

  final RecipeStore store;

  @override
  State<AddRecipeScreen> createState() => _AddRecipeScreenState();
}

class _AddRecipeScreenState extends State<AddRecipeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _emojiController = TextEditingController();
  final _categoryController = TextEditingController();
  final _minutesController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _ingredientsController = TextEditingController();
  final _stepsController = TextEditingController();

  @override
  void dispose() {
    _titleController.dispose();
    _emojiController.dispose();
    _categoryController.dispose();
    _minutesController.dispose();
    _descriptionController.dispose();
    _ingredientsController.dispose();
    _stepsController.dispose();
    super.dispose();
  }

  List<String> _lines(String value) {
    return value
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final emoji = _emojiController.text.trim();
    final category = _categoryController.text.trim();
    final description = _descriptionController.text.trim();

    widget.store.addRecipe(
      title: _titleController.text.trim(),
      description: description.isEmpty
          ? 'A new recipe waiting to be cooked.'
          : description,
      emoji: emoji.isEmpty ? '🍽️' : emoji,
      category: category.isEmpty ? 'Other' : category,
      minutes: int.tryParse(_minutesController.text.trim()) ?? 0,
      ingredients: _lines(_ingredientsController.text),
      steps: _lines(_stepsController.text),
    );

    Navigator.of(context).pop();
  }

  InputDecoration _decoration(String label, String hint) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      alignLabelWithHint: true,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('New recipe'),
        actions: [
          TextButton(
            onPressed: _save,
            child: const Text('Save'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
          children: [
            TextFormField(
              controller: _titleController,
              textInputAction: TextInputAction.next,
              textCapitalization: TextCapitalization.sentences,
              decoration: _decoration('Title', 'e.g. Lemon pancakes'),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Give your recipe a title';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _emojiController,
                    textInputAction: TextInputAction.next,
                    decoration: _decoration('Emoji', '🍋'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _categoryController,
                    textInputAction: TextInputAction.next,
                    textCapitalization: TextCapitalization.words,
                    decoration: _decoration('Category', 'Dinner'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _minutesController,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.next,
              decoration: _decoration('Minutes', '30'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _descriptionController,
              minLines: 2,
              maxLines: 4,
              textCapitalization: TextCapitalization.sentences,
              decoration: _decoration(
                'Description',
                'What makes this recipe special?',
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _ingredientsController,
              minLines: 4,
              maxLines: 8,
              textCapitalization: TextCapitalization.sentences,
              decoration: _decoration(
                'Ingredients',
                'One ingredient per line',
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _stepsController,
              minLines: 4,
              maxLines: 10,
              textCapitalization: TextCapitalization.sentences,
              decoration: _decoration(
                'Method',
                'One step per line',
              ),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.save_outlined),
              label: const Text('Add to recipe box'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
