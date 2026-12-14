import 'package:flutter/foundation.dart';

import '../models/recipe.dart';

class RecipeStore extends ChangeNotifier {
  RecipeStore() : _recipes = _seedRecipes();

  final List<Recipe> _recipes;

  List<Recipe> get recipes => List.unmodifiable(_recipes);

  int get favoriteCount => _recipes.where((recipe) => recipe.isFavorite).length;

  List<String> get categories {
    final values = _recipes.map((recipe) => recipe.category).toSet().toList();
    values.sort();
    return values;
  }

  Recipe? findById(String id) {
    for (final recipe in _recipes) {
      if (recipe.id == id) {
        return recipe;
      }
    }
    return null;
  }

  void toggleFavorite(Recipe recipe) {
    recipe.isFavorite = !recipe.isFavorite;
    notifyListeners();
  }

  void addRecipe(Recipe recipe) {
    _recipes.insert(0, recipe);
    notifyListeners();
  }

  void removeRecipe(Recipe recipe) {
    _recipes.removeWhere((item) => item.id == recipe.id);
    notifyListeners();
  }
}

List<Recipe> _seedRecipes() {
  return <Recipe>[
    Recipe(
      id: 'creamy-tomato-pasta',
      title: 'Creamy Tomato Pasta',
      emoji: '🍝',
      description: 'Silky tomato sauce with garlic and basil, ready in one pan.',
      category: 'Italian',
      minutes: 25,
      servings: 2,
      ingredients: const <String>[
        '250 g spaghetti',
        '400 g crushed tomatoes',
        '3 garlic cloves, minced',
        '120 ml heavy cream',
        'Handful of fresh basil',
        'Parmesan, grated',
        'Olive oil, salt, pepper',
      ],
      steps: const <String>[
        'Boil the spaghetti in salted water until al dente.',
        'Warm olive oil in a pan and soften the garlic for one minute.',
        'Add crushed tomatoes and simmer for ten minutes.',
        'Stir in the cream, then toss the drained pasta through the sauce.',
        'Finish with basil, parmesan, and a crack of black pepper.',
      ],
    ),
    Recipe(
      id: 'rainbow-veggie-bowl',
      title: 'Rainbow Veggie Bowl',
      emoji: '🥗',
      description: 'Crunchy greens, roasted chickpeas, and a bright lemon dressing.',
      category: 'Vegetarian',
      minutes: 15,
      servings: 2,
      ingredients: const <String>[
        '1 can chickpeas, drained',
        'Mixed salad leaves',
        '1 avocado, sliced',
        'Cherry tomatoes, halved',
        '1 carrot, grated',
        'Lemon juice and olive oil',
        'Smoked paprika and cumin',
      ],
      steps: const <String>[
        'Toss the chickpeas with spices and olive oil.',
        'Pan-fry until golden and slightly crisp.',
        'Arrange the greens, avocado, tomatoes, and carrot in bowls.',
        'Top with warm chickpeas.',
        'Whisk lemon juice with olive oil and drizzle over the top.',
      ],
    ),
    Recipe(
      id: 'crispy-chicken-tacos',
      title: 'Crispy Chicken Tacos',
      emoji: '🌮',
      description: 'Weeknight tacos with spiced chicken and a quick lime slaw.',
      category: 'Mexican',
      minutes: 30,
      servings: 4,
      ingredients: const <String>[
        '4 chicken thighs, sliced',
        '8 small corn tortillas',
        '2 cups shredded cabbage',
        '1 lime, juiced',
        '1 tsp chili powder',
        '1 tsp ground cumin',
        'Sour cream and salsa',
      ],
      steps: const <String>[
        'Season the chicken with chili powder, cumin, and salt.',
        'Sear over high heat until cooked through and crisp at the edges.',
        'Toss the cabbage with lime juice and a pinch of salt.',
        'Warm the tortillas in a dry pan.',
        'Fill with chicken, slaw, sour cream, and salsa.',
      ],
    ),
    Recipe(
      id: 'golden-banana-pancakes',
      title: 'Golden Banana Pancakes',
      emoji: '🥞',
      description: 'Fluffy weekend pancakes sweetened with ripe bananas.',
      category: 'Breakfast',
      minutes: 20,
      servings: 3,
      ingredients: const <String>[
        '2 ripe bananas, mashed',
        '2 eggs',
        '150 g flour',
        '1 tsp baking powder',
        '120 ml milk',
        'Pinch of salt',
        'Maple syrup to serve',
      ],
      steps: const <String>[
        'Whisk the mashed banana with the eggs and milk.',
        'Fold in the flour, baking powder, and salt until just combined.',
        'Heat a lightly oiled pan over medium heat.',
        'Pour small rounds and flip when bubbles appear.',
        'Stack the pancakes and serve with maple syrup.',
      ],
    ),
    Recipe(
      id: 'hearty-beef-stew',
      title: 'Hearty Beef Stew',
      emoji: '🍲',
      description: 'Slow-simmered beef, root vegetables, and a rich herb broth.',
      category: 'Dinner',
      minutes: 90,
      servings: 6,
      ingredients: const <String>[
        '800 g beef chunks',
        '3 carrots, chopped',
        '3 potatoes, cubed',
        '1 onion, diced',
        '2 tbsp tomato paste',
        '1 litre beef stock',
        'Thyme, bay leaf, salt, pepper',
      ],
      steps: const <String>[
        'Brown the beef in batches in a heavy pot.',
        'Soften the onion, then stir in the tomato paste.',
        'Return the beef and add stock, carrots, and herbs.',
        'Simmer covered for one hour.',
        'Add the potatoes and cook until tender, about twenty minutes more.',
      ],
    ),
    Recipe(
      id: 'lemon-berry-cake',
      title: 'Lemon Berry Cake',
      emoji: '🍰',
      description: 'A light lemon sponge layered with berries and whipped cream.',
      category: 'Dessert',
      minutes: 60,
      servings: 8,
      ingredients: const <String>[
        '200 g softened butter',
        '200 g sugar',
        '4 eggs',
        '220 g flour',
        '2 lemons, zested and juiced',
        '200 g mixed berries',
        '250 ml whipped cream',
      ],
      steps: const <String>[
        'Heat the oven to 180°C and grease two cake tins.',
        'Cream the butter and sugar, then beat in the eggs one at a time.',
        'Fold in the flour and lemon zest and divide between the tins.',
        'Bake for 22 minutes and cool completely.',
        'Layer the cakes with whipped cream and berries, then finish with lemon juice.',
      ],
    ),
  ];
}
