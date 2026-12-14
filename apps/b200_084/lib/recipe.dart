import 'package:flutter/material.dart';

class Recipe {
  const Recipe({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.emoji,
    required this.minutes,
    required this.servings,
    required this.ingredients,
    required this.steps,
  });

  final String id;
  final String title;
  final String description;
  final String category;
  final String emoji;
  final int minutes;
  final int servings;
  final List<String> ingredients;
  final List<String> steps;

  Color get accent {
    switch (category) {
      case 'Breakfast':
        return const Color(0xFFE39A38);
      case 'Lunch':
        return const Color(0xFF4E9668);
      case 'Dinner':
        return const Color(0xFFC15F45);
      case 'Dessert':
        return const Color(0xFF9558B5);
      default:
        return const Color(0xFF537FA8);
    }
  }
}

const List<Recipe> demoRecipes = <Recipe>[
  Recipe(
    id: 'tomato-pasta',
    title: 'Creamy Tomato Pasta',
    description:
        'Silky rigatoni in a bright tomato cream sauce with garlic and basil.',
    category: 'Dinner',
    emoji: '🍝',
    minutes: 30,
    servings: 4,
    ingredients: <String>[
      '12 oz rigatoni',
      '2 tbsp olive oil',
      '3 garlic cloves, minced',
      '1 can crushed tomatoes',
      '1/2 cup heavy cream',
      '1/3 cup grated parmesan',
      'Handful of fresh basil',
      'Salt and black pepper',
    ],
    steps: <String>[
      'Cook the pasta in salted water until just shy of al dente. Reserve a cup of pasta water.',
      'Warm the olive oil in a large pan and cook the garlic for 30 seconds until fragrant.',
      'Add the crushed tomatoes, season, and simmer for 10 minutes.',
      'Stir in the cream and parmesan, then fold in the pasta with a splash of pasta water.',
      'Finish with torn basil and extra parmesan before serving.',
    ],
  ),
  Recipe(
    id: 'grain-bowl',
    title: 'Rainbow Grain Bowl',
    description:
        'A crunchy, colorful lunch bowl with quinoa, roasted vegetables, and lemon tahini.',
    category: 'Lunch',
    emoji: '🥗',
    minutes: 20,
    servings: 2,
    ingredients: <String>[
      '1 cup cooked quinoa',
      '1 cup roasted sweet potato cubes',
      '1 cup shredded red cabbage',
      '1 avocado, sliced',
      '1/2 cup chickpeas',
      '2 tbsp tahini',
      '1 lemon, juiced',
      '1 tsp maple syrup',
    ],
    steps: <String>[
      'Whisk the tahini, lemon juice, maple syrup, and a splash of warm water until pourable.',
      'Divide the quinoa between two bowls.',
      'Arrange the sweet potato, cabbage, avocado, and chickpeas in colorful sections.',
      'Drizzle with lemon tahini and finish with a pinch of flaky salt.',
    ],
  ),
  Recipe(
    id: 'blueberry-pancakes',
    title: 'Lemon Blueberry Pancakes',
    description:
        'Fluffy weekend pancakes dotted with blueberries and brightened with lemon zest.',
    category: 'Breakfast',
    emoji: '🥞',
    minutes: 25,
    servings: 4,
    ingredients: <String>[
      '1 1/2 cups flour',
      '2 tbsp sugar',
      '2 tsp baking powder',
      '1/2 tsp salt',
      '1 1/4 cups milk',
      '1 egg',
      '3 tbsp melted butter',
      '1 cup blueberries',
      'Zest of 1 lemon',
    ],
    steps: <String>[
      'Whisk the flour, sugar, baking powder, salt, and lemon zest in a large bowl.',
      'Whisk the milk, egg, and melted butter in a smaller bowl.',
      'Fold the wet ingredients into the dry ingredients, then gently stir in the blueberries.',
      'Cook spoonfuls on a buttered griddle until bubbles form, then flip and finish cooking.',
      'Serve warm with maple syrup and extra berries.',
    ],
  ),
  Recipe(
    id: 'veggie-soup',
    title: 'Roasted Veggie Soup',
    description:
        'A cozy blended soup made from roasted carrots, squash, and tomatoes.',
    category: 'Dinner',
    emoji: '🍲',
    minutes: 45,
    servings: 6,
    ingredients: <String>[
      '3 carrots, chopped',
      '2 cups butternut squash cubes',
      '4 tomatoes, halved',
      '1 onion, quartered',
      '3 garlic cloves',
      '3 cups vegetable stock',
      '2 tbsp olive oil',
      '1 tsp smoked paprika',
    ],
    steps: <String>[
      'Heat the oven to 425 F and toss the vegetables with olive oil, paprika, salt, and pepper.',
      'Roast for 25 minutes until tender and lightly caramelized.',
      'Transfer the roasted vegetables to a pot and add the vegetable stock.',
      'Simmer for 10 minutes, then blend until smooth.',
      'Taste, adjust the seasoning, and serve with crusty bread.',
    ],
  ),
  Recipe(
    id: 'mug-cake',
    title: 'Chocolate Mug Cake',
    description:
        'A warm, gooey chocolate cake for one that comes together in five minutes.',
    category: 'Dessert',
    emoji: '🍫',
    minutes: 5,
    servings: 1,
    ingredients: <String>[
      '4 tbsp flour',
      '3 tbsp sugar',
      '2 tbsp cocoa powder',
      '1/4 tsp baking powder',
      '3 tbsp milk',
      '2 tbsp melted butter',
      '1/4 tsp vanilla extract',
      '1 tbsp chocolate chips',
    ],
    steps: <String>[
      'Whisk the dry ingredients together in a microwave-safe mug.',
      'Stir in the milk, melted butter, and vanilla until smooth.',
      'Drop the chocolate chips into the center of the batter.',
      'Microwave for 60 to 80 seconds, until the top is set but the center is still soft.',
      'Cool for one minute, then enjoy straight from the mug.',
    ],
  ),
  Recipe(
    id: 'avocado-toast',
    title: 'Smashed Avocado Toast',
    description:
        'Crisp sourdough topped with lemony avocado, chili flakes, and a soft egg.',
    category: 'Breakfast',
    emoji: '🥑',
    minutes: 10,
    servings: 2,
    ingredients: <String>[
      '2 thick slices sourdough',
      '1 ripe avocado',
      '1/2 lemon, juiced',
      '2 eggs',
      '1 tbsp olive oil',
      'Red chili flakes',
      'Flaky salt',
    ],
    steps: <String>[
      'Toast the sourdough until deeply golden and crisp.',
      'Smash the avocado with lemon juice, salt, and a little olive oil.',
      'Fry or poach the eggs to your liking.',
      'Spread the avocado over the toast and top each slice with an egg.',
      'Finish with chili flakes and flaky salt.',
    ],
  ),
];
