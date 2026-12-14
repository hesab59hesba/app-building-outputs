import 'package:flutter_test/flutter_test.dart';

import 'package:bound_b200_034/main.dart';
import 'package:bound_b200_034/widgets/recipe_card.dart';

void main() {
  testWidgets('recipe box shows a list of recipes', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const RecipeBoxApp());
    await tester.pumpAndSettle();

    expect(find.text('Recipe Box'), findsOneWidget);
    expect(find.byType(RecipeCard), findsWidgets);
    expect(find.text('Avocado Toast'), findsOneWidget);
  });
}
