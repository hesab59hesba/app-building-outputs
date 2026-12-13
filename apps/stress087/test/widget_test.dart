import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stress_stress087/main.dart';

void main() {
  testWidgets('smoke test: app renders the daily habit checklist',
      (tester) async {
    await tester.pumpWidget(const StressStress087App());

    expect(find.text('Stress stress087'), findsOneWidget);
    expect(find.byType(CheckboxListTile), findsWidgets);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
  });
}
