import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stress_stress094/main.dart';

void main() {
  testWidgets('smoke test: recipe list renders with seed content',
      (tester) async {
    await tester.pumpWidget(const RecipeBoxApp());

    expect(find.text('Recipe Box'), findsOneWidget);
    expect(find.text('Spaghetti Aglio e Olio'), findsOneWidget);
    expect(find.byIcon(Icons.search), findsOneWidget);
  });
}
