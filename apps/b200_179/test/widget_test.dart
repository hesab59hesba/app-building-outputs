import 'package:flutter_test/flutter_test.dart';

import 'package:bound_b200_179/main.dart';

void main() {
  testWidgets('shows the recipe list and opens a recipe detail', (tester) async {
    await tester.pumpWidget(const RecipeBoxApp());

    expect(find.text('Recipe Box'), findsOneWidget);
    expect(find.text('Creamy Lemon Pasta'), findsOneWidget);

    await tester.tap(find.text('Creamy Lemon Pasta'));
    await tester.pumpAndSettle();

    expect(find.text('Creamy Lemon Pasta'), findsWidgets);
    expect(find.text('Ingredients'), findsOneWidget);
  });
}
