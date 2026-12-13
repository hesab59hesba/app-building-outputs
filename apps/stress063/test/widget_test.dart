import 'package:flutter_test/flutter_test.dart';

import 'package:stress_stress063/main.dart';

void main() {
  testWidgets('renders the expense list with seeded entries',
      (WidgetTester tester) async {
    await tester.pumpWidget(const ExpenseTrackerApp());

    expect(find.text('Groceries'), findsOneWidget);
    expect(find.text('Bus pass'), findsOneWidget);
    expect(find.byType(ExpenseTrackerApp), findsOneWidget);
  });
}
