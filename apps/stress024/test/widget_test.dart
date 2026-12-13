import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stress_stress024/main.dart';
import 'package:stress_stress024/state/recipe_store.dart';

void main() {
  testWidgets('recipe list renders and opens a detail screen', (tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(RecipeBoxApp(store: RecipeStore()));

    expect(find.text('Recipe Box'), findsOneWidget);
    expect(find.text('Sunrise Shakshuka'), findsOneWidget);
    expect(find.byIcon(Icons.favorite_border), findsWidgets);

    await tester.tap(find.text('Sunrise Shakshuka'));
    await tester.pumpAndSettle();

    expect(find.text('Ingredients'), findsOneWidget);
    expect(find.text('Steps'), findsOneWidget);
  });
}
