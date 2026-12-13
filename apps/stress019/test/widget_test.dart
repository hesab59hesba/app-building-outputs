import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stress_stress019/main.dart';

void main() {
  testWidgets('recipe box renders the list with seeded recipes', (tester) async {
    await tester.pumpWidget(const RecipeBoxApp());

    expect(find.text('Recipe Box'), findsOneWidget);
    expect(find.text('Classic Pancakes'), findsOneWidget);
    expect(find.byType(ListView), findsOneWidget);
  });
}
