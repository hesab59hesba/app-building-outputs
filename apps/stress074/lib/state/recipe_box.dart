import 'package:flutter/foundation.dart';

import '../models/recipe.dart';

class RecipeBox extends ChangeNotifier {
  RecipeBox() : _recipes = List.of(_seed);

  static int _nextId = 0;

  static String newId() =>
      'r${DateTime.now().microsecondsSinceEpoch}-${_nextId++}';

  static const List<Recipe> _seed = [
    Recipe(
      id: 'seed-honey-garlic-chicken',
      title: 'Honey Garlic Chicken',
      category: 'Main',
      description: 'Sticky, garlicky chicken with a glossy honey-soy glaze.',
      minutes: 35,
      servings: 2,
      isFavorite: true,
      ingredients: [
        '4 boneless chicken thighs',
        '3 tbsp honey',
        '2 tbsp soy sauce',
        '4 garlic cloves, minced',
        '1 tbsp olive oil',
        '1 tsp apple cider vinegar',
        'Fresh parsley, to garnish',
      ],
      steps: [
        'Pat the chicken dry and season with salt and pepper.',
        'Heat the oil in a skillet over medium heat and sear the chicken for 5 minutes per side until golden.',
        'Whisk the honey, soy sauce, garlic, and vinegar in a small bowl.',
        'Pour the sauce over the chicken and simmer for 5-7 minutes until sticky and cooked through.',
        'Rest for 2 minutes, spoon the glaze over the top, and garnish with parsley.',
      ],
    ),
    Recipe(
      id: 'seed-mushroom-risotto',
      title: 'Creamy Mushroom Risotto',
      category: 'Main',
      description: 'Slow-stirred arborio rice with mushrooms and parmesan.',
      minutes: 45,
      servings: 4,
      ingredients: [
        '1.5 cups arborio rice',
        '300 g mushrooms, sliced',
        '4 cups warm vegetable stock',
        '1 onion, finely chopped',
        '0.5 cup grated parmesan',
        '3 tbsp butter',
        '0.5 cup white wine (optional)',
      ],
      steps: [
        'Melt half the butter in a wide pan and soften the onion for 3 minutes.',
        'Add the mushrooms and cook until they release their juices and brown.',
        'Stir in the rice and toast for 2 minutes until the edges turn translucent.',
        'Add the wine if using, then ladle in warm stock one scoop at a time, stirring until absorbed.',
        'When the rice is creamy and al dente, beat in the remaining butter and the parmesan.',
      ],
    ),
    Recipe(
      id: 'seed-fluffy-pancakes',
      title: 'Fluffy Pancakes',
      category: 'Breakfast',
      description: 'Tall, cloud-like pancakes that soak up syrup beautifully.',
      minutes: 20,
      servings: 4,
      isFavorite: true,
      ingredients: [
        '2 cups all-purpose flour',
        '2 tbsp sugar',
        '2 tsp baking powder',
        '0.5 tsp salt',
        '2 eggs',
        '1.5 cups milk',
        '3 tbsp melted butter',
      ],
      steps: [
        'Whisk the flour, sugar, baking powder, and salt in a large bowl.',
        'In another bowl beat the eggs with the milk and melted butter.',
        'Fold the wet mixture into the dry ingredients until just combined; a few lumps are fine.',
        'Cook 0.25-cup portions on a buttered griddle over medium heat until bubbles pop on top.',
        'Flip and cook 1-2 minutes more until golden. Serve warm with syrup.',
      ],
    ),
    Recipe(
      id: 'seed-greek-chickpea-salad',
      title: 'Greek Chickpea Salad',
      category: 'Salad',
      description: 'A crunchy, briny no-cook lunch ready in fifteen minutes.',
      minutes: 15,
      servings: 2,
      ingredients: [
        '1 can chickpeas, drained and rinsed',
        '1 cucumber, diced',
        '200 g cherry tomatoes, halved',
        '0.5 red onion, thinly sliced',
        '80 g feta, crumbled',
        '2 tbsp olive oil',
        '1 tsp dried oregano',
        'Juice of half a lemon',
      ],
      steps: [
        'Shake the chickpeas, cucumber, tomatoes, and onion together in a large bowl.',
        'Whisk the olive oil, lemon juice, oregano, salt, and pepper into a quick dressing.',
        'Toss the salad with the dressing until everything is coated.',
        'Top with the feta and let it sit for 5 minutes before serving.',
      ],
    ),
    Recipe(
      id: 'seed-banana-bread',
      title: 'Classic Banana Bread',
      category: 'Baking',
      description: 'A moist one-bowl loaf, perfect for very ripe bananas.',
      minutes: 60,
      servings: 8,
      ingredients: [
        '3 very ripe bananas, mashed',
        '0.33 cup melted butter',
        '0.75 cup sugar',
        '1 egg, beaten',
        '1 tsp vanilla extract',
        '1 tsp baking soda',
        'Pinch of salt',
        '1.5 cups all-purpose flour',
      ],
      steps: [
        'Heat the oven to 175 C and grease a 23 cm loaf tin.',
        'Stir the mashed bananas with the melted butter, then mix in the sugar, egg, and vanilla.',
        'Sprinkle the baking soda and salt over the mixture and stir to combine.',
        'Fold in the flour until just incorporated, then scrape the batter into the tin.',
        'Bake for 50-60 minutes until a skewer comes out clean. Cool before slicing.',
      ],
    ),
  ];

  late final List<Recipe> _recipes;

  List<Recipe> get recipes => List.unmodifiable(_recipes);

  Recipe? byId(String id) {
    for (final recipe in _recipes) {
      if (recipe.id == id) return recipe;
    }
    return null;
  }

  void toggleFavorite(String id) {
    final index = _recipes.indexWhere((recipe) => recipe.id == id);
    if (index == -1) return;
    _recipes[index] = _recipes[index].copyWith(isFavorite: !_recipes[index].isFavorite);
    notifyListeners();
  }

  void add(Recipe recipe) {
    _recipes.insert(0, recipe);
    notifyListeners();
  }

  void remove(String id) {
    _recipes.removeWhere((recipe) => recipe.id == id);
    notifyListeners();
  }
}
