import 'package:flutter_test/flutter_test.dart';

import 'package:bound_b200_089/main.dart';

void main() {
  testWidgets('recipe box list renders seeded recipes', (tester) async {
    await tester.pumpWidget(const RecipeBoxApp());
    await tester.pumpAndSettle();

    expect(find.text('Recipe Box'), findsOneWidget);
    expect(find.text('Sunrise Pancakes'), findsOneWidget);
  });
}
