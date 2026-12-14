import 'package:flutter_test/flutter_test.dart';

import 'package:bound_b200_069/main.dart';
import 'package:bound_b200_069/screens/recipe_list_screen.dart';

void main() {
  testWidgets('recipe box opens with seeded recipes', (tester) async {
    await tester.pumpWidget(const RecipeBoxApp());

    expect(find.byType(RecipeListScreen), findsOneWidget);
    expect(find.text('Recipe Box'), findsOneWidget);
    expect(find.text('Lemon Garlic Salmon'), findsOneWidget);
    expect(find.text('New recipe'), findsOneWidget);
  });
}
