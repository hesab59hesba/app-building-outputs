import 'package:flutter_test/flutter_test.dart';

import 'package:stress_stress043/main.dart';

void main() {
  testWidgets('renders the expense tracker home screen', (tester) async {
    await tester.pumpWidget(const StressStress043App());

    expect(find.text('Stress stress043'), findsOneWidget);
    expect(find.text('Total spent'), findsOneWidget);
    expect(find.text('Coffee'), findsOneWidget);
  });
}
