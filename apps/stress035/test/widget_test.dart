import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stress_stress035/main.dart';

void main() {
  testWidgets('renders the workout log with core widgets', (tester) async {
    await tester.pumpWidget(const StressApp());
    await tester.pumpAndSettle();

    expect(find.text('Stress stress035'), findsOneWidget);
    expect(find.text('Push-up'), findsOneWidget);
    expect(find.text('Back Squat'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });
}
