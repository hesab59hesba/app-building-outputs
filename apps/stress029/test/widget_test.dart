import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stress_stress029/main.dart';
import 'package:stress_stress029/state/recipe_box.dart';

void main() {
  testWidgets('recipe list renders and detail screen opens',
      (tester) async {
    await tester.pumpWidget(RecipeBoxApp(box: RecipeBox()));
    await tester.pumpAndSettle();

    // The list screen shows the app bar and seeded recipes.
    expect(find.text('Recipe Box'), findsOneWidget);
    expect(find.text('Honey Garlic Salmon'), findsOneWidget);

    // Favorite the first recipe, then filter to favorites only.
    await tester.tap(find.byIcon(Icons.favorite_border).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Favorites'));
    await tester.pumpAndSettle();

    expect(find.text('Fluffy Buttermilk Pancakes'), findsOneWidget);
    expect(find.text('Spicy Tomato Pasta'), findsNothing);

    // Open the detail screen for the favorited recipe.
    await tester.tap(find.text('Fluffy Buttermilk Pancakes'));
    await tester.pumpAndSettle();

    expect(find.text('Ingredients'), findsOneWidget);
    expect(find.text('Breakfast'), findsOneWidget);

    // Scroll down inside the detail screen to reach the steps section.
    await tester.drag(find.text('Ingredients'), const Offset(0, -600));
    await tester.pumpAndSettle();
    expect(find.text('Steps'), findsOneWidget);

    // Toggle a favorite from the detail screen.
    await tester.tap(find.byIcon(Icons.favorite).first);
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.favorite_border), findsOneWidget);
  });
}
