import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mass_mass0007/main.dart';

void main() {
  testWidgets('renders today checklist and toggles a habit', (tester) async {
    await tester.pumpWidget(const MassApp());

    expect(find.text('Mass mass0007'), findsOneWidget);
    expect(find.byType(CheckboxListTile), findsNWidgets(3));
    expect(find.textContaining('0 of 3'), findsOneWidget);

    await tester.tap(find.byType(CheckboxListTile).first);
    await tester.pump();

    expect(find.textContaining('1 of 3'), findsOneWidget);
  });
}
