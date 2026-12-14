import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icon_probe/main.dart';

void main() {
  testWidgets('notes home loads and captures a new note', (tester) async {
    await tester.pumpWidget(const IconProbeApp());
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();

    expect(find.text('Notes'), findsOneWidget);
    expect(find.text('Weekend market list'), findsOneWidget);
    expect(find.text('New note'), findsOneWidget);

    await tester.tap(find.text('New note'));
    await tester.pumpAndSettle();

    expect(find.text('Save note'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'Garden plans');
    await tester.pump();
    await tester.tap(find.text('Save note'));
    await tester.pumpAndSettle();

    expect(find.text('Garden plans'), findsOneWidget);
    expect(find.text('Notes'), findsOneWidget);
  });
}
