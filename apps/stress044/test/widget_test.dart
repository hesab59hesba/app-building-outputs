import 'package:flutter_test/flutter_test.dart';

import 'package:stress_stress044/main.dart';
import 'package:stress_stress044/recipe_box.dart';

void main() {
  testWidgets('recipe list renders and opens a detail screen', (tester) async {
    await tester.pumpWidget(RecipeBoxApp(box: RecipeBox()));

    expect(find.text('Recipe Box'), findsOneWidget);
    expect(find.text('Fluffy Pancakes'), findsOneWidget);

    await tester.tap(find.text('Fluffy Pancakes'));
    await tester.pumpAndSettle();

    expect(find.text('Ingredients'), findsOneWidget);
    expect(find.text('1 cup flour'), findsOneWidget);
  });
}
