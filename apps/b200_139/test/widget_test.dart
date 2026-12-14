import 'package:flutter_test/flutter_test.dart';

import 'package:bound_b200_139/main.dart';
import 'package:bound_b200_139/screens/recipe_list_screen.dart';

void main() {
  testWidgets('recipe box shows the list of recipes', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const RecipeBoxApp());
    await tester.pumpAndSettle();

    expect(find.byType(RecipeListScreen), findsOneWidget);
    expect(find.text('Recipe Box'), findsOneWidget);
    expect(find.text('Creamy Lemon Pasta'), findsOneWidget);
  });
}
