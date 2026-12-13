import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stress_stress042/main.dart';

void main() {
  testWidgets('shows the daily habit checklist', (tester) async {
    await tester.pumpWidget(const StressApp());

    expect(find.text('Stress stress042'), findsOneWidget);
    expect(find.text('0 of 3 completed today'), findsOneWidget);
    expect(find.byType(CheckboxListTile), findsNWidgets(3));
    expect(find.text('Drink 8 glasses of water'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });
}
