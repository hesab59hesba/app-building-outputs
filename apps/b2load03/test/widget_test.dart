import 'package:flutter_test/flutter_test.dart';
import 'package:load_test_b2load03/main.dart';

void main() {
  testWidgets('app boots and shows the recipe list', (tester) async {
    await tester.pumpWidget(const RecipeBoxApp());
    await tester.pumpAndSettle();

    expect(find.text('Recipe Box'), findsOneWidget);
    expect(find.text('Fluffy Pancakes'), findsOneWidget);
    expect(find.text('Classic Carbonara'), findsOneWidget);
  });
}
