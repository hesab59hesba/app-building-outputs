import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stress_stress021/main.dart';

void main() {
  testWidgets('app builds and shows notes list with add button',
      (WidgetTester tester) async {
    await tester.pumpWidget(const StressStress021App());

    expect(find.byType(MaterialApp), findsOneWidget);
    expect(find.text('Stress stress021'), findsOneWidget);
    expect(find.byKey(const ValueKey('add_note_fab')), findsOneWidget);
  });
}
