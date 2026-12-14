import 'package:bound_b200_014/main.dart';
import 'package:bound_b200_014/screens/recipe_detail_screen.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('recipe box lists recipes and opens a detail screen',
      (WidgetTester tester) async {
    await tester.pumpWidget(const RecipeBoxApp());

    expect(find.text('Recipe Box'), findsOneWidget);
    expect(find.text('Lemon Garlic Pasta'), findsOneWidget);

    await tester.tap(find.text('Lemon Garlic Pasta'));
    await tester.pumpAndSettle();

    expect(find.byType(RecipeDetailScreen), findsOneWidget);
    expect(find.text('Ingredients'), findsOneWidget);
  });
}
