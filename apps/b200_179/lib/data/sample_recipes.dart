import '../models/recipe.dart';

const List<Recipe> sampleRecipes = [
  Recipe(
    id: 'lemon-pasta',
    title: 'Creamy Lemon Pasta',
    emoji: '🍝',
    category: 'Dinner',
    minutes: 25,
    servings: 2,
    description:
        'A bright, silky pasta that comes together in one pan. The lemon keeps '
        'the cream fresh and the parmesan makes it rich.',
    ingredients: [
      '200 g spaghetti',
      '1 tbsp butter',
      '1 clove garlic, minced',
      '150 ml cream',
      'Zest and juice of 1 lemon',
      '40 g grated parmesan',
      'Salt and black pepper',
    ],
    steps: [
      'Boil the spaghetti in salted water until al dente. Reserve a cup of pasta water.',
      'Melt the butter in a pan and cook the garlic for 30 seconds.',
      'Pour in the cream and lemon zest, then simmer gently for 2 minutes.',
      'Toss in the pasta, lemon juice and parmesan. Loosen with pasta water.',
      'Season to taste and serve with extra parmesan and pepper.',
    ],
  ),
  Recipe(
    id: 'berry-pancakes',
    title: 'Fluffy Berry Pancakes',
    emoji: '🥞',
    category: 'Breakfast',
    minutes: 20,
    servings: 3,
    description:
        'Weekend pancakes with a light, airy crumb and a handful of berries '
        'folded right into the batter.',
    ingredients: [
      '150 g flour',
      '2 tsp baking powder',
      '2 tbsp sugar',
      '1 egg',
      '200 ml milk',
      '150 g mixed berries',
      'Butter for the pan',
    ],
    steps: [
      'Whisk the flour, baking powder and sugar together in a bowl.',
      'Beat in the egg and milk until just combined, then fold in the berries.',
      'Heat a buttered pan over medium heat.',
      'Cook spoonfuls of batter for 2 minutes per side until golden.',
      'Stack and serve with maple syrup.',
    ],
  ),
  Recipe(
    id: 'garden-salad',
    title: 'Garden Crunch Salad',
    emoji: '🥗',
    category: 'Lunch',
    minutes: 15,
    servings: 2,
    description:
        'A crisp, colorful bowl built on cucumber, tomato and toasted seeds '
        'with a simple mustard vinaigrette.',
    ingredients: [
      '1 cucumber, sliced',
      '200 g cherry tomatoes, halved',
      '1 avocado, cubed',
      '1 small red onion, thinly sliced',
      '30 g pumpkin seeds',
      '2 tbsp olive oil',
      '1 tbsp lemon juice',
      '1 tsp Dijon mustard',
    ],
    steps: [
      'Toast the pumpkin seeds in a dry pan until they pop, then set aside.',
      'Whisk the olive oil, lemon juice and mustard into a dressing.',
      'Toss the cucumber, tomatoes, avocado and onion in a large bowl.',
      'Dress the salad, top with seeds and season with salt and pepper.',
    ],
  ),
  Recipe(
    id: 'chicken-curry',
    title: 'Coconut Chicken Curry',
    emoji: '🍛',
    category: 'Dinner',
    minutes: 40,
    servings: 4,
    description:
        'A cozy, gently spiced curry with tender chicken and a creamy coconut '
        'sauce that begs for rice.',
    ingredients: [
      '600 g chicken thighs, cubed',
      '1 onion, diced',
      '2 tbsp curry powder',
      '1 can (400 ml) coconut milk',
      '200 g crushed tomatoes',
      '1 tbsp grated ginger',
      '2 cloves garlic, minced',
      'Steamed rice to serve',
    ],
    steps: [
      'Brown the chicken in a little oil and set aside.',
      'Soften the onion, then add ginger, garlic and curry powder.',
      'Pour in the tomatoes and coconut milk and bring to a simmer.',
      'Return the chicken and cook for 20 minutes until tender.',
      'Season and serve over steamed rice.',
    ],
  ),
  Recipe(
    id: 'chocolate-cake',
    title: 'One-Bowl Chocolate Cake',
    emoji: '🍰',
    category: 'Dessert',
    minutes: 55,
    servings: 8,
    description:
        'An easy, deeply chocolatey cake mixed in a single bowl and finished '
        'with a glossy cocoa glaze.',
    ingredients: [
      '200 g flour',
      '200 g sugar',
      '50 g cocoa powder',
      '1 tsp baking soda',
      '1 egg',
      '250 ml milk',
      '100 ml vegetable oil',
      'For the glaze: 100 g chocolate, 50 ml cream',
    ],
    steps: [
      'Heat the oven to 180°C and line a 20 cm tin.',
      'Whisk all the dry ingredients in a large bowl.',
      'Add the egg, milk and oil and beat until smooth.',
      'Pour into the tin and bake for 35 minutes, until a skewer comes out clean.',
      'Warm the cream, melt in the chocolate and pour over the cooled cake.',
    ],
  ),
  Recipe(
    id: 'tomato-soup',
    title: 'Roasted Tomato Soup',
    emoji: '🍅',
    category: 'Lunch',
    minutes: 45,
    servings: 4,
    description:
        'Slow-roasted tomatoes and garlic blended into a velvety soup, perfect '
        'with a toasted cheese sandwich.',
    ingredients: [
      '1 kg ripe tomatoes, halved',
      '1 onion, quartered',
      '4 cloves garlic',
      '2 tbsp olive oil',
      '500 ml vegetable stock',
      '1 tsp dried basil',
      'Salt and black pepper',
    ],
    steps: [
      'Heat the oven to 200°C. Toss the tomatoes, onion and garlic with oil.',
      'Roast for 30 minutes until softened and lightly caramelized.',
      'Blend the roasted vegetables with the stock until smooth.',
      'Simmer for 10 minutes with the basil, then season and serve.',
    ],
  ),
];
