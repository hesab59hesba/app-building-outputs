import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mass_mass0027/main.dart';

void main() {
  testWidgets('renders the daily checklist and toggles a habit', (
    tester,
  ) async {
    await tester.pumpWidget(const MassApp());

    expect(find.text('Mass mass0027'), findsOneWidget);
    expect(find.text('0 of 4 completed'), findsOneWidget);
    expect(find.byType(Checkbox), findsNWidgets(4));

    await tester.tap(find.byType(Checkbox).first);
    await tester.pump();

    expect(find.text('1 of 4 completed'), findsOneWidget);
  });
}
