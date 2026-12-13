import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stress_stress056/main.dart';

void main() {
  testWidgets('app renders notes home screen with empty state and FAB',
      (WidgetTester tester) async {
    await tester.pumpWidget(const NotesApp());

    expect(find.byType(NotesHomePage), findsOneWidget);
    expect(find.text('Notes'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);
    expect(find.text('No notes yet'), findsOneWidget);
  });

  testWidgets('adding a note shows it in the list', (WidgetTester tester) async {
    await tester.pumpWidget(const NotesApp());

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    await tester.enterText(
        find.widgetWithText(TextFormField, 'Title'), 'First note');
    await tester.enterText(find.widgetWithText(TextFormField, 'Note'), 'Hello');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('First note'), findsOneWidget);
    expect(find.text('Hello'), findsOneWidget);
  });
}
