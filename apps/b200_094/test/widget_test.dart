import 'package:flutter_test/flutter_test.dart';

import 'package:bound_b200_094/main.dart';

void main() {
  testWidgets('recipe box lists seeded recipes and opens a detail page', (
    tester,
  ) async {
    await tester.pumpWidget(const RecipeBoxApp());

    expect(find.text('Recipe Box'), findsOneWidget);
    expect(find.text('Creamy Tomato Pasta'), findsOneWidget);

    await tester.tap(find.text('Creamy Tomato Pasta'));
    await tester.pumpAndSettle();

    expect(find.text('Ingredients'), findsOneWidget);
  });
}
