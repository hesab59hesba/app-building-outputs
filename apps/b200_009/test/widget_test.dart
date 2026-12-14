import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bound_b200_009/main.dart';

void main() {
  testWidgets('shows the recipe list and opens a recipe detail', (
    tester,
  ) async {
    await tester.pumpWidget(const RecipeBoxApp());

    expect(find.text('Recipe Box'), findsOneWidget);
    expect(find.text('Creamy Tomato Pasta'), findsOneWidget);

    await tester.tap(find.text('Creamy Tomato Pasta'));
    await tester.pumpAndSettle();

    expect(find.text('Ingredients'), findsOneWidget);
    expect(find.byType(CheckboxListTile), findsWidgets);
  });
}
