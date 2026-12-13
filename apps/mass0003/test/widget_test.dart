import 'package:flutter_test/flutter_test.dart';

import 'package:mass_mass0003/main.dart';
import 'package:mass_mass0003/tracker.dart';

void main() {
  testWidgets('home screen shows total, seed expenses and add button',
      (tester) async {
    await tester.pumpWidget(MassApp(tracker: ExpenseTracker()));
    await tester.pumpAndSettle();

    expect(find.text('Mass'), findsOneWidget);
    expect(find.text('Total spent'), findsOneWidget);
    expect(find.text('Groceries'), findsOneWidget);
    expect(find.text('Add expense'), findsOneWidget);
  });
}
