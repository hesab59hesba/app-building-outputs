import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mass_mass0010/main.dart';

void main() {
  testWidgets('shows the workout log shell', (tester) async {
    await tester.pumpWidget(const MassApp());

    expect(find.text('Mass'), findsOneWidget);
    expect(find.byKey(const Key('add-exercise-fab')), findsOneWidget);
    expect(find.text('No exercises yet'), findsOneWidget);
  });
}
