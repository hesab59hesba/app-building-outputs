import 'package:flutter_test/flutter_test.dart';

import 'package:bound_b200_129/main.dart';

void main() {
  testWidgets('shows the recipe list and opens a recipe detail', (tester) async {
    await tester.pumpWidget(const RecipeBoxApp());
    await tester.pumpAndSettle();

    expect(find.text('Recipe Box'), findsOneWidget);
    expect(find.text('Miso Ramen'), findsOneWidget);

    await tester.tap(find.text('Miso Ramen'));
    await tester.pumpAndSettle();

    expect(find.text('Ingredients'), findsOneWidget);
  });
}
