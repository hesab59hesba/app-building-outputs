import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bound_b200_051/main.dart';

void main() {
  testWidgets('notes list is shown and a note can be added', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const NotesApp());

    expect(find.text('Notes'), findsOneWidget);
    expect(find.text('No notes yet'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);

    await tester.tap(find.text('Create note'));
    await tester.pumpAndSettle();

    expect(find.text('New note'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(0), 'Groceries');
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'Milk, eggs and bread',
    );
    await tester.ensureVisible(find.text('Save note'));
    await tester.tap(find.text('Save note'));
    await tester.pumpAndSettle();

    expect(find.text('Groceries'), findsOneWidget);
    expect(find.text('Add note'), findsOneWidget);
  });
}
