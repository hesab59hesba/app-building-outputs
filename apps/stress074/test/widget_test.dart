import 'package:flutter_test/flutter_test.dart';

import 'package:stress_stress074/main.dart';

void main() {
  testWidgets('recipe list renders and opens the detail screen', (tester) async {
    await tester.pumpWidget(const StressStress074App());

    expect(find.text('Stress stress074'), findsOneWidget);
    expect(find.text('Honey Garlic Chicken'), findsOneWidget);

    await tester.tap(find.text('Honey Garlic Chicken'));
    await tester.pumpAndSettle();

    expect(find.text('Ingredients'), findsOneWidget);
    expect(find.text('Steps'), findsOneWidget);
  });
}
