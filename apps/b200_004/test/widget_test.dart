import 'package:flutter_test/flutter_test.dart';

import 'package:bound_b200_004/main.dart';

void main() {
  testWidgets('recipe box shows a list and opens a detail screen',
      (tester) async {
    await tester.pumpWidget(const RecipeBoxApp());
    await tester.pumpAndSettle();

    expect(find.text('Recipe Box'), findsOneWidget);
    expect(find.text('Creamy Tomato Pasta'), findsOneWidget);
    expect(find.text('New recipe'), findsOneWidget);

    await tester.tap(find.text('Creamy Tomato Pasta'));
    await tester.pumpAndSettle();

    expect(find.text('Ingredients'), findsOneWidget);
  });
}
