import 'package:bound_b200_084/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('recipe box loads and opens a recipe', (WidgetTester tester) async {
    await tester.pumpWidget(const RecipeBoxApp());

    expect(find.text('Recipe Box'), findsOneWidget);
    expect(find.text('Creamy Tomato Pasta'), findsOneWidget);

    await tester.tap(find.text('Creamy Tomato Pasta'));
    await tester.pumpAndSettle();

    expect(find.text('Ingredients'), findsOneWidget);
  });
}
