import 'package:flutter_test/flutter_test.dart';

import 'package:stress_stress034/main.dart';

void main() {
  testWidgets('recipe list renders and detail screen opens', (tester) async {
    await tester.pumpWidget(const RecipeBoxApp());

    expect(find.text('Recipe Box'), findsOneWidget);
    expect(find.text('Sheet-Pan Salmon'), findsOneWidget);

    await tester.tap(find.text('Sheet-Pan Salmon'));
    await tester.pumpAndSettle();

    expect(find.text('Ingredients'), findsOneWidget);

    await tester.drag(find.text('Ingredients'), const Offset(0, -400));
    await tester.pumpAndSettle();

    expect(find.text('Steps'), findsOneWidget);
    expect(find.text('300 g baby potatoes, halved'), findsOneWidget);
  });
}
