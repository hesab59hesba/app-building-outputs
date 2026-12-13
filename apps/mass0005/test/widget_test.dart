import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mass_mass0005/main.dart';

void main() {
  testWidgets('renders the workout log home screen', (tester) async {
    await tester.pumpWidget(const MassApp());

    expect(find.byType(MaterialApp), findsOneWidget);
    expect(find.text('Mass'), findsOneWidget);
    expect(find.byIcon(Icons.add), findsOneWidget);
    expect(find.text('No exercises yet'), findsOneWidget);
  });
}
