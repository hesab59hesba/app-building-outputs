import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:load_test_b2load10/main.dart';

void main() {
  testWidgets('smoke: renders and converts length and weight', (tester) async {
    await tester.pumpWidget(const UnitConverterApp());

    expect(find.text('Unit Converter'), findsOneWidget);
    expect(find.text('Length'), findsOneWidget);
    expect(find.text('Weight'), findsOneWidget);

    Text resultText() => tester.widget<Text>(
          find.byKey(const ValueKey('result-text')),
        );

    // Default state: 1 m converted to feet.
    expect(resultText().data, contains('3.28084'));

    // Typing a value updates the result (2 m in feet).
    await tester.enterText(find.byType(TextField), '2');
    await tester.pump();
    expect(resultText().data, contains('6.56168'));

    // Switching category reuses the value (2 kg in pounds).
    await tester.tap(find.text('Weight'));
    await tester.pumpAndSettle();
    expect(resultText().data, contains('4.409245'));
  });
}
